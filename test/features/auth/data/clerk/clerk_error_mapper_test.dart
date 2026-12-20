import 'package:app_medicament/features/auth/data/clerk/clerk_error_mapper.dart';
import 'package:app_medicament/features/auth/domain/failures/auth_failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('mapClerkErrorCodes', () {
    test('maps bad credentials codes', () {
      for (final code in [
        'form_identifier_not_found',
        'form_password_incorrect',
        'form_password_validation_failed',
      ]) {
        expect(
          mapClerkErrorCodes([code]),
          AuthFailure.invalidCredentials,
          reason: code,
        );
      }
    });

    test('maps existing account code', () {
      expect(
        mapClerkErrorCodes(['form_identifier_exists']),
        AuthFailure.emailAlreadyInUse,
      );
    });

    test('maps weak password codes', () {
      for (final code in [
        'form_password_length_too_short',
        'form_password_pwned',
        'form_password_not_strong_enough',
        'form_password_size_in_bytes_exceeded',
        'form_password_dictionary',
      ]) {
        expect(mapClerkErrorCodes([code]), AuthFailure.weakPassword);
      }
    });

    test('maps invalid input codes', () {
      for (final code in [
        'form_param_format_invalid',
        'form_param_missing',
        'form_param_nil',
        'form_param_value_invalid',
        'form_param_type_invalid',
      ]) {
        expect(mapClerkErrorCodes([code]), AuthFailure.invalidInput);
      }
    });

    test('maps rate limiting and network codes', () {
      expect(
        mapClerkErrorCodes(['too_many_requests']),
        AuthFailure.tooManyAttempts,
      );
      expect(mapClerkErrorCodes(['network_error']), AuthFailure.network);
      expect(mapClerkErrorCodes(['request_failed']), AuthFailure.network);
    });

    test('returns unknown for missing or unrecognized codes', () {
      expect(mapClerkErrorCodes(const []), AuthFailure.unknown);
      expect(mapClerkErrorCodes([null]), AuthFailure.unknown);
      expect(mapClerkErrorCodes(['something_new']), AuthFailure.unknown);
    });
  });

  test('mapClerkError returns unknown for non-Clerk errors', () {
    expect(mapClerkError(StateError('boom')), AuthFailure.unknown);
    expect(mapClerkError('not an error object'), AuthFailure.unknown);
  });
}
