import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:second_careers/models/employer/applicant_filters.dart';
import 'package:second_careers/models/employer/applicant_status.dart';
import 'package:second_careers/services/api/api_client.dart';
import 'package:second_careers/services/api/employer_endpoints.dart';
import 'package:second_careers/services/employer/applicants_service.dart';
import 'package:second_careers/store/employer/applicants_store.dart';

import '../support/memory_token_storage.dart';

Map<String, Object?> _dashboard() => {
      'job_id': 1,
      'job_list': [
        {'id': 1, 'job_title': 'CFO', 'job_status': 'opened'},
      ],
      'candidates_short_desc': [
        {'professional_id': '10', 'first_name': 'Zed', 'last_name': 'Roe'},
        {'professional_id': '11', 'first_name': 'Amy', 'last_name': 'Lee'},
      ],
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<(String, Map<String, dynamic>)> calls;

  ApplicantsStore build({String? failStatus}) {
    calls = [];
    final api = ApiClient(
      tokens: MemoryTokenStorage(),
      client: MockClient((request) async {
        final body = request.body.isEmpty ? <String, dynamic>{} : jsonDecode(request.body) as Map<String, dynamic>;
        calls.add((request.url.path, body));
        if (request.url.path == EmployerEndpoints.updateApplicationStatus && failStatus != null) {
          return http.Response(jsonEncode({'error_code': 1, 'message': failStatus, 'data': null}), 200);
        }
        final data = request.url.path == EmployerEndpoints.applicantsDashboard ? _dashboard() : <String, Object?>{};
        return http.Response(jsonEncode({'error_code': 0, 'message': 'ok', 'data': data}), 200);
      }),
    );
    return ApplicantsStore(ApplicantsService(api));
  }

  test('loads the first job and sorts applicants A-Z, then Z-A', () async {
    final store = build();
    await store.load();
    expect(store.job?.id, '1');
    expect(store.visible.map((a) => a.firstName), ['Amy', 'Zed']);
    store.setSort('desc');
    expect(store.visible.map((a) => a.firstName), ['Zed', 'Amy']);
    expect(calls.single.$2['job_status'], 'Opened');
  });

  test('search narrows by name on the device', () async {
    final store = build();
    await store.load();
    store.search('lee');
    expect(store.visible.single.firstName, 'Amy');
    expect(store.isNarrowed, isTrue);
  });

  test('a rejection without feedback is blocked before any call', () async {
    final store = build();
    await store.load();
    final before = calls.length;
    expect(await store.setStatus('10', ApplicantStatus.rejected), 'Feedback required');
    expect(calls.length, before);
  });

  test('shortlisting updates the applicant in the list', () async {
    final store = build();
    await store.load();
    expect(await store.setStatus('10', ApplicantStatus.shortlisted), isNull);
    expect(store.visible.firstWhere((a) => a.professionalId == '10').status, ApplicantStatus.shortlisted);
  });

  test('a failed status call returns the message and keeps the list', () async {
    final store = build(failStatus: 'Nope');
    await store.load();
    expect(await store.setStatus('10', ApplicantStatus.shortlisted), 'Nope');
    expect(store.visible.firstWhere((a) => a.professionalId == '10').status, isNot(ApplicantStatus.shortlisted));
  });

  test('empty filters return the web toast without a call', () async {
    final store = build();
    await store.load();
    final before = calls.length;
    expect(await store.applyFilters(const ApplicantFilters()), 'Please select at least one filter option');
    expect(calls.length, before);
  });
}
