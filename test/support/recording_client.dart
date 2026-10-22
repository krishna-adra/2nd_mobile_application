import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:second_careers/services/api/api_client.dart';

import 'memory_token_storage.dart';

/// One request the app sent: method, path, query and the JSON body (or the
/// multipart text fields).
class RecordedRequest {
  RecordedRequest(this.method, this.path, this.query, this.body, this.fields);

  final String method;
  final String path;
  final Map<String, String> query;
  final Object? body;
  final Map<String, String> fields;

  Map<String, dynamic> get json => body is Map<String, dynamic> ? body! as Map<String, dynamic> : const {};
}

/// Answers by path; unknown paths get `{error_code: 0, data: {}}`.
typedef Reply = Map<String, dynamic> Function(RecordedRequest request);

/// A recording stand-in for the backend: assert on [requests] to check the exact
/// calls the app makes, and script answers with [replies].
class RecordingBackend {
  RecordingBackend({Map<String, Reply>? replies}) : replies = replies ?? {} {
    api = ApiClient(tokens: MemoryTokenStorage(), client: MockClient(_handle));
  }

  late final ApiClient api;
  final Map<String, Reply> replies;
  final List<RecordedRequest> requests = [];

  Future<http.Response> _handle(http.Request request) async {
    final isForm = (request.headers['content-type'] ?? '').startsWith('multipart');
    final recorded = RecordedRequest(
      request.method,
      request.url.path,
      request.url.queryParameters,
      request.body.isEmpty || isForm ? null : jsonDecode(request.body),
      isForm ? _formFields(request.body) : const {},
    );
    requests.add(recorded);
    final reply = replies[request.url.path]?.call(recorded) ?? {'error_code': 0, 'data': {}};
    return http.Response(jsonEncode(reply), 200, headers: {'content-type': 'application/json; charset=utf-8'});
  }

  Map<String, String> _formFields(String body) {
    final fields = <String, String>{};
    final pattern = RegExp(r'name="([^"]+)"\r\n\r\n(.*?)\r\n--', dotAll: true);
    for (final m in pattern.allMatches(body)) {
      fields[m.group(1)!] = m.group(2)!;
    }
    return fields;
  }

  /// Requests sent to [path], oldest first.
  List<RecordedRequest> to(String path) => requests.where((r) => r.path == path).toList();
}
