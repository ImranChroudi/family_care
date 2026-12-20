import 'package:app_medicament/features/auth/domain/validators/auth_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthValidators.fullName', () {
    test('requires a non-blank name', () {
      expect(AuthValidators.fullName(null), AuthValidationError.nameRequired);
      expect(AuthValidators.fullName(''), AuthValidationError.nameRequired);
      expect(AuthValidators.fullName('   '), AuthValidationError.nameRequired);
    });

    test('accepts any non-blank name', () {
      expect(AuthValidators.fullName('Amina Test'), isNull);
      expect(AuthValidators.fullName('أمينة'), isNull);
    });

    test('normalizes by trimming', () {
      expect(AuthValidators.normalizeName('  Amina Test  '), 'Amina Test');
    });
  });

  group('AuthValidators.email', () {
    test('requires a value', () {
      expect(AuthValidators.email(null), AuthValidationError.emailRequired);
      expect(AuthValidators.email(''), AuthValidationError.emailRequired);
      expect(AuthValidators.email('   '), AuthValidationError.emailRequired);
    });

    test('rejects malformed addresses', () {
      for (final value in [
        'not-an-email',
        'name@',
        'name@example',
        'name @example.test',
        'name@example .test',
        '@example.test',
      ]) {
        expect(
          AuthValidators.email(value),
          AuthValidationError.emailInvalid,
          reason: value,
        );
      }
    });

    test('accepts valid addresses and trims them', () {
      expect(AuthValidators.email('caregiver@example.test'), isNull);
      expect(AuthValidators.email(' caregiver@example.test '), isNull);
      expect(
        AuthValidators.normalizeEmail(' caregiver@example.test '),
        'caregiver@example.test',
      );
    });
  });

  group('AuthValidators.password', () {
    test('requires a value', () {
      expect(
        AuthValidators.password(null),
        AuthValidationError.passwordRequired,
      );
      expect(AuthValidators.password(''), AuthValidationError.passwordRequired);
    });

    test('requires at least eight characters', () {
      expect(
        AuthValidators.password('1234567'),
        AuthValidationError.passwordTooShort,
      );
      expect(AuthValidators.password('12345678'), isNull);
      expect(AuthValidators.password('a-longer-passphrase'), isNull);
    });
  });
}
