import 'package:app_medicament/features/auth/domain/auth_result.dart';
import 'package:app_medicament/features/auth/domain/entities/auth_user.dart';

/// Authentication boundary. Clerk lives behind this interface in the data
/// layer so domain and presentation never depend on Clerk directly.
abstract interface class AuthRepository {
  /// Current signed-in user, or null when signed out.
  AuthUser? get currentUser;

  /// Emits the signed-in user whenever the session changes, including null
  /// after sign out.
  Stream<AuthUser?> get userChanges;

  Future<AuthResult<AuthUser>> signIn({
    required String email,
    required String password,
  });

  Future<AuthResult<AuthUser>> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  Future<AuthResult<void>> signOut();
}
