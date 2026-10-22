import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/employer/job_form.dart';
import 'package:second_careers/models/employer/job_modes.dart';
import 'package:second_careers/models/employer/job_payload.dart';
import 'package:second_careers/services/employer/post_job_service.dart';
import 'package:second_careers/services/employer/employer_pool_service.dart';

import '../support/recording_api.dart';

JobForm _form() => JobForm.blank()
  ..jobTitle = 'CFO'
  ..jobOverview = 'Lead finance for a growing company.'
  ..workplaceType = 'Hybrid'
  ..timeCommitment = '10-20 hours / week'
  ..locations = ['Pune, India']
  ..timeZone = 'IST'
  ..jobType = 'Contract'
  ..durationValue = '6'
  ..durationUnit = 'Months'
  ..isPaid = 'Paid'
  ..currency = 'INR'
  ..annualCompensation = '25 Lakh'
  ..skills = ['Budgeting']
  ..specialisation = 'Finance'
  ..jobDesc = '<p>Hello</p>'
  ..requiredResume = 'Yes'
  ..requiredCoverLetter = 'No'
  ..receiveNotification = 'Yes'
  ..preScreenQues = ['Relocate?'];

/// Create, edit and draft calls against `handle_post_job`, `handle_draft_job`
/// and `convert_job_ui_data_to_request_payload` on the web.
void main() {
  late RecordingApi rec;
  late PostJobService service;

  setUp(() {
    rec = RecordingApi();
    service = PostJobService(rec.api);
  });

  test('create posts to /employer_job_post, edit to /edit_employer_job_post', () async {
    await service.publish(buildJobPayload(_form(), mode: PostMode.newJob), isEdit: false);
    expect(rec.last.path, '/employer_job_post');
    expect(rec.last.json['job_status'], 'opened');
    expect(rec.last.json.containsKey('key_id'), isFalse);

    final edited = _form()..id = '101';
    await service.publish(buildJobPayload(edited, mode: PostMode.newJob), isEdit: true);
    expect(rec.last.path, '/edit_employer_job_post');
    expect(rec.last.json['key_id'], 101);
    expect(rec.last.json['job_status'], 'opened');
  });

  test('payload carries every field in the web format', () async {
    final p = buildJobPayload(_form(), mode: PostMode.newJob);
    expect(p['locations'], [{'city': 'Pune', 'country': 'India'}]);
    expect(p['duration'], '6-Months');
    expect(p['skills'], 'Budgeting');
    expect(p['is_paid'], 'Y');
    expect(p['currency'], 'INR');
    expect(p['annual_compensation'], '25 Lakh');
    expect(p['pre_screen_ques'], [{'custom_pre_screen_ques': 'Relocate?', 'id': '0'}]);
    expect([p['required_resume'], p['required_cover_letter'], p['receive_notification']], ['Y', 'N', 'Y']);
  });

  test('template and draft modes add from_draft like the web', () {
    expect(buildJobPayload(_form(), mode: PostMode.template)['from_draft'], 'N');
    final draft = buildJobPayload(_form()..id = '9', mode: PostMode.draft);
    expect(draft['from_draft'], 'Y');
    expect(draft['key_id'], 9);
  });

  test('auto-save posts only each step keys plus step to /draft_job_post', () async {
    final basics = buildDraftPayload(_form(), stage: PostStage.basics, mode: PostMode.newJob);
    await service.saveDraft(basics);
    expect(rec.last.path, '/draft_job_post');
    expect(rec.last.json['step'], 1);
    expect(rec.last.json['job_status'], 'drafted');
    expect(rec.last.json['key_id'], 0);
    expect(rec.last.json.containsKey('skills'), isFalse);

    final skills = buildDraftPayload(_form()..id = '5', mode: PostMode.newJob, stage: PostStage.skills);
    expect(skills.keys.toSet(), {'key_id', 'job_status', 'skills', 'specialisation', 'job_desc', 'step'});
    expect(skills['step'], 2);

    final questions = buildDraftPayload(_form(), stage: PostStage.questions, mode: PostMode.newJob);
    expect(questions['step'], 3);
    expect(questions['job_status'], 'opened');
    expect(questions.containsKey('key_id'), isFalse, reason: 'web leaves key_id undefined for a job with no draft yet');
  });

  test('edit loads the job with /get_job_post {job_status "", job_id}', () async {
    rec.replies['/get_job_post'] = RecordingApi.ok([
      {'id': 101, 'job_title': 'CFO'},
    ]);
    await service.fetchJob('101');
    expect(rec.last.json, {'job_status': '', 'job_id': 101});
  });

  test('drafts list is a GET of /job_post_draft_get', () async {
    await service.fetchDrafts();
    expect(rec.last.method, 'GET');
    expect(rec.last.path, '/job_post_draft_get');
  });

  test('pool invite to apply: string professional id, numeric job id, pool_page', () async {
    await EmployerPoolService(rec.api).invite(numericId: '900117', jobId: '7', message: 'Hi', inviteFrom: 'pool_page');
    expect(rec.last.path, '/invite_by_employer');
    expect(rec.last.json, {'professional_id': '900117', 'job_id': 7, 'employer_feedback': 'Hi', 'invite_from': 'pool_page'});
  });
}
