/// Field-level validation errors, mapped to localized text in presentation.
enum AuthValidationError {
  nameRequired,
  emailRequired,
  emailInvalid,
  passwordRequired,
  passwordTooShort,
}

/// Pure input validation shared by sign-in and sign-up forms.
class AuthValidators {
  const AuthValidators._();

  static const int minPasswordLength = 8;

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static AuthValidationError? fullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AuthValidationError.nameRequired;
    }
    return null;
  }

  static AuthValidationError? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return AuthValidationError.emailRequired;
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return AuthValidationError.emailInvalid;
    }
    return null;
  }

  static AuthValidationError? password(String? value) {
    if (value == null || value.isEmpty) {
      return AuthValidationError.passwordRequired;
    }
    if (value.length < minPasswordLength) {
      return AuthValidationError.passwordTooShort;
    }
    return null;
  }

  static String normalizeName(String value) => value.trim();

  static String normalizeEmail(String value) => value.trim();
}
