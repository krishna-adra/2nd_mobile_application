import '../../config/cdn_url.dart';

const String _kDefaultPhotoFile = 'default_profile_picture';
const List<String> _kEmptyFolders = [
  'professional/resume/',
  'professional/cover-letter/',
];

/// The picture path to show for a candidate, or '' when there is none. The
/// web falls back to the CDN's default picture; the app shows initials then.
String applicantPhotoPath(String raw) {
  final value = raw.trim();
  return value.contains(_kDefaultPhotoFile) ? '' : value;
}

/// The stored document path, or '' when the backend sent only a folder path
/// (web: `!resume_name.endsWith("professional/resume/")`).
String applicantDocumentPath(String raw) {
  final value = raw.trim();
  if (value.isEmpty || _kEmptyFolders.any(value.endsWith)) return '';
  return value;
}

/// CDN address of a candidate's document ([path] from [applicantDocumentPath])
/// or null when there is none; web: `CDN + resume_name`.
String? applicantDocumentUrl(String path, {String? base}) =>
    resolveCdnUrl(path, base: base);
