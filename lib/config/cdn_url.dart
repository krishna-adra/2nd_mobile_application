import 'app_config.dart';

const String _httpScheme = 'http://';
const String _httpsScheme = 'https://';
const String _nanValue = 'nan';

/// Turns an API image value into a loadable address, or null when there is none.
///
/// Mirrors the web (`CDN base + profile_image`) and also accepts what the API may
/// send instead: an absolute address (plain `http` is upgraded, as Android blocks
/// cleartext), a protocol-relative one, or a path with a leading slash. Empty
/// values, `nan` and folder paths (ending in `/`) give null so callers show their fallback.
String? resolveCdnUrl(String? path, {String? base}) {
  final cdn = base ?? AppConfig.cdnBaseUrl;
  final value = path?.trim() ?? '';
  if (value.isEmpty || value == _nanValue || value.endsWith('/')) return null;
  if (value.startsWith(_httpsScheme)) return value;
  if (value.startsWith(_httpScheme)) {
    return '$_httpsScheme${value.substring(_httpScheme.length)}';
  }
  if (value.startsWith('//')) return 'https:$value';
  if (cdn.isEmpty) return null;
  final root = cdn.endsWith('/') ? cdn : '$cdn/';
  return '$root${value.replaceFirst(RegExp(r'^/+'), '')}';
}
