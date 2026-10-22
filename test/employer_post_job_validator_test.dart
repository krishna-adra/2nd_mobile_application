import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/employer/about_company_access.dart';
import 'package:second_careers/models/employer/job_form.dart';
import 'package:second_careers/models/employer/job_modes.dart';
import 'package:second_careers/validate/employer/create_job_validator.dart';

JobForm _validBasics() => JobForm.blank()
  ..jobTitle = 'Chief Financial Officer'
  ..jobOverview = 'Lead finance, treasury and reporting for a growing analytics company.'
  ..workplaceType = 'Hybrid'
  ..timeCommitment = '10-20 hours / week'
  ..locations = ['Mumbai, India']
  ..timeZone = 'IST - Indian Standard Time (India)'
  ..jobType = 'Contract'
  ..durationValue = '6'
  ..durationUnit = 'Months'
  ..isPaid = 'Volunteer Role';

String _html(int length) => '<p>${'a' * length}</p>';

void main() {
  group('basics', () {
    test('a blank form lists every required field with the web messages', () {
      final errors = validateCreateJob(JobForm.blank(), PostStage.basics);
      expect(errors['job_title'], 'Job role is required');
      expect(errors['job_overview'], 'Job overview is required');
      expect(errors['workplace_type'], 'Workplace type is required');
      expect(errors['time_commitment'], 'Time commitment is required');
      expect(errors['location'], 'Location is required');
      expect(errors['time_zone'], 'Time zone is required');
      expect(errors['job_type'], 'Job type is required');
      expect(errors['duration_value'], 'Duration is required');
      expect(errors['duration'], 'Duration is required');
      expect(errors['is_paid'], 'Compensation is required');
    });

    test('a complete form has no errors', () {
      expect(validateCreateJob(_validBasics(), PostStage.basics), isEmpty);
    });

    test('overview needs at least 30 characters', () {
      final form = _validBasics()..jobOverview = 'Too short';
      expect(validateCreateJob(form, PostStage.basics)['job_overview'], 'Job overview must be at least 30 characters');
    });

    test('overview over 900 characters is rejected', () {
      final form = _validBasics()..jobOverview = 'a' * 901;
      expect(validateCreateJob(form, PostStage.basics)['job_overview'], 'Job overview must be less than 900 characters');
    });

    test('a remote job needs no location', () {
      final form = _validBasics()
        ..workplaceType = 'Remote'
        ..locations = [];
      expect(validateCreateJob(form, PostStage.basics).containsKey('location'), isFalse);
    });

    test('a permanent job needs no duration', () {
      final form = _validBasics()
        ..jobType = 'Permanent Full-time'
        ..durationValue = '0'
        ..durationUnit = '';
      final errors = validateCreateJob(form, PostStage.basics);
      expect(errors.containsKey('duration'), isFalse);
      expect(errors.containsKey('duration_value'), isFalse);
    });

    test('a zero duration is rejected for fixed-term jobs', () {
      final form = _validBasics()..durationValue = '0';
      expect(validateCreateJob(form, PostStage.basics)['duration_value'], 'Duration is required');
    });

    test('paid roles need a currency and a pay range', () {
      final form = _validBasics()..isPaid = kPaidLabel;
      expect(validateCreateJob(form, PostStage.basics)['annual_compensation'], 'Annual compensation is required');
      form.annualCompensation = '25 Lakh';
      expect(validateCreateJob(form, PostStage.basics)['annual_compensation'], 'Currency is required');
      form.currency = 'INR';
      expect(validateCreateJob(form, PostStage.basics), isEmpty);
    });
  });

  group('skills', () {
    JobForm valid() => JobForm()
      ..skills = ['Budgeting']
      ..specialisation = 'Finance & Accounting'
      ..jobDesc = _html(300);

    test('requires skills, specialisation and a description', () {
      final errors = validateCreateJob(JobForm(), PostStage.skills);
      expect(errors['skills'], 'Skills are required');
      expect(errors['specialisation'], 'Functional Specialization is required');
      expect(errors['job_desc'], 'Job description is required');
    });

    test('description length bounds use the visible text', () {
      expect(validateCreateJob(valid()..jobDesc = _html(249), PostStage.skills)['job_desc'], 'Job description must be at least 250 characters');
      expect(validateCreateJob(valid()..jobDesc = _html(10001), PostStage.skills)['job_desc'], 'Job description must be less than 10,000 characters');
      expect(validateCreateJob(valid(), PostStage.skills), isEmpty);
    });

    test('empty editor lines and tags do not count', () {
      expect(plainTextLength('<p><br></p><p><strong>ab</strong> c</p>'), 4);
      expect(plainTextLength('<p>a &amp; b</p>'), 5);
    });

    test('Others needs the specialisation text', () {
      final form = valid()..specialisation = kOthersLabel;
      expect(validateCreateJob(form, PostStage.skills)['specialisation'], 'Please specify the functional specialization');
      form.specialisationOthers = 'Treasury';
      expect(validateCreateJob(form, PostStage.skills), isEmpty);
    });
  });

  group('questions', () {
    test('resume, cover letter and notification are required', () {
      final errors = validateCreateJob(JobForm(), PostStage.questions);
      expect(errors['required_resume'], 'Resume is required');
      expect(errors['required_cover_letter'], 'Cover letter is required');
      expect(errors['receive_notification'], 'Receive notification is required');
    });
  });

  test('the review page checks every page and maps errors to pages', () {
    final errors = validateCreateJob(JobForm(), PostStage.review);
    expect(stageOfError('job_title'), PostStage.basics);
    expect(stageOfError('skills'), PostStage.skills);
    expect(stageOfError('required_resume'), PostStage.questions);
    expect(errors.keys.map(stageOfError).toSet(), {PostStage.basics, PostStage.skills, PostStage.questions});
  });

  test('duration halves count as one field', () {
    expect(errorFieldCount({'duration': 'x', 'duration_value': 'x', 'job_title': 'y'}), 2);
    expect(errorFieldCount({'duration_value': 'x'}), 1);
  });

  group('about-company allow-list', () {
    test('parses a JSON list of ids and ignores bad input', () {
      expect(parseAllowedUserIds('[12, "34", "x"]'), [12, 34]);
      expect(parseAllowedUserIds(''), isEmpty);
      expect(parseAllowedUserIds('{"a":1}'), isEmpty);
      expect(parseAllowedUserIds('not json'), isEmpty);
    });

    test('only listed users may write it', () {
      expect(canEditAboutCompany(12, raw: '[12]'), isTrue);
      expect(canEditAboutCompany(13, raw: '[12]'), isFalse);
      expect(canEditAboutCompany(null, raw: '[12]'), isFalse);
      expect(canEditAboutCompany(12, raw: ''), isFalse);
    });
  });
}
