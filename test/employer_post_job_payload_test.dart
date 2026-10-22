import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/json/employer/post_job_json.dart';
import 'package:second_careers/models/employer/job_form.dart';
import 'package:second_careers/models/employer/job_form_reader.dart';
import 'package:second_careers/models/employer/job_modes.dart';
import 'package:second_careers/models/employer/job_payload.dart';
import 'package:second_careers/models/employer/post_job_listing.dart';

PostJobJson _options() => PostJobJson.fromMap({
      'steps': [],
      'post_options': [],
      'workplace_type': ['On-site', 'Hybrid', 'Remote'],
      'time_commitment': ['10-20 hours / week'],
      'time_zone': ['IST - Indian Standard Time (India)'],
      'job_type': ['Contract', 'Permanent Full-time'],
      'duration': ['Weeks', 'Months'],
      'schedule': ['Flexible'],
      'compensation': ['Paid', 'Volunteer Role'],
      'candidate_experience': ['25 Yrs +'],
      'specialisation': ['Finance & Accounting', 'Others'],
      'currencies': ['INR', 'USD'],
      'yes_no': ['Yes', 'No'],
      'skills': ['Budgeting', 'Strategic Planning'],
    });

JobForm _form() => JobForm.blank()
  ..jobTitle = 'Chief Financial Officer'
  ..jobOverview = 'Lead finance.'
  ..workplaceType = 'Hybrid'
  ..timeCommitment = '10-20 hours / week'
  ..locations = ['Bengaluru, India', 'Mumbai']
  ..timeZone = 'IST - Indian Standard Time (India)'
  ..jobType = 'Contract'
  ..durationValue = '6'
  ..durationUnit = 'Months'
  ..isPaid = 'Paid'
  ..currency = 'INR'
  ..annualCompensation = '25 Lakh'
  ..skills = ['Budgeting', 'Strategic Planning']
  ..specialisation = 'Others'
  ..specialisationOthers = 'Treasury'
  ..jobDesc = '<p>Hello</p>'
  ..requiredResume = 'Yes'
  ..requiredCoverLetter = 'No'
  ..receiveNotification = 'Yes'
  ..preScreenQues = ['Can you relocate?'];

