import 'user_role.dart';

/// What a web link points at, before it is turned into an app route.
enum DeepLinkKind {
  job,
  event,
  poolProfile,
  sharedJob,
  sharedProfile,

  /// Sub-user invite: the value is the invited email (public, no sign-in).
  subUserPassword,

  /// Community page: the value is a [CommunitySso] (empty when no handshake).
  community,
}

/// A parsed web link: its [kind] and the value it carries (an id or slug
/// already decrypted, or the S3 object id of a public shared page).
class DeepLinkIntent {
  const DeepLinkIntent(this.kind, this.value);

  final DeepLinkKind kind;
  final Object value;
}

/// Where a link goes in the app: a named [route] with [arguments] for [role],
/// or an [externalUrl] to open in the browser. A target with neither is empty.
class DeepLinkTarget {
  const DeepLinkTarget.route(
    String this.route, {
    this.arguments,
    required UserRole this.role,
    this.id,
  }) : externalUrl = null;

  /// A route open to a signed-out user (the sub-user password page).
  const DeepLinkTarget.publicRoute(String this.route, {this.arguments, this.id})
    : externalUrl = null,
      role = null;

  const DeepLinkTarget.external(String this.externalUrl)
    : route = null,
      arguments = null,
      role = null,
      id = null;

  final String? route;
  final Object? arguments;
  final UserRole? role;
  final String? externalUrl;

  /// Stable id of what the link opens, when [arguments] has no useful `toString`.
  final String? id;

  /// True for a route that opens without a signed-in session.
  bool get isPublic => route != null && role == null;

  /// Identity used to drop a repeated push of the same link.
  String get key =>
      route == null ? 'ext:$externalUrl' : '$route|${id ?? arguments}';
}
