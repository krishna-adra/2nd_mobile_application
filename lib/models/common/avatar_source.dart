const String _kDefaultAvatarPath =
    'professional/profile-pic/default_profile_picture.png';

/// The one place that decides which CDN picture an avatar shows.
///
/// Web: `CDN + (profile_image || 'professional/profile-pic/default_profile_picture.png')`
/// in the header, both profile pages and the account modals, for professionals
/// and employers alike. An uploaded photo wins, otherwise the default picture
/// (which the web also stores after a delete); the widgets show initials only
/// when that picture fails to load.
abstract final class AvatarSource {
  /// CDN path of the default profile picture.
  static const String defaultPath = _kDefaultAvatarPath;

  /// Whether [path] is one of the backend's default pictures.
  static bool isDefault(String? path) =>
      (path ?? '').contains('default_profile_picture');

  /// The CDN path to show for the stored [path]. A real photo gets `?v=[version]`
  /// when [version] is above 0, so an overwritten file is fetched again.
  static String resolve(String? path, {int version = 0}) {
    final value = (path ?? '').trim();
    if (value.isEmpty || value == 'nan') return _kDefaultAvatarPath;
    if (version <= 0 || isDefault(value)) return value;
    return value.contains('?') ? '$value&v=$version' : '$value?v=$version';
  }
}
