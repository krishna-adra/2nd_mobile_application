import 'dart:async';
import 'dart:io' show SocketException;
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'download_result.dart';

const int _kMaxRedirects = 10;
const Duration _kIdleTimeout = Duration(seconds: 30);
const Set<int> _kRedirects = {301, 302, 303, 307, 308};
const String _kDefaultName = 'download';
const String _kUnknownMime = 'application/octet-stream';
final RegExp _unsafeChars = RegExp(r'[\\/:*?"<>|\x00-\x1f]');

const Map<String, String> _kMimeByExt = {
  'pdf': 'application/pdf',
  'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  'docx':
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'doc': 'application/msword',
  'xls': 'application/vnd.ms-excel',
  'pptx': 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
  'csv': 'text/csv',
  'txt': 'text/plain',
  'png': 'image/png',
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'webp': 'image/webp',
  'zip': 'application/zip',
};

/// A fetched file.
typedef FetchedFile = ({Uint8List bytes, String name, String mime});

/// Streams a GET, following redirects (301/302/303/307/308, up to 10), so
/// signed CDN / S3 links work. [headers] go only to [headersHost] (our API),
/// never to a third-party host or a redirect target on another host.
class DownloadFetcher {
  DownloadFetcher({this.clientFactory = http.Client.new});

  final http.Client Function() clientFactory;

  /// [onProgress] gets the fraction 0..1, or null when the size is unknown.
  Future<FetchedFile> fetch(
    Uri url, {
    String? fileName,
    Map<String, String>? headers,
    String? headersHost,
    void Function(double? fraction)? onProgress,
  }) async {
    final client = clientFactory();
    try {
      var target = url;
      for (var hops = 0; hops <= _kMaxRedirects; hops++) {
        final request = http.Request('GET', target)..followRedirects = false;
        if (headers != null && target.host == headersHost) {
          request.headers.addAll(headers);
        }
        final response = await client.send(request).timeout(_kIdleTimeout);
        if (_kRedirects.contains(response.statusCode)) {
          final next = response.headers['location'];
          await response.stream.drain<void>();
          if (next == null) throw const DownloadException('Bad redirect');
          target = target.resolve(next);
          continue;
        }
        if (response.statusCode < 200 || response.statusCode > 299) {
          await response.stream.drain<void>();
          throw DownloadException('Server answered ${response.statusCode}');
        }
        return await _read(response, target, fileName, onProgress);
      }
      throw const DownloadException('Too many redirects');
    } on DownloadException {
      rethrow;
    } on TimeoutException {
      throw const DownloadException('The download timed out');
    } on SocketException {
      throw const DownloadException('No internet connection');
    } on http.ClientException {
      throw const DownloadException('No internet connection');
    } finally {
      client.close();
    }
  }

  Future<FetchedFile> _read(
    http.StreamedResponse response,
    Uri target,
    String? fileName,
    void Function(double? fraction)? onProgress,
  ) async {
    final total = response.contentLength;
    final builder = BytesBuilder(copy: false);
    onProgress?.call(total == null ? null : 0);
    await for (final chunk in response.stream.timeout(_kIdleTimeout)) {
      builder.add(chunk);
      if (total != null && total > 0) {
        onProgress?.call((builder.length / total).clamp(0, 1).toDouble());
      }
    }
    if (builder.isEmpty) throw const DownloadException('The file is empty');
    final type = _mimeOf(response.headers['content-type']);
    return (
      bytes: builder.takeBytes(),
      name: resolveFileName(
        fileName: fileName,
        disposition: response.headers['content-disposition'],
        url: target,
        mime: type,
      ),
      mime: type ?? _mimeFromName(fileName ?? target.path),
    );
  }
}

String? _mimeOf(String? contentType) {
  final type = contentType?.split(';').first.trim().toLowerCase();
  return type == null || type.isEmpty || type == _kUnknownMime ? null : type;
}

String _mimeFromName(String name) => _kMimeByExt[_extOf(name)] ?? _kUnknownMime;

String _extOf(String name) {
  final dot = name.lastIndexOf('.');
  return dot < 0 || dot == name.length - 1
      ? ''
      : name.substring(dot + 1).toLowerCase();
}

/// File name: the caller's, else Content-Disposition, else the URL path, else
/// `download` plus the extension of [mime]. Always safe as a file name.
String resolveFileName({
  String? fileName,
  String? disposition,
  required Uri url,
  String? mime,
}) {
  final candidates = [
    fileName,
    _fromDisposition(disposition),
    url.pathSegments.isEmpty
        ? null
        : Uri.decodeComponent(url.pathSegments.last),
  ];
  for (final raw in candidates) {
    final name = _clean(raw);
    if (name != null) return _withExtension(name, mime);
  }
  return _withExtension(_kDefaultName, mime);
}

String? _clean(String? raw) {
  final name = raw?.replaceAll(_unsafeChars, '-').trim();
  return name == null || name.isEmpty || name == '.' || name == '..'
      ? null
      : name;
}

String _withExtension(String name, String? mime) {
  if (_extOf(name).isNotEmpty) return name;
  for (final e in _kMimeByExt.entries) {
    if (e.value == mime) return '$name.${e.key}';
  }
  return name;
}

String? _fromDisposition(String? header) {
  if (header == null) return null;
  final star = RegExp(
    r"filename\*\s*=\s*[^']*'[^']*'([^;]+)",
    caseSensitive: false,
  ).firstMatch(header);
  if (star != null) {
    try {
      return Uri.decodeComponent(star.group(1)!.trim());
    } on ArgumentError {
      return null;
    }
  }
  final plain = RegExp(
    r'filename\s*=\s*"?([^";]+)"?',
    caseSensitive: false,
  ).firstMatch(header);
  return plain?.group(1)?.trim();
}
