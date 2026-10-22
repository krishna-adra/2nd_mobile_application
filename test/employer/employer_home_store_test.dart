import 'dart:convert';
import 'dart:io' show SocketException;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:second_careers/json/employer/employer_home_json.dart';
import 'package:second_careers/models/employer/home_job_assignee.dart';
import 'package:second_careers/models/employer/home_job_status.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/employer/employer_home_service.dart';
import 'package:second_careers/store/employer/employer_home_store.dart';

import '../support/memory_token_storage.dart';

const Map<String, dynamic> _statics = {
  'sort_options': [
    {'value': 'default', 'label': 'Default'},
    {'value': 'asc', 'label': 'A-Z'},
    {'value': 'desc', 'label': 'Z-A'},
  ],
  'status_options': [
    {'value': 'opened', 'label': 'Open', 'description': ''},
  ],
};

Map<String, dynamic> _job(int id, String title, String postedOn, {String manager = 'u-priya'}) => {
      'job_id': id,
      'job_title': title,
      'posted_on': postedOn,
      'assigned_user_name': 'Priya Nair',
      'employer_id': manager,
    };

String _dashboard() => jsonEncode({
      'error_code': 0,
      'message': 'ok',
      'data': {
        'jobs_left': 2,
        'total_jobs': 5,
        'job_list': [
          _job(1, 'Chief Financial Officer', 'Mon, 5 Oct 2026'),
          _job(2, 'VP, Operations', 'Tue, 13 Oct 2026'),
          _job(3, 'Head of People', 'Fri, 18 Sep 2026'),
        ],
      },
    });

void main() {
  late List<http.Request> requests;
  late Map<String, String> replies;
  late bool offline;

  EmployerHomeStore makeStore() {
    final api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((request) async {
        requests.add(request);
        if (offline) throw const SocketException('no route');
        final body = replies[request.url.path] ?? '{"error_code":0,"message":"ok","data":{}}';
        return http.Response(body, 200);
      }),
    );
    return EmployerHomeStore(EmployerHomeService(api), json: EmployerHomeJson.fromMap(_statics));
  }

  setUp(() {
    requests = [];
    offline = false;
    replies = {'/get_new_home_dashboard': _dashboard()};
  });

  test('loads the open posts, newest first', () async {
    final store = makeStore();
    await store.load();
    expect(jsonDecode(requests.single.body), {'job_status': 'opened'});
    expect(store.visibleJobs.map((j) => j.id), ['2', '1', '3']);
    expect(store.isLoading, isFalse);
    expect(store.dashboard!.remainingPostsLabel, '2/5');
  });

  test('searches by title and sorts A-Z and Z-A on the device', () async {
    final store = makeStore();
    await store.load();
    store.setQuery('  operations ');
    expect(store.visibleJobs.map((j) => j.title), ['VP, Operations']);
    store.setQuery('');
    store.setSort('asc');
    expect(store.visibleJobs.map((j) => j.title), ['Chief Financial Officer', 'Head of People', 'VP, Operations']);
    store.setSort('desc');
    expect(store.visibleJobs.map((j) => j.title), ['VP, Operations', 'Head of People', 'Chief Financial Officer']);
    expect(requests, hasLength(1));
  });

  test('a status filter reloads with that status', () async {
    final store = makeStore();
    await store.load();
    await store.setStatusFilter(HomeJobStatus.paused);
    expect(jsonDecode(requests.last.body), {'job_status': 'paused'});
    expect(store.status, HomeJobStatus.paused);
  });

  test('offline loads set the offline flag', () async {
    offline = true;
    final store = makeStore();
    await store.load();
    expect(store.isOffline, isTrue);
    expect(store.dashboard, isNull);
  });

  test('a backend refusal becomes the error message', () async {
    replies['/get_new_home_dashboard'] = jsonEncode({'error_code': 500, 'message': 'Server is busy', 'data': null});
    final store = makeStore();
    await store.load();
    expect(store.error, 'Server is busy');
  });

  test('pausing a post sends the status and drops it from the list', () async {
    final store = makeStore();
    await store.load();
    final job = store.visibleJobs.first;
    final error = await store.changeStatus(job, HomeJobStatus.paused);
    expect(error, isNull);
    expect(jsonDecode(requests.last.body), {'job_id': 2, 'job_status': 'paused'});
    expect(store.visibleJobs.map((j) => j.id), ['1', '3']);
  });

  test('a refused status change keeps the post and returns the message', () async {
    final store = makeStore();
    await store.load();
    replies['/update_status_job_post'] = jsonEncode({'error_code': 400, 'message': 'Cannot pause', 'data': null});
    final error = await store.changeStatus(store.visibleJobs.first, HomeJobStatus.paused);
    expect(error, 'Cannot pause');
    expect(store.visibleJobs, hasLength(3));
  });

  test('closing sends the role flag, hired ids and feedback', () async {
    final store = makeStore();
    await store.load();
    final job = store.visibleJobs.first;
    final error = await store.closeJob(job, isRoleFilled: true, candidateIds: ['9001'], feedback: 'Smooth process');
    expect(error, isNull);
    expect(jsonDecode(requests.last.body), {'job_id': 2, 'is_role_filled': 'Y', 'candidate_id': [9001], 'feedback': 'Smooth process'});
    expect(store.visibleJobs, hasLength(2));
  });

  test('closing a filled role without a hire is stopped with the web message', () async {
    final store = makeStore();
    await store.load();
    final before = requests.length;
    final error = await store.closeJob(store.visibleJobs.first, isRoleFilled: true, candidateIds: [], feedback: 'x');
    expect(error, 'At least one candidate is required when role is filled');
    expect(requests, hasLength(before));
  });

  test('assigning updates the manager shown on the card', () async {
    final store = makeStore();
    await store.load();
    final job = store.visibleJobs.first;
    const arjun = HomeJobAssignee(userId: 'u-arjun', name: 'Arjun Mehta', roleLabel: 'Admin');
    replies['/assign_jobs'] = jsonEncode({'error_code': 200, 'message': 'ok', 'data': {}});
    final error = await store.assignJob(job, arjun, isConfirmed: true);
    expect(error, isNull);
    final body = jsonDecode(requests.last.body) as Map<String, dynamic>;
    expect(body['user_id'], 'u-arjun');
    expect(body['employer_id'], 'u-priya');
    expect(body['job_status'], 'opened');
    final updated = store.visibleJobs.firstWhere((j) => j.id == job.id);
    expect(updated.assignedUserName, 'Arjun Mehta');
    expect(updated.managerId, 'u-arjun');
  });

  test('assigning without the confirmation is stopped', () async {
    final store = makeStore();
    await store.load();
    const arjun = HomeJobAssignee(userId: 'u-arjun', name: 'Arjun Mehta', roleLabel: 'Admin');
    final error = await store.assignJob(store.visibleJobs.first, arjun, isConfirmed: false);
    expect(error, 'Assigning confirmation is required');
  });

  test('deleting removes the post', () async {
    final store = makeStore();
    await store.load();
    final error = await store.deleteJob(store.visibleJobs.first);
    expect(error, isNull);
    expect(jsonDecode(requests.last.body), {'job_id': 2});
    expect(store.visibleJobs, hasLength(2));
  });

  test('an offline write returns the offline message', () async {
    final store = makeStore();
    await store.load();
    offline = true;
    final error = await store.deleteJob(store.visibleJobs.first);
    expect(error, contains('offline'));
    expect(store.visibleJobs, hasLength(3));
  });
}
