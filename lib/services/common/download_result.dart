import 'dart:convert';
import 'dart:typed_data';

/// A file the app saved for the user.
class DownloadResult {
  const DownloadResult({
    required this.uri,
    required this.name,
    required this.mime,
    required this.size,
    this.path,
    this.isShared = false,
    this.bytes,
  });

  /// `content://` address on Android 10+ (a FileProvider address on 9 and
  /// below); the way other apps open the file.
  final String uri;
  final String name;
  final String mime;

  /// Bytes the platform reports as written.
  final int size;

  /// Real file path when the platform exposes it, else null.
  final String? path;

  /// True when the file went through the share sheet (iOS) instead of a
  /// Downloads folder, so there is nothing to open later.
  final bool isShared;

  /// The saved content, kept so Share works (the saved copy is not readable
  /// by path on Android 10+).
  final Uint8List? bytes;

  /// This result carrying [content].
  DownloadResult withBytes(Uint8List content) => DownloadResult(
    uri: uri,
    name: name,
    mime: mime,
    size: size,
    path: path,
    isShared: isShared,
    bytes: content,
  );

  /// Notification tap payload.
  String toPayload() => jsonEncode({'uri': uri, 'mime': mime});

  /// Reads a [toPayload] string; null when it is not one.
  static ({String uri, String mime})? parsePayload(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final map = jsonDecode(payload);
      if (map is! Map || map['uri'] is! String || map['mime'] is! String) {
        return null;
      }
      return (uri: map['uri'] as String, mime: map['mime'] as String);
    } on FormatException {
      return null;
    }
  }
}

/// The file could not be written, or what was written is not the file.
class DownloadException implements Exception {
  const DownloadException(this.message);

  final String message;

  @override
  String toString() => 'DownloadException: $message';
}
