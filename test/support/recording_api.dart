import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:second_careers/models/common/user_role.dart';
import 'package:second_careers/services/api/api_client.dart';

import 'memory_token_storage.dart';

/// One request the app sent: what the web's axios call would have sent.
class SentRequest {
  SentRequest({required this.method, required this.path, required this.query, required this.json, required this.fields, required this.files});

  final String method;
  final String path;
  final Map<String, String> query;

  /// The JSON body; empty for a GET or a multipart form.
  final Map<String, dynamic> json;

  /// Multipart text fields, in the order they were sent.
  final List<MapEntry<String, String>> fields;

  /// Multipart file parts as `field:filename`.
  final List<String> files;

  String field(String name) => fields.firstWhere((f) => f.key == name).value;
}

final RegExp _part = RegExp(r'name="([^"]+)"(?:; filename="([^"]*)")?\r\n(?:[^\r\n]+\r\n)*\r\n([\s\S]*?)\r\n--', multiLine: true);

/// An [ApiClient] on a mock transport that records every request and answers
/// with [replies] (full response envelopes by path), or an empty success.
class RecordingApi {
  RecordingApi({Map<String, Object> replies = const {}}) : replies = {...replies} {
    api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((request) async {
        final isForm = (request.headers['content-type'] ?? '').startsWith('multipart/form-data');
        final fields = <MapEntry<String, String>>[];
        final files = <String>[];
        if (isForm) {
          for (final m in _part.allMatches('${request.body}\r\n--')) {
            if (m.group(2) != null) {
              files.add('${m.group(1)}:${m.group(2)}');
            } else {
              fields.add(MapEntry(m.group(1)!, m.group(3)!));
            }
          }
        }
        calls.add(SentRequest(
          method: request.method,
          path: request.url.path,
          query: request.url.queryParameters,
          json: !isForm && request.body.isNotEmpty ? jsonDecode(request.body) as Map<String, dynamic> : const {},
          fields: fields,
          files: files,
        ));
        final reply = this.replies[request.url.path] ?? {'error_code': 0, 'message': 'ok', 'data': <String, dynamic>{}};
        return http.Response(jsonEncode(reply), 200, headers: {'content-type': 'application/json'});
      }),
    )..role = UserRole.employer;
  }

  late final ApiClient api;
  final Map<String, Object> replies;
  final List<SentRequest> calls = [];

  SentRequest get last => calls.last;

  /// The envelope the backend answers with for [data].
  static Map<String, Object?> ok(Object? data, {int code = 0}) => {'error_code': code, 'message': 'ok', 'data': data};

  static Map<String, Object?> failure(int code, String message) => {'error_code': code, 'message': message};
}