void main() {
  group('buildJobPayload', () {
    test('converts labels to the backend format', () {
      final payload = buildJobPayload(_form(), mode: PostMode.newJob);
      expect(payload['is_paid'], 'Y');
      expect(payload['duration'], '6-Months');
      expect(payload['skills'], 'Budgeting,Strategic Planning');
      expect(payload['specialisation'], 'Treasury');
      expect(payload['required_resume'], 'Y');
      expect(payload['required_cover_letter'], 'N');
      expect(payload['receive_notification'], 'Y');
      expect(payload['locations'], [
        {'city': 'Bengaluru', 'country': 'India'},
        {'city': 'Mumbai', 'country': ''},
      ]);
      expect(payload['pre_screen_ques'], [
        {'custom_pre_screen_ques': 'Can you relocate?', 'id': '0'}
      ]);
      expect(payload['is_active'], 'Y');
      expect(payload['job_status'], 'opened');
      expect(payload.containsKey('key_id'), isFalse);
    });

    test('permanent jobs send the placeholder duration', () {
      final form = _form()..jobType = 'Permanent Full-time';
      expect(buildJobPayload(form, mode: PostMode.newJob)['duration'], '0-Select');
    });

    test('volunteer roles are sent as not paid', () {
      final form = _form()..isPaid = 'Volunteer Role';
      expect(buildJobPayload(form, mode: PostMode.newJob)['is_paid'], 'N');
    });

    test('a saved draft keeps its key when posting a new job', () {
      final form = _form()..id = '201';
      final payload = buildJobPayload(form, mode: PostMode.newJob);
      expect(payload['key_id'], 201);
      expect(payload['job_status'], 'opened');
    });

    test('a template never reuses the old job id', () {
      final form = _form()..id = '101';
      final payload = buildJobPayload(form, mode: PostMode.template);
      expect(payload.containsKey('key_id'), isFalse);
      expect(payload['from_draft'], 'N');
    });

    test('a resumed draft is published from the draft', () {
      final form = _form()..id = '201';
      final payload = buildJobPayload(form, mode: PostMode.draft);
      expect(payload['key_id'], 201);
      expect(payload['from_draft'], 'Y');
      expect(payload['job_status'], 'opened');
    });

    test('drafting sends the drafted status and 0 for the first save', () {
      final payload = buildJobPayload(_form(), mode: PostMode.newJob, drafting: true);
      expect(payload['job_status'], 'drafted');
      expect(payload['key_id'], 0);
    });
  });

  group('buildDraftPayload', () {
    test('step one sends only the basics keys and step 1', () {
      final payload = buildDraftPayload(_form(), stage: PostStage.basics, mode: PostMode.newJob);
      expect(payload.keys.toSet(), {...kDraftKeys[PostStage.basics]!, 'step'});
      expect(payload['step'], 1);
      expect(payload['job_status'], 'drafted');
    });

    test('the skills step sends skills, specialisation and description', () {
      final payload = buildDraftPayload(_form(), stage: PostStage.skills, mode: PostMode.newJob);
      expect(payload.keys.toSet(), {'key_id', 'job_status', 'skills', 'specialisation', 'job_desc', 'step'});
      expect(payload['step'], 2);
    });

    test('the last step is sent as opened, like the web', () {
      final payload = buildDraftPayload(_form()..id = '201', stage: PostStage.questions, mode: PostMode.newJob);
      expect(payload['step'], 3);
      expect(payload['job_status'], 'opened');
      expect(payload['key_id'], 201);
      expect(payload['pre_screen_ques'], isNotEmpty);
    });
  });

  group('jobFormFromBackend', () {
    final record = {
      'id': 101,
      'job_title': 'VP, Operations',
      'job_overview': 'Run operations.',
      'about_company': 'About us',
      'workplace_type': 'Hybrid',
      'time_commitment': '10-20 hours / week',
      'timezone': 'IST - Indian Standard Time (India)',
      'job_type': 'Contract',
      'duration': '6-Months',
      'candidate_experience': '25 Yrs +',
      'is_paid': 'Y',
      'currency': 'INR',
      'annual_compensation': '25 Lakh',
      'work_schedule': 'Flexible',
      'skills': 'budgeting, Unknown Skill',
      'specialisation': 'Treasury',
      'job_desc': '<p>Hi</p>',
      'required_resume': 'Y',
      'required_cover_letter': 'N',
      'receive_notification': 'Y',
      'location': [
        {'city': 'Mumbai', 'country': 'India'}
      ],
      'question_list': [
        {'custom_pre_screen_ques': 'Visa?', 'id': 1}
      ],
    };

    test('maps a saved job into the form', () {
      final form = jobFormFromBackend(record, _options());
      expect(form.id, '101');
      expect(form.timeZone, 'IST - Indian Standard Time (India)');
      expect(form.locations, ['Mumbai, India']);
      expect(form.isPaid, 'Paid');
      expect(form.durationValue, '6');
      expect(form.durationUnit, 'Months');
      expect(form.skills, ['Budgeting']);
      expect(form.requiredResume, 'Yes');
      expect(form.requiredCoverLetter, 'No');
      expect(form.preScreenQues, ['Visa?']);
    });

    test('an unknown specialisation becomes Others with its text', () {
      final form = jobFormFromBackend(record, _options());
      expect(form.specialisation, kOthersLabel);
      expect(form.specialisationOthers, 'Treasury');
    });

    test('a remote job has no locations', () {
      final form = jobFormFromBackend({...record, 'workplace_type': 'Remote'}, _options());
      expect(form.locations, isEmpty);
    });

    test('round trip keeps the values the backend needs', () {
      final payload = buildJobPayload(jobFormFromBackend(record, _options()), mode: PostMode.newJob);
      expect(payload['duration'], '6-Months');
      expect(payload['key_id'], 101);
      expect(payload['specialisation'], 'Treasury');
    });
  });

  group('PostJobListing', () {
    test('a draft resumes at the step after the last saved one', () {
      PostJobListing draft(String step) => PostJobListing.fromJson({'id': 1, 'job_title': 'A'}, completedStep: step);
      expect(draft('').resumeStep, 2);
      expect(draft('1').resumeStep, 3);
      expect(draft('2').resumeStep, 4);
      expect(draft('3').resumeStep, 5);
      expect(draft('9').resumeStep, 5);
    });

    test('matches titles case-insensitively', () {
      final listing = PostJobListing.fromJson({'id': 1, 'job_title': 'Chief Financial Officer'});
      expect(listing.matches('financial'), isTrue);
      expect(listing.matches('  CHIEF '), isTrue);
      expect(listing.matches('people'), isFalse);
    });
  });
}
