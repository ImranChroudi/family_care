import 'package:app_medicament/features/auth/domain/entities/auth_user.dart';
import 'package:app_medicament/features/auth/domain/value_objects/auth_result.dart';

/// Authentication boundary for the app.
abstract interface class AuthRepository {
  Stream<AuthUser?> authStateChanges();

  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<AuthResult> signIn({required String email, required String password});

  Future<AuthResult> signOut();

  Future<AuthResult> sendPasswordReset({required String email});
}
