import 'dart:async';

import 'package:app_medicament/features/auth/domain/entities/auth_user.dart';
import 'package:app_medicament/features/auth/domain/repositories/auth_repository.dart';
import 'package:app_medicament/features/auth/domain/value_objects/auth_result.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.currentUser});

  final StreamController<AuthUser?> _controller =
      StreamController<AuthUser?>.broadcast();
  AuthUser? currentUser;

  AuthResult signInResult = const AuthSuccess();
  AuthResult signUpResult = const AuthSuccess();
  AuthResult signOutResult = const AuthSuccess();
  AuthResult passwordResetResult = const AuthSuccess();

  AuthUser? signedInUser;
  AuthUser? signedUpUser;
  Completer<void>? signInPending;

  int signInCalls = 0;
  int signUpCalls = 0;
  int signOutCalls = 0;
  int passwordResetCalls = 0;

  String? lastSignInEmail;
  String? lastSignInPassword;
  String? lastSignUpName;
  String? lastSignUpEmail;
  String? lastSignUpPassword;
  String? lastPasswordResetEmail;

  @override
  Stream<AuthUser?> authStateChanges() async* {
    yield currentUser;
    yield* _controller.stream;
  }

  void emitUser(AuthUser? user) {
    currentUser = user;
    if (!_controller.isClosed) {
      _controller.add(user);
    }
  }

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    lastSignInEmail = email;
    lastSignInPassword = password;
    final pending = signInPending;
    if (pending != null) {
      await pending.future;
    }
    if (signInResult is! AuthFailure) {
      emitUser(
        signedInUser ??
            AuthUser(
              uid: 'test-user',
              email: email.trim(),
              fullName: 'Test User',
              emailVerified: true,
            ),
      );
    }
    return signInResult;
  }

  @override
  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    signUpCalls++;
    lastSignUpName = name;
    lastSignUpEmail = email;
    lastSignUpPassword = password;
    if (signUpResult is! AuthFailure) {
      emitUser(
        signedUpUser ??
            AuthUser(
              uid: 'test-user',
              email: email.trim(),
              fullName: name.trim(),
              emailVerified: false,
            ),
      );
    }
    return signUpResult;
  }

  @override
  Future<AuthResult> signOut() async {
    signOutCalls++;
    if (signOutResult is! AuthFailure) {
      emitUser(null);
    }
    return signOutResult;
  }

  @override
  Future<AuthResult> sendPasswordReset({required String email}) async {
    passwordResetCalls++;
    lastPasswordResetEmail = email;
    return passwordResetResult;
  }
}
