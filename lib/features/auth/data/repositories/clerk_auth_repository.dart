import 'package:app_medicament/features/auth/data/clerk/clerk_auth_runtime.dart';
import 'package:app_medicament/features/auth/data/clerk/clerk_error_mapper.dart';
import 'package:app_medicament/features/auth/domain/auth_result.dart';
import 'package:app_medicament/features/auth/domain/entities/auth_user.dart';
import 'package:app_medicament/features/auth/domain/failures/auth_failure.dart';
import 'package:app_medicament/features/auth/domain/repositories/auth_repository.dart';
import 'package:app_medicament/features/auth/domain/validators/auth_validators.dart';
import 'package:clerk_auth/clerk_auth.dart' as clerk;

/// Clerk-backed implementation of [AuthRepository].
class ClerkAuthRepository implements AuthRepository {
  ClerkAuthRepository({required this.runtime});

  final ClerkAuthRuntime runtime;

  @override
  AuthUser? get currentUser => runtime.currentUser;

  @override
  Stream<AuthUser?> get userChanges => runtime.userChanges;

  @override
  Future<AuthResult<AuthUser>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await runtime.authState.attemptSignIn(
        strategy: clerk.Strategy.password,
        identifier: AuthValidators.normalizeEmail(email),
        password: password,
      );
      final user = runtime.currentUser;
      if (user != null) {
        return AuthSuccess(user);
      }
      return const AuthFailureResult(AuthFailure.unknown);
    } on Exception catch (error) {
      return AuthFailureResult(mapClerkError(error));
    }
  }

  @override
  Future<AuthResult<AuthUser>> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      await runtime.authState.attemptSignUp(
        strategy: clerk.Strategy.password,
        firstName: AuthValidators.normalizeName(fullName),
        emailAddress: AuthValidators.normalizeEmail(email),
        password: password,
        passwordConfirmation: password,
      );
      final user = runtime.currentUser;
      if (user != null) {
        return AuthSuccess(user);
      }
      // Clerk did not create an active session (for example, the instance
      // still requires email verification).
      return const AuthFailureResult(AuthFailure.verificationRequired);
    } on Exception catch (error) {
      return AuthFailureResult(mapClerkError(error));
    }
  }

  @override
  Future<AuthResult<void>> signOut() async {
    if (runtime.currentUser == null) {
      return const AuthSuccess<void>(null);
    }
    try {
      await runtime.authState.signOut();
      return const AuthSuccess<void>(null);
    } on Exception catch (error) {
      return AuthFailureResult(mapClerkError(error));
    }
  }
}
