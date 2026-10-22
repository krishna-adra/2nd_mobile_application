import 'dart:typed_data';

import 'package:http/http.dart' as http;

const Duration _kTimeout = Duration(seconds: 30);
const int _kOk = 200;

/// Downloads a document so the viewer can show it. Replaced by a fake in tests.
abstract class DocumentLoader {
  Future<Uint8List> load(String url);
}

/// Loads documents over HTTP (a public CDN address, no auth headers).
class HttpDocumentLoader implements DocumentLoader {
  const HttpDocumentLoader();

  @override
  Future<Uint8List> load(String url) async {
    final response = await http.get(Uri.parse(url)).timeout(_kTimeout);
    if (response.statusCode != _kOk || response.bodyBytes.isEmpty) {
      throw http.ClientException('Download failed (${response.statusCode})');
    }
    return response.bodyBytes;
  }
}
