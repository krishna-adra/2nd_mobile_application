import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/common/picked_document.dart';
import 'package:second_careers/models/employer/applicant_filters.dart';
import 'package:second_careers/models/employer/applicant_status.dart';
import 'package:second_careers/models/employer/interview_invite.dart';
import 'package:second_careers/models/employer/interview_message.dart';
import 'package:second_careers/services/employer/applicant_outreach_service.dart';
import 'package:second_careers/services/employer/applicants_service.dart';
import 'package:second_careers/store/employer/applicants_store.dart';
import 'package:second_careers/store/employer/best_fit_store.dart';
import 'package:second_careers/store/employer/invited_applicants_store.dart';

import '../support/recording_api.dart';

Map<String, Object?> _dashboard() => RecordingApi.ok({
      'job_id': 7,
      'job_list': [
        {'id': 7, 'job_title': 'CFO', 'job_status': 'opened'},
        {'id': 8, 'job_title': 'COO', 'job_status': 'opened'},
      ],
      'candidates_short_desc': [
        {'professional_id': '10', 'first_name': 'Zed', 'last_name': 'Roe'},
      ],
    });

/// Every call must be what the web Applicants layout, root layout, cards and
/// modals send (path, method, body keys, value types).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late RecordingApi rec;
  late ApplicantsStore store;

  setUp(() {
    rec = RecordingApi(replies: {'/candidates_dashboard_view': _dashboard()});
    store = ApplicantsStore(ApplicantsService(rec.api));
  });

  group('applicants list', () {
    test('first load: empty job id and job_status Opened', () async {
      await store.load();
      expect(rec.last.path, '/candidates_dashboard_view');
      expect(rec.last.method, 'POST');
      expect(rec.last.json, {'job_id': '', 'job_status': 'Opened'});
      expect(store.job?.id, '7');
    });

    test('status filter reloads with an empty job id; Closed and Paused keep their label', () async {
      await store.load();
      await store.applyStatusAndCategory(jobStatus: 'Closed', category: 'All');
      expect(rec.last.json, {'job_id': '', 'job_status': 'Closed'});
      await store.applyStatusAndCategory(jobStatus: 'Paused', category: 'All');
      expect(rec.last.json, {'job_id': '', 'job_status': 'Paused'});
      await store.applyStatusAndCategory(jobStatus: 'Open', category: 'All');
      expect(rec.last.json, {'job_id': '', 'job_status': 'Opened'});
    });

    test('role selector sends the job id (a number) with the status', () async {
      await store.load();
      await store.selectJob(store.jobs.last);
      expect(rec.last.json, {'job_id': 8, 'job_status': 'Opened'});
    });

    test('view applicants from a job card: that job and its status', () async {
      await store.openJob(jobId: '7', status: 'paused');
      expect(rec.last.json, {'job_id': 7, 'job_status': 'Paused'});
    });

    test('category filter: /filter_by_application_status with job_id and the category label', () async {
      await store.load();
      await store.applyStatusAndCategory(jobStatus: 'Open', category: 'Not Reviewed');
      expect(rec.last.path, '/filter_by_application_status');
      expect(rec.last.json, {'job_id': 7, 'status': 'Not Reviewed'});
    });

    test('category All goes back to the dashboard with the job id', () async {
      await store.load();
      await store.applyStatusAndCategory(jobStatus: 'Open', category: 'Shortlisted');
      await store.applyStatusAndCategory(jobStatus: 'Open', category: 'All');
      expect(rec.last.path, '/candidates_dashboard_view');
      expect(rec.last.json, {'job_id': 7, 'job_status': 'Opened'});
    });

    test('sort and search stay on the device (no request)', () async {
      await store.load();
      final before = rec.calls.length;
      store.setSort('desc');
      store.search('zed');
      expect(rec.calls.length, before);
      expect(store.visible.single.professionalId, '10');
    });

    test('a 404 for a category or filter is an empty list', () async {
      rec.replies['/filter_by_application_status'] = RecordingApi.failure(404, 'No applicants found');
      rec.replies['/filter_professionals'] = RecordingApi.failure(404, 'No applicants found');
      await store.load();
      await store.applyStatusAndCategory(jobStatus: 'Open', category: 'Hired');
      expect(store.error, isNull);
      expect(store.visible, isEmpty);
      expect(await store.applyFilters(const ApplicantFilters(skills: ['Budgeting'])), isNull);
      expect(store.error, isNull);
      expect(store.visible, isEmpty);
    });
  });

  group('filter sheet', () {
    test('skills and cities: city and country joined with &&&&& and the job id as a number', () async {
      await store.load();
      await store.applyFilters(const ApplicantFilters(skills: ['Budgeting', 'Strategy'], cities: ['Pune, India', 'Austin, United States']));
      expect(rec.last.path, '/filter_professionals');
      expect(rec.last.json, {
        'job_id': 7,
        'skills': ['Budgeting', 'Strategy'],
        'location': ['Pune&&&&&India', 'Austin&&&&&United States'],
      });
    });

    test('only skills still sends an empty location list, only cities an empty skills list', () async {
      await store.load();
      await store.applyFilters(const ApplicantFilters(skills: ['Budgeting']));
      expect(rec.last.json['location'], <Object>[]);
      await store.applyFilters(const ApplicantFilters(cities: ['Pune, India']));
      expect(rec.last.json['skills'], <Object>[]);
    });

    test('nothing chosen is stopped with the web toast and sends no request', () async {
      await store.load();
      final calls = rec.calls.length;
      expect(await store.applyFilters(const ApplicantFilters()), 'Please select at least one filter option');
      expect(rec.calls.length, calls);
    });

    test('clearing the filter reloads the dashboard for the job', () async {
      await store.load();
      await store.applyFilters(const ApplicantFilters(skills: ['Budgeting']));
      await store.clearFilters();
      expect(rec.last.path, '/candidates_dashboard_view');
      expect(rec.last.json, {'job_id': 7, 'job_status': 'Opened'});
    });
  });

  group('applicant actions', () {
    late ApplicantsService service;
    setUp(() => service = ApplicantsService(rec.api));

    test('detail: /get_selected_professional_detail with job_id and professional_id', () async {
      await service.fetchDetail(jobId: '7', professionalId: '10');
      expect(rec.last.path, '/get_selected_professional_detail');
      expect(rec.last.json, {'job_id': 7, 'professional_id': 10});
    });

    test('shortlist, undo and reject bodies', () async {
      await service.updateStatus(jobId: '7', professionalId: '10', status: ApplicantStatus.shortlisted.requestValue);
      expect(rec.last.path, '/update_application_status');
      expect(rec.last.json, {'job_id': 7, 'professional_id': 10, 'status': 'shortlisted', 'feedback': ''});
      await service.updateStatus(jobId: '7', professionalId: '10', status: ApplicantStatus.notReviewed.requestValue);
      expect(rec.last.json['status'], 'not reviewed');
      await service.updateStatus(jobId: '7', professionalId: '10', status: ApplicantStatus.rejected.requestValue, feedback: 'Another candidate selected#####Thanks');
      expect(rec.last.json['status'], 'rejected');
      expect(rec.last.json['feedback'], 'Another candidate selected#####Thanks');
    });

    test('a rejection without feedback is stopped like the web', () async {
      await store.load();
      final calls = rec.calls.length;
      expect(await store.setStatus('10', ApplicantStatus.rejected), 'Feedback required');
      expect(rec.calls.length, calls);
    });

    test('notes: save and clear bodies', () async {
      await service.saveNotes(jobId: '7', professionalId: '10', notes: 'Strong');
      expect(rec.last.path, '/update_custom_notes');
      expect(rec.last.json, {'custom_notes': 'Strong', 'type': 'update_notes', 'professional_id': 10, 'job_id': 7});
      await service.saveNotes(jobId: '7', professionalId: '10', notes: '');
      expect(rec.last.json, {'custom_notes': '', 'type': 'clear_notes', 'professional_id': 10, 'job_id': 7});
    });
  });

  group('invite to interview (multipart)', () {
    test('fields job_id, email_id, professional_id, message, subject; files under file; no schedule keys', () async {
      final outreach = ApplicantOutreachService(rec.api);
      final doc = PickedDocument(name: 'agenda.pdf', size: 3, bytes: Uint8List.fromList([1, 2, 3]));
      await outreach.inviteToInterview(InterviewInvite(
        jobId: '7',
        professionalId: '10',
        email: 'ana@example.com',
        subject: 'Interview for CFO',
        message: 'Hello\n\nPlease pick a slot.',
        schedule: InviteSchedule.link,
        meetingUrl: 'https://cal.example.com/x',
        attachments: [doc, doc],
      ));
      final sent = rec.last;
      expect(sent.path, '/update_interview_status');
      expect(sent.method, 'POST');
      expect(sent.fields.map((f) => f.key).toSet(), {'job_id', 'email_id', 'professional_id', 'message', 'subject'});
      expect(sent.field('job_id'), '7');
      expect(sent.field('email_id'), 'ana@example.com');
      expect(sent.field('professional_id'), '10');
      expect(sent.field('subject'), 'Interview for CFO');
      expect(sent.field('message'), '<p>Hello</p><br/><p>Please pick a slot.</p>');
      expect(sent.files, ['file:agenda.pdf', 'file:agenda.pdf']);
    });

    test('without attachments no file part is sent', () async {
      await ApplicantOutreachService(rec.api).inviteToInterview(const InterviewInvite(
        jobId: '7', professionalId: '10', email: 'a@b.co', subject: 's', message: 'm', schedule: InviteSchedule.availability,
      ));
      expect(rec.last.files, isEmpty);
    });
  });

  group('invited and best fit', () {
    test('invited list, then the server search with search_req_from_required false', () async {
      final invited = InvitedApplicantsStore(ApplicantOutreachService(rec.api));
      await invited.load(jobId: '7');
      expect(rec.last.path, '/invited_applicants_view');
      expect(rec.last.json, {'job_id': 7});
      await invited.search('budget');
      expect(rec.last.path, '/invited_applicants_search');
      expect(rec.last.json, {'job_id': 7, 'search_text': 'budget', 'search_req_from': '', 'search_req_from_required': false});
    });

    test('invited search accepts the error code 200 the web uses for found', () async {
      rec.replies['/invited_applicants_search'] = RecordingApi.ok({'final_result': [{'professional_id': '2C-PR-1'}]}, code: 200);
      final invited = InvitedApplicantsStore(ApplicantOutreachService(rec.api));
      await invited.load(jobId: '7');
      await invited.search('x');
      expect(invited.error, isNull);
      expect(invited.visible, hasLength(1));
    });

    test('a 404 on the invited list is an empty list', () async {
      rec.replies['/invited_applicants_view'] = RecordingApi.failure(404, 'No invited applicants found');
      final invited = InvitedApplicantsStore(ApplicantOutreachService(rec.api));
      await invited.load(jobId: '7');
      expect(invited.error, isNull);
      expect(invited.visible, isEmpty);
    });

    test('best fit: /best_fit_applicants with job_id, search on the server with best_fit_applicants_details', () async {
      final bestFit = BestFitStore(ApplicantOutreachService(rec.api));
      await bestFit.load(jobId: '7');
      expect(rec.last.path, '/best_fit_applicants');
      expect(rec.last.json, {'job_id': 7});
      await bestFit.search('treasury');
      expect(rec.last.path, '/invited_applicants_search');
      expect(rec.last.json, {'job_id': 7, 'search_text': 'treasury', 'search_req_from': 'best_fit_applicants_details', 'search_req_from_required': true});
    });

    test('best fit feedback body: professional_id is the text after 2C-PR-', () async {
      final outreach = ApplicantOutreachService(rec.api);
      await outreach.sendBestFitFeedback(jobId: '7', professionalId: '2C-PR-900117', isStrongMatch: true, options: ['Skills closely match'], text: 'Great');
      expect(rec.last.path, '/employer_best_fit_feedback');
      expect(rec.last.json, {
        'job_id': 7,
        'professional_id': '900117',
        'thumb_type': 'strong_match',
        'selected_options': ['Skills closely match'],
        'employer_candidate_feedback_text': 'Great',
      });
      await outreach.sendBestFitFeedback(jobId: '7', professionalId: '900117', isStrongMatch: false, options: ['Other']);
      expect(rec.last.json['thumb_type'], 'not_a_match');
      expect(rec.last.json['professional_id'], '900117');
    });

    test('best fit invite to apply: string professional id, empty invite_from', () async {
      await ApplicantOutreachService(rec.api).inviteToApply(jobId: '7', professionalId: '2C-PR-900117', message: 'Please apply');
      expect(rec.last.path, '/invite_by_employer');
      expect(rec.last.json, {'professional_id': '900117', 'job_id': 7, 'employer_feedback': 'Please apply', 'invite_from': ''});
    });
  });
}
