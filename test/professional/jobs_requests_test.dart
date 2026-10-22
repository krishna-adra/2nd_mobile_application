import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/professional/job.dart';
import 'package:second_careers/models/professional/job_filters.dart';
import 'package:second_careers/services/professional/jobs_service.dart';
import 'package:second_careers/store/professional/job_detail_store.dart';
import 'package:second_careers/store/professional/jobs_store.dart';

import '../support/recording_client.dart';

Map<String, dynamic> _job(int id, {String saved = 'unsaved', String? pricing = 'Gold'}) => {
      'id': id,
      'job_title': 'Job $id',
      'pricing_category': pricing,
      'saved_status': saved,
      'total_count': 1,
    };

Map<String, dynamic> _ok(Object data) => {'error_code': 0, 'data': data};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('web requests', () {
    late RecordingBackend backend;
    late JobsService service;

    setUp(() {
      backend = RecordingBackend();
      service = JobsService(backend.api);
    });

    test('all jobs: /professional_dashboard with the user country and no filter', () async {
      await service.fetchAll(page: 2, sort: 'asc', country: 'India');
      final r = backend.requests.single;
      expect(r.method, 'POST');
      expect(r.path, '/professional_dashboard');
      expect(r.json, {'page_number': 2, 'professional_id': 0, 'key': 'sort', 'param': 'asc', 'country': 'India', 'job_id': ''});
    });

    test('default sort sends empty key and param', () async {
      await service.fetchAll(page: 1);
      expect(backend.requests.single.json['key'], '');
      expect(backend.requests.single.json['param'], '');
    });

    test('search and filters: /admin_jobs_meilisearch, 1-based page, web keys', () async {
      const filters = JobFilters(
        sectors: ['Finance'],
        specialisations: ['Sales'],
        jobTypes: ['Contract'],
        cities: ['Pune, India', 'Austin, United States'],
        country: 'All',
      );
      await service.search(filters: filters, text: 'lead', page: 3);
      final r = backend.requests.single;
      expect(r.path, '/admin_jobs_meilisearch');
      expect(r.json, {
        'skills': <String>[],
        'sector': ['Finance'],
        'specialisation': ['Sales'],
        'workplace_type': <String>[],
        'location': [
          {'city': 'Pune', 'country': 'India'},
          {'city': 'Austin', 'country': 'United States'},
        ],
        'cities': ['Pune, India', 'Austin, United States'],
        'job_type': ['Contract'],
        'work_schedule': <String>[],
        'job_status': ['opened'],
        'plan': <String>[],
        'ctc_range': '',
        'country': 'Others',
        'search_text': 'lead',
        'page_number': 3,
      });
      expect(r.json.containsKey('city'), isFalse);
      expect(r.json.containsKey('sectors'), isFalse);
    });

    test('recommended is a GET without a body', () async {
      await service.fetchRecommended();
      final r = backend.requests.single;
      expect(r.method, 'GET');
      expect(r.path, '/professional_recommended');
      expect(r.body, isNull);
    });

    test('applied and saved lists share the list body; searches send page and text only', () async {
      await service.fetchApplied(page: 1, sort: 'by_date_asc');
      await service.fetchSaved(page: 2);
      await service.searchApplied(text: 'cfo', page: 1);
      await service.searchSaved(text: 'cto', page: 2);
      expect(backend.requests.map((r) => r.path), ['/professional_applied_jobs', '/professional_saved_jobs', '/search_result_applied', '/search_result_saved']);
      expect(backend.requests[0].json, {'page_number': 1, 'professional_id': 0, 'key': 'sort', 'param': 'by_date_asc'});
      expect(backend.requests[1].json, {'page_number': 2, 'professional_id': 0, 'key': '', 'param': ''});
      expect(backend.requests[2].json, {'page_number': 1, 'search_text': 'cfo'});
      expect(backend.requests[3].json, {'page_number': 2, 'search_text': 'cto'});
    });

    test('save, unsave, detail, hint, feedback and share payloads', () async {
      await service.save(5);
      await service.unsave(5);
      await service.fetchDetail(5);
      await service.fetchHint(5);
      await service.sendFeedback(jobId: 5, isThumbUp: false, actionType: 'not_interested', options: ['Junior role'], text: 'why');
      await service.fetchShareLink(77);
      final json = {for (final r in backend.requests) r.path: r.json};
      expect(json['/professional_job_save'], {'job_id': 5});
      expect(json['/unsave_job'], {'job_id': 5});
      expect(json['/selected_job_details'], {'job_id': '5'});
      expect(json['/get_recommended_job_hint'], {'job_id': '5'});
      expect(json['/professional_recommendation_feedback'], {
        'job_id': 5,
        'thumb_type': 'down',
        'action_type': 'not_interested',
        'selected_options': ['Junior role'],
        'professional_recommendation_feedback_text': 'why',
      });
      expect(json['/admin_get_public_job_link'], {'job_id': 77});
    });

    test('share link uses the job reference id when there is one', () {
      expect(Job.fromJson({'id': 4, 'job_reference_id': '123'}).shareJobId, 123);
      expect(Job.fromJson({'id': 4}).shareJobId, 4);
    });

    test('apply is multipart with the web field names', () async {
      await service.apply(jobId: 9, answers: const [(questionId: '1', answer: 'Yes')], resumeName: 'cv.pdf', requiresResume: true);
      final r = backend.requests.single;
      expect(r.path, '/professional_job_apply');
      expect(r.fields['job_id'], '9');
      expect(r.fields['resume_name'], 'cv.pdf');
      expect(r.fields['status_questions_list'], '1');
      expect(r.fields['questions_list[0][question_id]'], '1');
      expect(r.fields['questions_list[0][answer]'], 'Yes');
    });

    test('404 "no jobs found" is an empty list, not an error', () async {
      backend.replies['/professional_saved_jobs'] = (_) => {'error_code': 404, 'message': 'No jobs found'};
      final page = await service.fetchSaved(page: 1);
      expect(page.jobs, isEmpty);
      expect(page.totalCount, 0);
    });

    test('saved list data may be a bare array with total_count on the first job', () async {
      backend.replies['/professional_saved_jobs'] = (_) => _ok([_job(1), _job(2)]);
      final page = await service.fetchSaved(page: 1);
      expect(page.jobs.map((j) => j.id), [1, 2]);
      expect(page.totalCount, 1);
    });
  });

  group('save flow', () {
    late RecordingBackend backend;
    late JobsStore lists;
    late JobDetailStore detail;
    var saved = <Map<String, dynamic>>[];

    setUp(() {
      saved = [];
      backend = RecordingBackend(replies: {
        '/professional_saved_jobs': (_) => _ok([for (final j in saved) j]),
        '/professional_dashboard': (_) => _ok({'job_details': [_job(1), _job(2)], 'total_count': 2}),
        '/professional_job_save': (_) => {'error_code': 0},
        '/unsave_job': (_) => {'error_code': 0},
      });
      final service = JobsService(backend.api);
      lists = JobsStore(service);
      detail = JobDetailStore(service, lists);
    });

    test('saving shows the job on the Saved tab at once and after a silent reload', () async {
      await lists.load(JobsTab.all);
      await lists.load(JobsTab.saved);
      expect(lists.listOf(JobsTab.saved).jobs, isEmpty);

      final job = lists.listOf(JobsTab.all).jobs.first;
      saved = [_job(job.id, saved: 'saved')];
      final result = await detail.save(job);

      expect(result.ok, isTrue);
      expect(backend.to('/professional_job_save').single.json, {'job_id': job.id});
      expect(lists.listOf(JobsTab.saved).jobs.map((j) => j.id), [job.id]);
      expect(lists.listOf(JobsTab.all).jobs.first.isSaved, isTrue);

      final before = backend.to('/professional_saved_jobs').length;
      await lists.load(JobsTab.saved);
      expect(backend.to('/professional_saved_jobs').length, before + 1);
      expect(lists.listOf(JobsTab.saved).jobs.single.isSaved, isTrue);
    });

    test('a saved job cannot be un-saved from All jobs', () async {
      await lists.load(JobsTab.all);
      final job = lists.listOf(JobsTab.all).jobs.first;
      await detail.save(job);
      final savedJob = lists.listOf(JobsTab.all).jobs.first;
      final again = await detail.save(savedJob);

      expect(again.ok, isTrue);
      expect(backend.to('/professional_job_save'), hasLength(1));
      expect(backend.to('/unsave_job'), isEmpty);
      expect(lists.listOf(JobsTab.all).jobs.first.isSaved, isTrue);
    });

    test('Remove on the Saved tab un-saves and drops the card', () async {
      saved = [_job(1, saved: 'saved'), _job(2, saved: 'saved')];
      await lists.load(JobsTab.saved);
      expect(lists.listOf(JobsTab.saved).jobs, hasLength(2));

      saved = [_job(2, saved: 'saved')];
      await detail.removeSaved(lists.listOf(JobsTab.saved).jobs.first);

      expect(backend.to('/unsave_job').single.json, {'job_id': 1});
      expect(lists.listOf(JobsTab.saved).jobs.map((j) => j.id), [2]);
    });
  });
}
