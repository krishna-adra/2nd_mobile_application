import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/validate/employer/home_validators.dart';

void main() {
  group('validateHomeData', () {
    test('needs a status', () {
      expect(validateHomeData(jobStatus: ''), {'job_status': 'Job status is required'});
      expect(validateHomeData(jobStatus: 'opened'), isEmpty);
    });
  });

  group('validateJobStatusChange', () {
    test('lists both missing fields with the web messages', () {
      expect(validateJobStatusChange(jobId: ' ', jobStatus: ''), {'job_id': 'Job ID is required', 'job_status': 'Job status is required'});
    });

    test('accepts an id and a status', () {
      expect(validateJobStatusChange(jobId: '101', jobStatus: 'paused'), isEmpty);
    });
  });

  group('validateJobId', () {
    test('rejects a blank id', () {
      expect(validateJobId(''), {'job_id': 'Job ID is required'});
    });
  });

  group('validateCloseJob', () {
    Map<String, String> check({String role = 'Y', List<String> ids = const ['9001'], String feedback = 'Great pool of candidates'}) =>
        validateCloseJob(jobId: '101', isRoleFilled: role, candidateIds: ids, feedback: feedback);

    test('accepts a filled role with a hire and feedback', () {
      expect(check(), isEmpty);
    });

    test('a filled role needs at least one hired candidate', () {
      expect(check(ids: const []), {'candidates': 'At least one candidate is required when role is filled'});
    });

    test('an unfilled role needs no candidate', () {
      expect(check(role: 'N', ids: const []), isEmpty);
    });

    test('needs an answer to the role question', () {
      expect(check(role: ''), {'role': 'Role is required'});
    });

    test('needs feedback', () {
      expect(check(feedback: '  '), {'feedback': 'Feedback is required'});
    });
  });

  group('validateAssignJob', () {
    Map<String, String> check({String user = 'u-arjun', bool confirmed = true, String employerId = 'u-priya'}) =>
        validateAssignJob(jobId: '101', employerId: employerId, jobStatus: 'opened', userId: user, isConfirmed: confirmed);

    test('accepts a chosen assignee and the confirmation', () {
      expect(check(), isEmpty);
    });

    test('needs an assignee', () {
      expect(check(user: ''), {'assign_to': 'Assignee is required'});
    });

    test('needs the confirmation ticked', () {
      expect(check(confirmed: false), {'assigning_confirmation': 'Assigning confirmation is required'});
    });

    test('needs the current manager id', () {
      expect(check(employerId: ''), {'employer_id': 'Employer ID is required'});
    });
  });
}
