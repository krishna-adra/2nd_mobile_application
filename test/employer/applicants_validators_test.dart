import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/employer/applicant_filters.dart';
import 'package:second_careers/models/employer/applicant_status.dart';
import 'package:second_careers/models/employer/interview_message.dart';
import 'package:second_careers/validate/common/validators.dart';
import 'package:second_careers/validate/employer/applicants_validators.dart';

void main() {
  group('validateInterviewInvite', () {
    FormErrors check({String subject = 'Hi', String message = 'Body', InviteSchedule? schedule = InviteSchedule.availability, String url = ''}) =>
        validateInterviewInvite(
          jobId: '1',
          professionalId: '2',
          email: 'a@b.co',
          subject: subject,
          message: message,
          schedule: schedule,
          meetingUrl: url,
        );

    test('accepts a complete availability invitation', () => expect(check(), isEmpty));

    test('uses the web messages', () {
      final errors = check(subject: ' ', message: '', schedule: null);
      expect(errors['subject'], 'Subject required');
      expect(errors['message'], 'Message required');
      expect(errors['schedule_option'], 'Schedule option required');
    });

    test('the link choice needs a meeting URL', () {
      expect(check(schedule: InviteSchedule.link)['meeting_url'], 'Meeting URL required');
      expect(check(schedule: InviteSchedule.link, url: 'https://cal.example/x'), isEmpty);
    });
  });

  test('a rejection needs feedback, a shortlist does not', () {
    String? run(ApplicantStatus s, String feedback) =>
        firstError(validateApplicationStatus(jobId: '1', professionalId: '2', status: s.requestValue, feedback: feedback));
    expect(run(ApplicantStatus.rejected, ' '), 'Feedback required');
    expect(run(ApplicantStatus.rejected, 'Not a fit'), isNull);
    expect(run(ApplicantStatus.shortlisted, ''), isNull);
  });

  test('notes and best-fit feedback messages', () {
    expect(firstError(validateApplicantNotes(jobId: '1', professionalId: '2', notes: ' ')), 'Notes are required');
    expect(firstError(validateBestFitFeedback(const [])), kSelectOptionMessage);
    expect(validateBestFitFeedback(const ['x']), isEmpty);
  });

  test('filters need a job and at least one option', () {
    const some = ApplicantFilters(skills: ['IFRS']);
    expect(applicantFilterError(jobId: '', filters: some), kFilterNeedsJob);
    expect(applicantFilterError(jobId: '1', filters: const ApplicantFilters()), kFilterNeedsOption);
    expect(applicantFilterError(jobId: '1', filters: some), isNull);
  });

  test('city filters are sent as city&&&&&country', () {
    const filters = ApplicantFilters(skills: ['IFRS'], cities: ['Pune, India']);
    expect(filters.toPayload('7')['location'], ['Pune&&&&&India']);
  });
}
