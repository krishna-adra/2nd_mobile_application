import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../models/common/deep_link_target.dart';

const Duration _kTimeout = Duration(seconds: 10);
const int _kOk = 200;

/// Reads the id behind a public shared page. Those pages
/// (`/professional_shared_job?id=`, `/shared_professional_profile?id=`) load a
/// JSON snapshot through the web's public `/api/s3_jobs` and `/api/s3_profile`
/// routes; the snapshot carries `job_id` / `professional_id`. Returns null when
/// the snapshot cannot be read, so the link falls back to the browser.
class SharedLinkResolver {
  SharedLinkResolver({required this.shareBaseUrl, http.Client? client})
    : _client = client ?? http.Client();

  final String shareBaseUrl;
  final http.Client _client;

  /// The job id (`int`) or professional id (`String`) for a shared-page intent.
  Future<Object?> resolve(DeepLinkIntent intent) async {
    final isJob = intent.kind == DeepLinkKind.sharedJob;
    final route = isJob ? 'api/s3_jobs' : 'api/s3_profile';
    final base = Uri.parse(shareBaseUrl);
    final uri = base.replace(
      path: '/$route',
      queryParameters: {'id': '${intent.value}'},
    );
    try {
      final res = await _client.get(uri).timeout(_kTimeout);
      if (res.statusCode != _kOk) return null;
      final body = jsonDecode(res.body);
      final data = body is Map ? body['data'] : null;
      if (data is! Map) return null;
      final raw = data[isJob ? 'job_id' : 'professional_id'];
      if (raw == null) return null;
      if (!isJob) return '$raw';
      return raw is num ? raw.toInt() : int.tryParse('$raw');
    } on Object {
      return null;
    }
  }
}
