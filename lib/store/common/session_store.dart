import 'package:flutter/foundation.dart';

import '../../models/common/session.dart';
import '../../models/common/user_role.dart';
import '../../services/api/api_exception.dart';
import '../../services/auth/auth_service.dart';
import '../../utils/token_storage.dart';
import 'role_store.dart';

/// Login state (web: `access_log` + `project_log`). Holds the session, the
/// page the user wanted before being sent to login, and the pending
/// "resend verification" token. Signing in also switches the app to the
/// role the backend reports; signing out returns it to professional.
class SessionStore extends ChangeNotifier {
  SessionStore(
    this._auth,
    this._tokens,
    this._roles, {
    bool hasToken = false,
    this.onProfessionalSignOut,
  }) : _hasToken = hasToken; // ignore: prefer_initializing_formals

  /// Called with the professional's access token just before sign-out clears
  /// it (SIL session end). Must not throw or block.
  final void Function(String token)? onProfessionalSignOut;

  final AuthService _auth;
  final TokenStorage _tokens;
  final RoleStore _roles;

  Session? _session;
  bool _busy = false;
  String? _error;
  String? _resendToken;
  String? redirectTo;
  int _epoch = 0;
  bool _hasToken;

  /// Bumps on every sign-out; session-scoped stores rebuild when it changes.
  int get epoch => _epoch;

  Session? get session => _session;
  bool get isBusy => _busy;
  String? get error => _error;
  bool get canResendVerification => _resendToken != null;

  /// True while an access token is stored. Read once at launch so route
  /// guards can decide instantly.
  bool get isSignedIn => _hasToken;

  Future<Session?> login(String email, String password) async {
    _begin();
    try {
      final result = await _auth.login(email: email, password: password);
      _resendToken = result.resendToken;
      _session = result.session;
      _hasToken = result.session != null;
      final signedIn = result.session;
      if (signedIn != null) await _roles.setRole(signedIn.userRole);
      if (result.needsEmailVerification) {
        _error = 'Please verify your email to continue.';
      }
      return result.session;
    } on ApiException catch (e) {
      _error = e.message;
      return null;
    } finally {
      _end();
    }
  }

  Future<bool> resendVerification(String email) async {
    final token = _resendToken;
    if (token == null) return false;
    try {
      await _auth.resendVerification(email: email, token: token);
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      notifyListeners();
      return false;
    }
  }

  /// Login screen mount: forgets a previous attempt's message and its
  /// pending "resend verification" token (the wanted page [redirectTo]
  /// stays). Only called while no request is running.
  void clearLoginState() {
    if (_busy || (_error == null && _resendToken == null)) return;
    _error = null;
    _resendToken = null;
    notifyListeners();
  }

  Future<String?> forgotPassword(String email) =>
      _run(() => _auth.forgotPassword(email));

  Future<String?> resetPassword(
    String email,
    String password, {
    String? token,
  }) => _run(
    () => _auth.resetPassword(email: email, password: password, token: token),
  );

  Future<void> logout() async {
    final report = onProfessionalSignOut;
    if (report != null && _roles.role == UserRole.professional) {
      final token = await _tokens.readAccess();
      if (token != null && token.isNotEmpty) report(token);
    }
    await _tokens.clear();
    await _roles.reset();
    _session = null;
    _hasToken = false;
    _epoch++;
    notifyListeners();
  }

  Future<String?> _run(Future<String> Function() action) async {
    _begin();
    try {
      return await action();
    } on ApiException catch (e) {
      _error = e.message;
      return null;
    } finally {
      _end();
    }
  }

  void _begin() {
    _busy = true;
    _error = null;
    notifyListeners();
  }

  void _end() {
    _busy = false;
    notifyListeners();
  }
}
