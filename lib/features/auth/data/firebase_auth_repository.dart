import 'package:app_medicament/features/auth/data/auth_error_mapper.dart';
import 'package:app_medicament/features/auth/domain/entities/auth_user.dart';
import 'package:app_medicament/features/auth/domain/repositories/auth_repository.dart';
import 'package:app_medicament/features/auth/domain/value_objects/auth_result.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Firebase Authentication implementation. Feature code reaches
/// `firebase_auth` only through this repository; startup wiring lives under
/// `lib/core/firebase/`.
class FirebaseAuthRepository implements AuthRepository {
  const FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<AuthUser?> authStateChanges() {
    return _auth.userChanges().map(_mapUser);
  }

  @override
  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        return const AuthFailure(AuthFailureCode.unknown);
      }

      try {
        await user.updateDisplayName(name.trim());
      } on Object {
        // The account is already created; do not trap the user on an error.
        if (kDebugMode) {
          debugPrint('Could not update the display name after sign-up.');
        }
      }

      try {
        await user.sendEmailVerification();
      } on Object {
        // Verification is non-blocking in v1; the status banner remains shown.
        if (kDebugMode) {
          debugPrint('Could not send the verification email after sign-up.');
        }
      }
      return const AuthSuccess();
    } on FirebaseAuthException catch (error) {
      return AuthFailure(mapAuthErrorCode(error.code));
    } on Object {
      return const AuthFailure(AuthFailureCode.unknown);
    }
  }

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return const AuthSuccess();
    } on FirebaseAuthException catch (error) {
      return AuthFailure(mapAuthErrorCode(error.code));
    } on Object {
      return const AuthFailure(AuthFailureCode.unknown);
    }
  }

  @override
  Future<AuthResult> signOut() async {
    try {
      await _auth.signOut();
      return const AuthSuccess();
    } on FirebaseAuthException catch (error) {
      return AuthFailure(mapAuthErrorCode(error.code));
    } on Object {
      return const AuthFailure(AuthFailureCode.unknown);
    }
  }

  @override
  Future<AuthResult> sendPasswordReset({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return const AuthSuccess();
    } on FirebaseAuthException catch (error) {
      return AuthFailure(mapAuthErrorCode(error.code));
    } on Object {
      return const AuthFailure(AuthFailureCode.unknown);
    }
  }

  AuthUser? _mapUser(User? user) {
    if (user == null || user.isAnonymous) {
      return null;
    }
    return AuthUser(
      uid: user.uid,
      email: user.email ?? '',
      fullName: (user.displayName ?? '').trim(),
      emailVerified: user.emailVerified,
    );
  }
}
