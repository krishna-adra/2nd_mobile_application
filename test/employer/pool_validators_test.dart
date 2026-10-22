import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/validate/employer/pool_validators.dart';

void main() {
  group('validatePoolInvite', () {
    test('needs a job and a professional', () {
      final errors = validatePoolInvite(jobId: '', professionalId: null);
      expect(errors['job'], 'Job ID is required');
      expect(errors['professional_id'], 'Professional ID is required');
    });

    test('accepts both ids', () {
      expect(validatePoolInvite(jobId: '301', professionalId: '104518'), isEmpty);
    });
  });

  test('validatePoolCandidate needs a professional id', () {
    expect(validatePoolCandidate(professionalId: '')['professional_id'], 'Professional ID is required');
    expect(validatePoolCandidate(professionalId: '2C-PR-1'), isEmpty);
  });

  test('validatePoolFilterPage rejects page zero', () {
    expect(validatePoolFilterPage(0)['page_number'], 'Page number greater than 1');
    expect(validatePoolFilterPage(1), isEmpty);
  });

  test('empty search warning matches the web toast', () {
    expect(kPoolSearchRequired, 'Please enter a search term.');
  });
}
