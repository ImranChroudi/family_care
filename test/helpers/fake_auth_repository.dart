import 'dart:async';

import 'package:app_medicament/features/auth/domain/auth_result.dart';
import 'package:app_medicament/features/auth/domain/entities/auth_user.dart';
import 'package:app_medicament/features/auth/domain/repositories/auth_repository.dart';

const AuthUser testAuthUser = AuthUser(
  id: 'user_test_caregiver',
  email: 'caregiver@example.test',
  displayName: 'Test Caregiver',
);

typedef FakeSignInHandler = Future<AuthResult<AuthUser>> Function(
  String email,
  String password,
);
typedef FakeSignUpHandler = Future<AuthResult<AuthUser>> Function(
  String fullName,
  String email,
  String password,
);
typedef FakeSignOutHandler = Future<AuthResult<void>> Function();

/// In-memory [AuthRepository] for tests. No Clerk or Supabase calls are made.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthUser? initialUser}) : _currentUser = initialUser;

  AuthUser? _currentUser;
  final StreamController<AuthUser?> _userChanges =
      StreamController<AuthUser?>.broadcast();

  FakeSignInHandler? onSignIn;
  FakeSignUpHandler? onSignUp;
  FakeSignOutHandler? onSignOut;

  int signInCalls = 0;
  int signUpCalls = 0;
  int signOutCalls = 0;

  String? lastSignInEmail;
  String? lastSignInPassword;
  String? lastSignUpName;
  String? lastSignUpEmail;
  String? lastSignUpPassword;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Stream<AuthUser?> get userChanges => _userChanges.stream;

  @override
  Future<AuthResult<AuthUser>> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    lastSignInEmail = email;
    lastSignInPassword = password;
    final handler = onSignIn;
    if (handler != null) {
      return handler(email, password);
    }
    final user = AuthUser(
      id: testAuthUser.id,
      email: email,
      displayName: testAuthUser.displayName,
    );
    emitUser(user);
    return AuthSuccess(user);
  }

  @override
  Future<AuthResult<AuthUser>> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    signUpCalls++;
    lastSignUpName = fullName;
    lastSignUpEmail = email;
    lastSignUpPassword = password;
    final handler = onSignUp;
    if (handler != null) {
      return handler(fullName, email, password);
    }
    final user = AuthUser(
      id: 'user_test_new',
      email: email,
      displayName: fullName,
    );
    emitUser(user);
    return AuthSuccess(user);
  }

  @override
  Future<AuthResult<void>> signOut() async {
    signOutCalls++;
    final handler = onSignOut;
    if (handler != null) {
      return handler();
    }
    emitUser(null);
    return const AuthSuccess<void>(null);
  }

  void emitUser(AuthUser? user) {
    _currentUser = user;
    if (!_userChanges.isClosed) {
      _userChanges.add(user);
    }
  }

  Future<void> close() => _userChanges.close();
}
