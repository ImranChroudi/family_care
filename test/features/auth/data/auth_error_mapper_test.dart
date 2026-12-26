import 'package:app_medicament/features/auth/data/auth_error_mapper.dart';
import 'package:app_medicament/features/auth/domain/value_objects/auth_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('mapAuthErrorCode', () {
    test('maps known Firebase Auth error codes', () {
      expect(mapAuthErrorCode('invalid-email'), AuthFailureCode.invalidEmail);
      expect(mapAuthErrorCode('weak-password'), AuthFailureCode.weakPassword);
      expect(
        mapAuthErrorCode('email-already-in-use'),
        AuthFailureCode.emailAlreadyInUse,
      );
      expect(mapAuthErrorCode('wrong-password'), AuthFailureCode.wrongPassword);
      expect(mapAuthErrorCode('user-not-found'), AuthFailureCode.userNotFound);
      expect(
        mapAuthErrorCode('invalid-credential'),
        AuthFailureCode.invalidCredentials,
      );
      expect(
        mapAuthErrorCode('invalid-login-credentials'),
        AuthFailureCode.invalidCredentials,
      );
      expect(mapAuthErrorCode('user-disabled'), AuthFailureCode.userDisabled);
      expect(
        mapAuthErrorCode('too-many-requests'),
        AuthFailureCode.tooManyRequests,
      );
      expect(
        mapAuthErrorCode('network-request-failed'),
        AuthFailureCode.networkRequestFailed,
      );
    });

    test('falls back to unknown for unmapped or empty codes', () {
      expect(
        mapAuthErrorCode('operation-not-allowed'),
        AuthFailureCode.unknown,
      );
      expect(mapAuthErrorCode(''), AuthFailureCode.unknown);
      expect(mapAuthErrorCode('something-new'), AuthFailureCode.unknown);
    });
  });
}
