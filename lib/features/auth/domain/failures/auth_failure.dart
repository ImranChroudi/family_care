/// User-safe authentication failure categories.
/// Presentation maps each value to a localized, friendly message.
enum AuthFailure {
  invalidCredentials,
  emailAlreadyInUse,
  weakPassword,
  invalidInput,
  verificationRequired,
  network,
  tooManyAttempts,
  unknown,
}
