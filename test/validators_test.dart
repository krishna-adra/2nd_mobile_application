import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/utils/hash.dart';
import 'package:second_careers/validate/common/validators.dart';

void main() {
  group('validateLogin', () {
    test('requires email and password', () {
      final errors = validateLogin(email: '', password: '');
      expect(errors['email_id'], 'Email id is required');
      expect(errors['password'], 'Password is required');
    });

    test('rejects a malformed email', () {
      expect(validateLogin(email: 'nope', password: 'x')['email_id'], 'Invalid email format');
    });

    test('accepts valid input', () {
      expect(validateLogin(email: 'a@b.co', password: 'x'), isEmpty);
    });
  });

  group('validateResetPassword', () {
    test('enforces the password rule and confirmation', () {
      final errors = validateResetPassword(email: 'a@b.co', password: 'weak', confirm: 'other');
      expect(errors['password'], kPasswordRuleMessage);
      expect(errors['confirm_password'], 'Password and Confirm Password do not match');
    });

    test('accepts a strong matching password', () {
      expect(validateResetPassword(email: 'a@b.co', password: 'Strong@123', confirm: 'Strong@123'), isEmpty);
    });
  });

  test('sha256Hex matches the known digest', () {
    expect(sha256Hex('abc'), 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
  });
}
