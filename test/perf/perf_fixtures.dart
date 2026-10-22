import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Where each endpoint keeps its repeating list inside the fixture.
const Map<String, List<String>> _listPaths = {
  '/admin_jobs_meilisearch': ['data', 'job_details'],
  '/professional_recommended': ['data', 'job_details'],
  '/professional_applied_jobs': ['data', 'job_details'],
  '/professional_saved_jobs': ['data', 'job_details'],
  '/professional_notifications': ['data'],
  '/get_new_home_dashboard': ['data', 'job_list'],
  '/pool_dashboard_view': ['data', 'final_result'],
  '/candidates_dashboard_view': ['data', 'candidates_short_desc'],
};

const List<String> _idKeys = ['id', 'job_id', 'professional_id', 'listing_id'];
const int _idBase = 100000;

/// Repeats the first entry of [list] until it holds [count] items, each with a
/// unique id, so lists are long enough to scroll like production ones.
List<Object?> inflate(List<Object?> list, int count) {
  if (list.isEmpty) return list;
  final out = <Object?>[];
  for (var i = 0; i < count; i++) {
    final src = list[i % list.length];
    final item = Map<String, dynamic>.from(jsonDecode(jsonEncode(src)) as Map);
    for (final key in _idKeys) {
      if (item[key] is int) item[key] = _idBase + i;
    }
    out.add(item);
  }
  return out;
}

String _read(String name, String folder) {
  final role = File('assets/mock/$folder$name.json');
  return (role.existsSync() ? role : File('assets/mock/$name.json'))
      .readAsStringSync();
}

/// Serves `assets/mock` fixtures by path (employer folder first for the
/// employer role); the known list endpoints return [itemCount] entries.
/// Requests seen by [fixtureClient], by `METHOD path`.
final Map<String, int> requestCounts = {};

MockClient fixtureClient({int itemCount = 60}) => MockClient((request) async {
  final path = request.url.path;
  requestCounts.update(
    '${request.method} $path',
    (v) => v + 1,
    ifAbsent: () => 1,
  );
  final isEmployer = request.headers['x-role'] == 'employer';
  final name = path.substring(1);
  final fileExists =
      File('assets/mock/${isEmployer ? 'employer/' : ''}$name.json')
          .existsSync() ||
      File('assets/mock/$name.json').existsSync();
  if (!fileExists)
    return http.Response('{"error_code":0,"message":"ok","data":{}}', 200);
  final doc = jsonDecode(
    _read(name, isEmployer ? 'employer/' : ''),
  ) as Map<String, dynamic>;
  final keys = _listPaths[path];
  if (keys != null) {
    Map<String, dynamic> node = doc;
    for (final key in keys.take(keys.length - 1)) {
      node = node[key] as Map<String, dynamic>;
    }
    final last = keys.last;
    if (node[last] is List)
      node[last] = inflate((node[last] as List).cast<Object?>(), itemCount);
    for (final total in ['total_count', 'total_professionals']) {
      if (node[total] is int) node[total] = itemCount * 3;
    }
  }
  return http.Response(
    jsonEncode(doc),
    200,
    headers: {'content-type': 'application/json'},
  );
});
