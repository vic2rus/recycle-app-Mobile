import 'package:flutter_test/flutter_test.dart';
import 'package:recycler_app_mobile/core/utils/validation_utils.dart';

void main() {
  // ─── validateEmail ────────────────────────────────────────────────────────
  group('validateEmail', () {
    test('returns null for valid email', () {
      expect(ValidationUtils.validateEmail('user@example.com'), isNull);
    });

    test('returns error for empty email', () {
      expect(ValidationUtils.validateEmail(''), isNotNull);
    });

    test('returns error for email without @', () {
      expect(ValidationUtils.validateEmail('userexample.com'), isNotNull);
    });

    test('returns error for email without domain', () {
      expect(ValidationUtils.validateEmail('user@'), isNotNull);
    });

    test('returns error for email without TLD', () {
      expect(ValidationUtils.validateEmail('user@example'), isNotNull);
    });
  });

  // ─── validatePassword ─────────────────────────────────────────────────────
  group('validatePassword', () {
    test('returns null for valid password with digit', () {
      expect(ValidationUtils.validatePassword('Password1'), isNull);
    });

    test('returns error for empty password', () {
      expect(ValidationUtils.validatePassword(''), isNotNull);
    });

    test('returns error for password shorter than 8 characters', () {
      expect(ValidationUtils.validatePassword('Pass1'), isNotNull);
    });

    test('returns error for password with no digit', () {
      expect(ValidationUtils.validatePassword('PasswordNoDigit'), isNotNull);
    });

    test('accepts exactly 8 characters with a digit', () {
      expect(ValidationUtils.validatePassword('Pass1234'), isNull);
    });

    test('returns error for 7 characters even with digit', () {
      expect(ValidationUtils.validatePassword('Pass123'), isNotNull);
    });
  });

  // ─── validateOtp ──────────────────────────────────────────────────────────
  group('validateOtp', () {
    test('returns null for valid 6-digit OTP', () {
      expect(ValidationUtils.validateOtp('123456'), isNull);
    });

    test('returns error for empty OTP', () {
      expect(ValidationUtils.validateOtp(''), isNotNull);
    });

    test('returns error for OTP with fewer than 6 digits', () {
      expect(ValidationUtils.validateOtp('12345'), isNotNull);
    });

    test('returns error for OTP with more than 6 digits', () {
      expect(ValidationUtils.validateOtp('1234567'), isNotNull);
    });

    test('returns error for OTP containing non-digits', () {
      expect(ValidationUtils.validateOtp('12345a'), isNotNull);
    });

    test('returns null for custom length OTP', () {
      expect(ValidationUtils.validateOtp('1234', length: 4), isNull);
    });

    test('returns error when custom length does not match', () {
      expect(ValidationUtils.validateOtp('12345', length: 4), isNotNull);
    });

    test('strips leading/trailing whitespace before validating', () {
      expect(ValidationUtils.validateOtp('  123456  '), isNull);
    });
  });

  // ─── validatePhone ────────────────────────────────────────────────────────
  group('validatePhone', () {
    test('returns null for valid 10-digit phone', () {
      expect(ValidationUtils.validatePhone('0812345678'), isNull);
    });

    test('returns null for phone with country code and spaces', () {
      expect(ValidationUtils.validatePhone('+234 812 345 6789'), isNull);
    });

    test('returns null for phone with dashes', () {
      expect(ValidationUtils.validatePhone('081-234-5678'), isNull);
    });

    test('returns error for empty phone', () {
      expect(ValidationUtils.validatePhone(''), isNotNull);
    });

    test('returns error for phone shorter than 10 digits', () {
      expect(ValidationUtils.validatePhone('081234'), isNotNull);
    });

    test('returns error for phone longer than 15 digits', () {
      expect(ValidationUtils.validatePhone('1234567890123456'), isNotNull);
    });

    test('returns error for phone with letters', () {
      expect(ValidationUtils.validatePhone('0812abc5678'), isNotNull);
    });
  });
}
