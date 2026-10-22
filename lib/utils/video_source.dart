import 'external_link.dart';

/// How a video address has to be played.
enum VideoKind { youtube, vimeo, file }

const Set<String> _kYoutubeHosts = {
  'youtube.com',
  'www.youtube.com',
  'm.youtube.com',
  'music.youtube.com',
  'youtube-nocookie.com',
  'www.youtube-nocookie.com',
  'youtu.be',
};
const Set<String> _kVimeoHosts = {
  'vimeo.com',
  'www.vimeo.com',
  'player.vimeo.com',
};
const Set<String> _kIdPrefixes = {'embed', 'shorts', 'live', 'v'};
final RegExp _youtubeId = RegExp(r'^[A-Za-z0-9_-]{11}$');

/// A playable video address: a YouTube [id], or a direct [uri] (mp4, webm,
/// m3u8 ...). Mirrors the web player, which embeds YouTube and uses a plain
/// `<video>` for everything else. Vimeo is recognised so the app can hand it
/// to the browser, as no in-app Vimeo player is available.
class VideoSource {
  const VideoSource({required this.kind, required this.uri, this.id = ''});

  final VideoKind kind;
  final Uri uri;
  final String id;

  /// Reads the web's `share_url` / an embed address. Null when it is empty or
  /// not a web address.
  static VideoSource? parse(String raw) {
    final uri = parseExternalUrl(raw);
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      return null;
    }
    final host = uri.host.toLowerCase();
    if (_kYoutubeHosts.contains(host)) {
      return VideoSource(
        kind: VideoKind.youtube,
        uri: uri,
        id: _youtubeIdOf(uri, host),
      );
    }
    if (_kVimeoHosts.contains(host)) {
      return VideoSource(kind: VideoKind.vimeo, uri: uri);
    }
    return VideoSource(kind: VideoKind.file, uri: uri);
  }

  /// True when the in-app players can play this source.
  bool get isPlayable =>
      kind == VideoKind.file || (kind == VideoKind.youtube && id.isNotEmpty);
}

String _youtubeIdOf(Uri uri, String host) {
  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  String? candidate;
  if (host == 'youtu.be') {
    candidate = segments.isEmpty ? null : segments.first;
  } else if (segments.length >= 2 && _kIdPrefixes.contains(segments.first)) {
    candidate = segments[1];
  } else {
    candidate = uri.queryParameters['v'];
  }
  return candidate != null && _youtubeId.hasMatch(candidate) ? candidate : '';
}
