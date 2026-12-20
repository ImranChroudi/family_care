import 'package:app_medicament/features/auth/domain/failures/auth_failure.dart';
import 'package:clerk_auth/clerk_auth.dart' as clerk;

/// Maps Clerk API/internal error codes to user-safe domain failures.
/// Never exposes or logs the raw backend message, which may contain an email.
AuthFailure mapClerkError(Object error) {
  if (error is! clerk.ClerkError) {
    return AuthFailure.unknown;
  }

  final externalErrors = error.errors?.errors;
  final codes = <String?>[
    if (externalErrors != null)
      for (final item in externalErrors) item.code
    else
      error.errors?.error.code,
  ];
  final mapped = mapClerkErrorCodes(codes);
  if (mapped != AuthFailure.unknown) {
    return mapped;
  }

  return switch (error.code) {
    clerk.ClerkErrorCode.tooManyRetries => AuthFailure.tooManyAttempts,
    clerk.ClerkErrorCode.noSessionTokenRetrieved ||
    clerk.ClerkErrorCode.noSessionFoundForUser =>
      AuthFailure.invalidCredentials,
    _ => AuthFailure.unknown,
  };
}

/// Pure code mapper, kept separate so it can be unit-tested without Clerk.
AuthFailure mapClerkErrorCodes(Iterable<String?> codes) {
  for (final code in codes) {
    switch (code) {
      case 'form_identifier_not_found':
      case 'form_password_incorrect':
      case 'form_password_validation_failed':
        return AuthFailure.invalidCredentials;
      case 'form_identifier_exists':
        return AuthFailure.emailAlreadyInUse;
      case 'form_password_length_too_short':
      case 'form_password_pwned':
      case 'form_password_not_strong_enough':
      case 'form_password_size_in_bytes_exceeded':
      case 'form_password_dictionary':
        return AuthFailure.weakPassword;
      case 'form_param_format_invalid':
      case 'form_param_missing':
      case 'form_param_nil':
      case 'form_param_value_invalid':
      case 'form_param_type_invalid':
        return AuthFailure.invalidInput;
      case 'too_many_requests':
        return AuthFailure.tooManyAttempts;
      case 'network_error':
      case 'request_failed':
        return AuthFailure.network;
    }
  }
  return AuthFailure.unknown;
}
