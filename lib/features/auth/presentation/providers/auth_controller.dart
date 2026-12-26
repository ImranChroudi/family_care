import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/features/auth/domain/value_objects/auth_result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthActionState {
  const AuthActionState({this.isLoading = false, this.failureCode});

  final bool isLoading;
  final AuthFailureCode? failureCode;
}

class PasswordResetState {
  const PasswordResetState({
    this.isLoading = false,
    this.failureCode,
    this.emailSent = false,
  });

  final bool isLoading;
  final AuthFailureCode? failureCode;
  final bool emailSent;
}

final signInControllerProvider =
    NotifierProvider.autoDispose<SignInController, AuthActionState>(
      SignInController.new,
    );

class SignInController extends Notifier<AuthActionState> {
  @override
  AuthActionState build() => const AuthActionState();

  Future<void> submit({required String email, required String password}) async {
    if (state.isLoading) {
      return;
    }
    state = const AuthActionState(isLoading: true);
    final result = await ref
        .read(authRepositoryProvider)
        .signIn(email: email.trim(), password: password);
    if (!ref.mounted) {
      return;
    }
    state = switch (result) {
      AuthSuccess() => const AuthActionState(),
      AuthFailure(:final code) => AuthActionState(failureCode: code),
    };
  }
}

final signUpControllerProvider =
    NotifierProvider.autoDispose<SignUpController, AuthActionState>(
      SignUpController.new,
    );

class SignUpController extends Notifier<AuthActionState> {
  @override
  AuthActionState build() => const AuthActionState();

  Future<void> submit({
    required String name,
    required String email,
    required String password,
  }) async {
    if (state.isLoading) {
      return;
    }
    state = const AuthActionState(isLoading: true);
    final result = await ref
        .read(authRepositoryProvider)
        .signUp(name: name.trim(), email: email.trim(), password: password);
    if (!ref.mounted) {
      return;
    }
    state = switch (result) {
      AuthSuccess() => const AuthActionState(),
      AuthFailure(:final code) => AuthActionState(failureCode: code),
    };
  }
}

final passwordResetControllerProvider =
    NotifierProvider.autoDispose<PasswordResetController, PasswordResetState>(
      PasswordResetController.new,
    );

class PasswordResetController extends Notifier<PasswordResetState> {
  @override
  PasswordResetState build() => const PasswordResetState();

  Future<void> send({required String email}) async {
    if (state.isLoading) {
      return;
    }
    state = const PasswordResetState(isLoading: true);
    final result = await ref
        .read(authRepositoryProvider)
        .sendPasswordReset(email: email.trim());
    if (!ref.mounted) {
      return;
    }
    state = switch (result) {
      AuthSuccess() => const PasswordResetState(emailSent: true),
      AuthFailure(:final code) => PasswordResetState(failureCode: code),
    };
  }
}

enum AuthFieldError {
  nameRequired,
  nameTooLong,
  emailRequired,
  emailInvalid,
  passwordRequired,
  passwordTooShort,
}

abstract final class AuthInputValidator {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static AuthFieldError? validateName(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return AuthFieldError.nameRequired;
    }
    if (trimmed.length > 100) {
      return AuthFieldError.nameTooLong;
    }
    return null;
  }

  static AuthFieldError? validateEmail(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return AuthFieldError.emailRequired;
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return AuthFieldError.emailInvalid;
    }
    return null;
  }

  static AuthFieldError? validateSignUpPassword(String? value) {
    if (value == null || value.isEmpty) {
      return AuthFieldError.passwordRequired;
    }
    if (value.length < 6) {
      return AuthFieldError.passwordTooShort;
    }
    return null;
  }

  static AuthFieldError? validateSignInPassword(String? value) {
    if (value == null || value.isEmpty) {
      return AuthFieldError.passwordRequired;
    }
    return null;
  }
}

String authFieldErrorMessage(AppLocalizations l10n, AuthFieldError error) {
  return switch (error) {
    AuthFieldError.nameRequired => l10n.nameRequired,
    AuthFieldError.nameTooLong => l10n.nameTooLong,
    AuthFieldError.emailRequired => l10n.emailRequired,
    AuthFieldError.emailInvalid => l10n.emailInvalid,
    AuthFieldError.passwordRequired => l10n.passwordRequired,
    AuthFieldError.passwordTooShort => l10n.passwordTooShort,
  };
}

String authFailureMessage(AppLocalizations l10n, AuthFailureCode code) {
  return switch (code) {
    AuthFailureCode.invalidEmail => l10n.authErrorInvalidEmail,
    AuthFailureCode.weakPassword => l10n.authErrorWeakPassword,
    AuthFailureCode.emailAlreadyInUse => l10n.authErrorEmailInUse,
    AuthFailureCode.wrongPassword => l10n.authErrorWrongPassword,
    AuthFailureCode.userNotFound => l10n.authErrorUserNotFound,
    AuthFailureCode.invalidCredentials => l10n.authErrorInvalidCredentials,
    AuthFailureCode.userDisabled => l10n.authErrorUserDisabled,
    AuthFailureCode.tooManyRequests => l10n.authErrorTooManyRequests,
    AuthFailureCode.networkRequestFailed => l10n.authErrorNetwork,
    AuthFailureCode.unknown => l10n.authErrorUnknown,
  };
}
