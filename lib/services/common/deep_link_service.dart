import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/widgets.dart';

import '../../app/common/app_routes.dart';
import '../../app/employer/employer_routes.dart';
import '../../models/common/deep_link_target.dart';
import '../../models/common/user_role.dart';
import 'deep_link_parser.dart';
import 'shared_link_resolver.dart';

const Duration _kRepeatWindow = Duration(seconds: 2);
const String _kInvalidLink = 'This link is not valid or could not be opened.';
const Set<String> _kHeldRoutes = {
  EmployerRoutes.pricing,
  EmployerRoutes.checkout,
};

/// Opens web links (App Links and the `secondcareers://` fallback) inside the
/// app. It is a [NavigatorObserver] so it knows when the app is ready: a link
/// that arrives during the splash, or while signed out, is kept as pending and
/// dispatched when the user lands on a signed-in screen (after login, the
/// pending link continues). A link already open, or repeated within
/// [_kRepeatWindow], is not pushed twice.
class DeepLinkService extends NavigatorObserver {
  DeepLinkService({
    required this.navigatorKey,
    required this.parser,
    required this.resolver,
    required this.isSignedIn,
    required this.currentRole,
    required this.showMessage,
    required this.openExternal,
    this._appLinks,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final DeepLinkParser parser;
  final SharedLinkResolver resolver;
  final bool Function() isSignedIn;
  final UserRole Function() currentRole;
  final void Function(String message) showMessage;
  final void Function(String url) openExternal;

  AppLinks? _appLinks;
  StreamSubscription<Uri>? _subscription;
  DeepLinkTarget? _pending;
  String? _activeKey;
  String? _lastUri;
  DateTime? _lastAt;
  bool _loginShown = false;

  /// The link waiting for the app to be ready or for the user to sign in.
  DeepLinkTarget? get pending => _pending;

  /// Starts listening: the link that launched the app, then every later one.
  Future<void> start() async {
    final links = _appLinks ??= AppLinks();
    _subscription ??= links.uriLinkStream.listen(handleUri);
    final initial = await links.getInitialLink();
    if (initial != null) await handleUri(initial);
  }

  /// Stops listening (tests and shutdown).
  Future<void> dispose() async => _subscription?.cancel();

  /// Handles one incoming link: resolves it to a target and tries to open it.
  Future<void> handleUri(Uri uri) async {
    final text = uri.toString();
    final now = DateTime.now();
    final last = _lastAt;
    if (text == _lastUri &&
        last != null &&
        now.difference(last) < _kRepeatWindow) {
      return;
    }
    _lastUri = text;
    _lastAt = now;

    final target = await _targetFor(uri);
    if (target == null) return;
    _pending = target;
    _loginShown = false;
    _scheduleDispatch();
  }

  Future<DeepLinkTarget?> _targetFor(Uri uri) async {
    final segments = parser.segmentsOf(uri);
    if (segments == null) return null;
    final intent = parser.parse(uri);
    if (intent == null) {
      if (parser.isClaimed(segments)) {
        showMessage(_kInvalidLink);
        return null;
      }
      return DeepLinkTarget.external(parser.webUrl(uri));
    }
    var kind = intent.kind;
    Object? value = intent.value;
    if (kind == DeepLinkKind.sharedJob || kind == DeepLinkKind.sharedProfile) {
      value = await resolver.resolve(intent);
      kind = kind == DeepLinkKind.sharedJob
          ? DeepLinkKind.job
          : DeepLinkKind.poolProfile;
    }
    final target = value == null ? null : DeepLinkParser.targetFor(kind, value);
    if (target == null) showMessage(_kInvalidLink);
    return target;
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _scheduleDispatch();

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _scheduleDispatch();

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _scheduleDispatch();

  void _scheduleDispatch() {
    if (_pending == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => tryDispatch());
  }

  String? _topRouteName(NavigatorState navigator) {
    String? name;
    navigator.popUntil((route) {
      name = route.settings.name;
      return true;
    });
    return name;
  }

  /// Opens the pending link when the app is ready for it; otherwise leaves it
  /// pending (splash, login and signup screens, an employer plan to buy).
  void tryDispatch() {
    final target = _pending;
    final navigator = navigatorKey.currentState;
    if (target == null || navigator == null || !navigator.mounted) return;
    final top = _topRouteName(navigator);
    if (top == AppRoutes.splash) return;

    final url = target.externalUrl;
    if (url != null) {
      _pending = null;
      openExternal(url);
      return;
    }
    if (target.isPublic) {
      _pending = null;
      if (_activeKey == target.key) return;
      _activeKey = target.key;
      unawaited(
        navigator
            .pushNamed<void>(target.route!, arguments: target.arguments)
            .whenComplete(() => _activeKey = null),
      );
      return;
    }
    if (!isSignedIn()) return _askToSignIn(navigator, top);
    final isAuthScreen =
        top != null &&
        (AppRoutes.public.contains(top) || EmployerRoutes.public.contains(top));
    if (isAuthScreen || _kHeldRoutes.contains(top)) return;

    _pending = null;
    if (target.role != currentRole()) {
      showMessage(
        target.role == UserRole.employer
            ? 'This link is for employers. Sign in with an employer account to open it.'
            : 'This link is for professionals. Sign in with a professional account to open it.',
      );
      return;
    }
    if (_activeKey == target.key) return;
    _activeKey = target.key;
    unawaited(
      navigator
          .pushNamed<void>(target.route!, arguments: target.arguments)
          .whenComplete(() => _activeKey = null),
    );
  }

  void _askToSignIn(NavigatorState navigator, String? top) {
    final isAuthScreen = top != null && AppRoutes.public.contains(top);
    if (_loginShown || !isAuthScreen || top == AppRoutes.login) return;
    _loginShown = true;
    unawaited(navigator.pushNamed<void>(AppRoutes.login));
  }
}
