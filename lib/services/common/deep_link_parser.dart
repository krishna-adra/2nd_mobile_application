import 'dart:convert';

import '../../app/employer/employer_routes.dart';
import '../../app/professional/jobs/jobs_routes.dart';
import '../../app/professional/learn/learn_routes.dart';
import '../../models/common/deep_link_target.dart';
import '../../models/common/user_role.dart';
import '../../app/common/app_routes.dart';
import '../../models/professional/community_sso.dart';
import '../../models/professional/learning_listing.dart';
import '../../models/professional/listing_pricing.dart';
import '../../utils/url_crypto.dart';

const Set<String> _kJobLists = {
  'all_jobs',
  'saved_jobs',
  'recommended_jobs',
  'applied_jobs',
};
const Set<String> _kWebSchemes = {'http', 'https'};
const String _kExternalEvent = 'external_event';
const String _kSharedJobPath = 'professional_shared_job';
const String _kSharedProfilePath = 'shared_professional_profile';
const String _kSubUserPath = 'create_sub_user_password';
final RegExp _kSharedId = RegExp(r'^[A-Za-z0-9_\-]{1,128}$');

/// Turns a web link into a [DeepLinkIntent] and an intent into an app route.
/// Paths are the web's own: `/professional/jobs/<list>/<enc>`,
/// `/professional/learning/<enc slug>`, `/employer/pool/<enc>`,
/// `/professional_shared_job?id=` and `/shared_professional_profile?id=`.
class DeepLinkParser {
  DeepLinkParser({
    required this.shareHost,
    required this.scheme,
    required this._crypto,
  });

  /// Host of the web app (`devapp.2ndcareers.com`); other hosts are not ours.
  final String shareHost;

  /// Custom scheme accepted as a fallback (`secondcareers`).
  final String scheme;
  final UrlCrypto? _crypto;

  /// The web path segments of [uri], or null when the link is not for this app.
  /// A custom-scheme link carries the web path after the scheme, so
  /// `secondcareers://professional/jobs/x` reads as `/professional/jobs/x`.
  List<String>? segmentsOf(Uri uri) {
    final scheme = uri.scheme.toLowerCase();
    final List<String> segments;
    if (_kWebSchemes.contains(scheme)) {
      if (uri.host.toLowerCase() != shareHost.toLowerCase()) return null;
      segments = uri.pathSegments;
    } else if (scheme == this.scheme) {
      segments = [if (uri.host.isNotEmpty) uri.host, ...uri.pathSegments];
    } else {
      return null;
    }
    return segments.where((s) => s.isNotEmpty).toList();
  }

  /// True for paths the manifest hands to the app: an invalid id on one of
  /// these must not be re-opened in the browser, which would come back here.
  bool isClaimed(List<String> s) {
    if (s.isEmpty) return false;
    if (s[0] == _kSharedJobPath ||
        s[0] == _kSharedProfilePath ||
        s[0] == _kSubUserPath) {
      return true;
    }
    if (s.length < 2) return false;
    return (s[0] == 'professional' &&
            (s[1] == 'jobs' || s[1] == 'learning' || s[1] == 'community')) ||
        (s[0] == 'employer' && s[1] == 'pool');
  }

  /// The https address of [uri] on the web app (a custom-scheme link maps onto it).
  String webUrl(Uri uri) {
    if (_kWebSchemes.contains(uri.scheme.toLowerCase())) return uri.toString();
    final segments = segmentsOf(uri) ?? const <String>[];
    return Uri(
      scheme: 'https',
      host: shareHost,
      pathSegments: segments,
      queryParameters: uri.hasQuery ? uri.queryParameters : null,
    ).toString();
  }

