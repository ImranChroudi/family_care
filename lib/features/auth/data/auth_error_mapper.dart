import 'package:app_medicament/features/auth/domain/value_objects/auth_result.dart';

/// Maps raw Firebase Auth error codes to friendly domain failure codes.
AuthFailureCode mapAuthErrorCode(String code) => switch (code) {
  'invalid-email' => AuthFailureCode.invalidEmail,
  'weak-password' => AuthFailureCode.weakPassword,
  'email-already-in-use' => AuthFailureCode.emailAlreadyInUse,
  'wrong-password' => AuthFailureCode.wrongPassword,
  'user-not-found' => AuthFailureCode.userNotFound,
  'invalid-credential' ||
  'invalid-login-credentials' => AuthFailureCode.invalidCredentials,
  'user-disabled' => AuthFailureCode.userDisabled,
  'too-many-requests' => AuthFailureCode.tooManyRequests,
  'network-request-failed' => AuthFailureCode.networkRequestFailed,
  _ => AuthFailureCode.unknown,
};
