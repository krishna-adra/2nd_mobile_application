import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/employer/home_job_status.dart';
import 'package:second_careers/services/employer/employer_home_service.dart';

import '../support/recording_api.dart';

/// Each call must be what `services/employer/index.js` and the Home page /
/// card / modals of the web send (path, method, body keys and value types).
void main() {
  late RecordingApi rec;
  late EmployerHomeService service;

  setUp(() {
    rec = RecordingApi();
    service = EmployerHomeService(rec.api);
  });

  group('job list', () {
    test('status filter sends opened / closed / paused to /get_new_home_dashboard', () async {
      for (final status in HomeJobStatus.values) {
        await service.fetchDashboard(status);
        expect(rec.last.method, 'POST');
        expect(rec.last.path, '/get_new_home_dashboard');
        expect(rec.last.json, {'job_status': status.apiValue});
      }
      expect(rec.calls.map((c) => c.json['job_status']), ['opened', 'closed', 'paused']);
    });

    test('a 404 "No ... found" is an empty list, not an error', () async {
      rec = RecordingApi(replies: {'/get_new_home_dashboard': RecordingApi.failure(404, 'No jobs found')});
      final dashboard = await EmployerHomeService(rec.api).fetchDashboard(HomeJobStatus.closed);
      expect(dashboard.jobs, isEmpty);
    });
  });

  group('job actions', () {
    test('open / pause: /update_status_job_post with job_id and job_status', () async {
      await service.setStatus(jobId: '101', status: HomeJobStatus.paused);
      expect(rec.last.path, '/update_status_job_post');
      expect(rec.last.json, {'job_id': 101, 'job_status': 'paused'});
    });

    test('close: candidates list then /close_job with Y and candidate ids', () async {
      rec = RecordingApi(replies: {
        '/get_applied_close_job': RecordingApi.ok([
          {'id': 9001, 'first_name': 'Ana', 'last_name': 'Roy'},
        ]),
      });
      service = EmployerHomeService(rec.api);
      final candidates = await service.fetchCloseCandidates('101');
      expect(rec.last.path, '/get_applied_close_job');
      expect(rec.last.json, {'job_id': 101});
      expect(candidates.single.id, '9001');

      await service.closeJob(jobId: '101', isRoleFilled: true, candidateIds: ['9001'], feedback: 'Great');
      expect(rec.last.path, '/close_job');
      expect(rec.last.json, {'job_id': 101, 'is_role_filled': 'Y', 'candidate_id': [9001], 'feedback': 'Great'});
    });

    test('close with the role not filled sends N and an empty candidate list', () async {
      await service.closeJob(jobId: '101', isRoleFilled: false, candidateIds: const [], feedback: 'Not needed');
      expect(rec.last.json, {'job_id': 101, 'is_role_filled': 'N', 'candidate_id': <Object>[], 'feedback': 'Not needed'});
    });

    test('close is stopped with the web messages', () {
      expect(() => service.closeJob(jobId: '101', isRoleFilled: true, candidateIds: const [], feedback: 'x'), throwsA(predicate((e) => '$e'.contains('At least one candidate'))));
      expect(() => service.closeJob(jobId: '101', isRoleFilled: false, candidateIds: const [], feedback: ''), throwsA(predicate((e) => '$e'.contains('Feedback is required'))));
      expect(rec.calls, isEmpty);
    });

    test('delete: /delete_job_post with job_id only', () async {
      await service.deleteJob('101');
      expect(rec.last.path, '/delete_job_post');
      expect(rec.last.json, {'job_id': 101});
    });

    test('assign: /assign_jobs with the six keys the web sends', () async {
      await service.assignJob(jobId: '101', managerId: 'u-priya', status: HomeJobStatus.opened, assigneeId: 'u-arjun', assigneeName: 'Arjun Mehta', isConfirmed: true);
      expect(rec.last.path, '/assign_jobs');
      expect(rec.last.json, {
        'job_id': 101,
        'employer_id': 'u-priya',
        'job_status': 'opened',
        'user_id': 'u-arjun',
        'assigning_confirmation': true,
        'assignee_name': 'Arjun Mehta',
      });
    });

    test('assign needs the confirmation, like the web validator', () {
      expect(
        () => service.assignJob(jobId: '101', managerId: 'u-priya', status: HomeJobStatus.opened, assigneeId: 'u-arjun', assigneeName: 'A', isConfirmed: false),
        throwsA(predicate((e) => '$e'.contains('Assigning confirmation is required'))),
      );
    });

    test('viewing a post asks /get_job_post with job_status "" like the web', () async {
      rec = RecordingApi(replies: {
        '/get_job_post': RecordingApi.ok([
          {'id': 101, 'job_title': 'CFO'},
        ]),
      });
      final detail = await EmployerHomeService(rec.api).fetchJob(jobId: '101');
      expect(rec.last.path, '/get_job_post');
      expect(rec.last.json, {'job_id': 101, 'job_status': ''});
      expect(detail, isNotNull);
    });
  });
}