  /// The intent for [uri], or null for paths the app does not open itself
  /// (those go to the browser).
  DeepLinkIntent? parse(Uri uri) {
    final s = segmentsOf(uri);
    if (s == null || s.isEmpty) return null;
    final sharedId = uri.queryParameters['id'] ?? '';
    if (s.length == 1 && s[0] == _kSharedJobPath) {
      return _shared(DeepLinkKind.sharedJob, sharedId);
    }
    if (s.length == 1 && s[0] == _kSharedProfilePath) {
      return _shared(DeepLinkKind.sharedProfile, sharedId);
    }
    if (s.length == 1 && s[0] == _kSubUserPath) {
      final email = decodeInviteEmail(uri.queryParameters['email_id'] ?? '');
      return email == null
          ? null
          : DeepLinkIntent(DeepLinkKind.subUserPassword, email);
    }
    if (s.length == 2 && s[0] == 'professional' && s[1] == 'community') {
      return DeepLinkIntent(
        DeepLinkKind.community,
        CommunitySso(
          sso: uri.queryParameters['sso'] ?? '',
          sig: uri.queryParameters['sig'] ?? '',
        ),
      );
    }
    if (s.length == 4 &&
        s[0] == 'professional' &&
        s[1] == 'jobs' &&
        _kJobLists.contains(s[2])) {
      return _job(s[3]);
    }
    if (s.length == 3 &&
        s[0] == 'professional' &&
        s[1] == 'learning' &&
        s[2] != _kExternalEvent) {
      return _event(s[2]);
    }
    if (s.length == 3 && s[0] == 'employer' && s[1] == 'pool') {
      return _pool(s[2]);
    }
    return null;
  }

  /// The email of a sub-user invite: `email_id` is the web's `encodeBase64`
  /// (UTF-8 then base64). A `+` turned into a space by the query is restored.
  /// Null when it is not base64 of a plausible email.
  static String? decodeInviteEmail(String raw) {
    final text = raw
        .trim()
        .replaceAll(' ', '+')
        .replaceAll('-', '+')
        .replaceAll('_', '/');
    if (text.isEmpty) return null;
    try {
      final email = utf8.decode(base64.decode(base64.normalize(text))).trim();
      return RegExp(r'^[^@\s]+@[^@\s]+$').hasMatch(email) ? email : null;
    } on FormatException {
      return null;
    }
  }

  DeepLinkIntent? _shared(DeepLinkKind kind, String id) =>
      _kSharedId.hasMatch(id) ? DeepLinkIntent(kind, id) : null;

  DeepLinkIntent? _job(String token) {
    final data = _crypto?.decode(token);
    final raw = data is Map ? data['job_id'] : null;
    final id = raw is num ? raw.toInt() : int.tryParse('$raw');
    return id == null || id <= 0 ? null : DeepLinkIntent(DeepLinkKind.job, id);
  }

  DeepLinkIntent? _event(String token) {
    final slug = _crypto?.decode(token);
    return slug is String && slug.isNotEmpty
        ? DeepLinkIntent(DeepLinkKind.event, slug)
        : null;
  }

  DeepLinkIntent? _pool(String token) {
    final id = _crypto?.decode(token);
    return id is num || (id is String && id.isNotEmpty)
        ? DeepLinkIntent(DeepLinkKind.poolProfile, '$id')
        : null;
  }

  /// The app route for an intent whose value is already an id (job, event,
  /// pool). Shared-page intents are resolved to one of these first.
  static DeepLinkTarget? targetFor(DeepLinkKind kind, Object value) =>
      switch (kind) {
        DeepLinkKind.job => DeepLinkTarget.route(
          JobsRoutes.detail,
          arguments: value,
          role: UserRole.professional,
        ),
        DeepLinkKind.event => DeepLinkTarget.route(
          LearnRoutes.eventDetail,
          arguments: LearningListing(
            id: 'link-$value',
            title: '',
            pricing: const ListingPricing(),
            slug: '$value',
          ),
          role: UserRole.professional,
          id: '$value',
        ),
        DeepLinkKind.poolProfile => DeepLinkTarget.route(
          EmployerRoutes.poolProfile,
          arguments: value,
          role: UserRole.employer,
        ),
        DeepLinkKind.subUserPassword => DeepLinkTarget.publicRoute(
          AppRoutes.resetPassword,
          arguments: value,
          id: '$value',
        ),
        DeepLinkKind.community => DeepLinkTarget.route(
          AppRoutes.community,
          arguments: value is CommunitySso && value.hasHandshake ? value : null,
          role: UserRole.professional,
          id: value is CommunitySso ? value.sig : null,
        ),
        _ => null,
      };
}
