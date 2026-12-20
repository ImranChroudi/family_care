import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/features/auth/domain/failures/auth_failure.dart';
import 'package:app_medicament/features/auth/domain/validators/auth_validators.dart';

extension AuthValidationErrorL10n on AuthValidationError {
  String message(AppLocalizations l10n) => switch (this) {
    AuthValidationError.nameRequired => l10n.nameRequired,
    AuthValidationError.emailRequired => l10n.emailRequired,
    AuthValidationError.emailInvalid => l10n.emailInvalid,
    AuthValidationError.passwordRequired => l10n.passwordRequired,
    AuthValidationError.passwordTooShort => l10n.passwordTooShort,
  };
}

String? authValidationMessage(
  AuthValidationError? error,
  AppLocalizations l10n,
) {
  return error?.message(l10n);
}

String authFailureMessage(AuthFailure failure, AppLocalizations l10n) {
  return switch (failure) {
    AuthFailure.invalidCredentials => l10n.authErrorInvalidCredentials,
    AuthFailure.emailAlreadyInUse => l10n.authErrorEmailAlreadyInUse,
    AuthFailure.weakPassword => l10n.authErrorWeakPassword,
    AuthFailure.invalidInput => l10n.authErrorInvalidInput,
    AuthFailure.verificationRequired => l10n.authErrorVerificationRequired,
    AuthFailure.network => l10n.authErrorNetwork,
    AuthFailure.tooManyAttempts => l10n.authErrorTooManyAttempts,
    AuthFailure.unknown => l10n.authErrorUnknown,
  };
}
