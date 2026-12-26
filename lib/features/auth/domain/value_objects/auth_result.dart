/// Result of an authentication action, returned by [AuthRepository].
sealed class AuthResult {
  const AuthResult();
}

final class AuthSuccess extends AuthResult {
  const AuthSuccess();
}

final class AuthFailure extends AuthResult {
  const AuthFailure(this.code);

  final AuthFailureCode code;
}

/// Friendly failure categories mapped from Firebase Auth error codes.
enum AuthFailureCode {
  invalidEmail,
  weakPassword,
  emailAlreadyInUse,
  wrongPassword,
  userNotFound,
  invalidCredentials,
  userDisabled,
  tooManyRequests,
  networkRequestFailed,
  unknown,
}
