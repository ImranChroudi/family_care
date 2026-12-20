import 'dart:async';

import 'package:app_medicament/features/auth/domain/auth_result.dart';
import 'package:app_medicament/features/auth/domain/entities/auth_user.dart';
import 'package:app_medicament/features/auth/domain/failures/auth_failure.dart';
import 'package:app_medicament/features/auth/domain/repositories/auth_repository.dart';
import 'package:app_medicament/features/auth/presentation/providers/auth_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Auth session state used by screens and the router guard.
class AuthState {
  const AuthState({this.user, this.isSubmitting = false});

  final AuthUser? user;
  final bool isSubmitting;

  bool get isAuthenticated => user != null;
}

/// Owns auth session state and serializes auth operations so accidental
/// double taps cannot submit twice.
class AuthController extends Notifier<AuthState> {
  late AuthRepository _repository;
  StreamSubscription<AuthUser?>? _subscription;

  @override
  AuthState build() {
    _repository = ref.watch(authRepositoryProvider);
    _subscription?.cancel();
    _subscription = _repository.userChanges.listen(_onUserChanged);
    ref.onDispose(() {
      _subscription?.cancel();
    });
    return AuthState(user: _repository.currentUser);
  }

  void _onUserChanged(AuthUser? user) {
    if (state.user == user) {
      return;
    }
    state = AuthState(user: user, isSubmitting: state.isSubmitting);
  }

  Future<AuthFailure?> signIn({
    required String email,
    required String password,
  }) async {
    if (state.isSubmitting) {
      return null;
    }
    state = AuthState(user: state.user, isSubmitting: true);
    final result = await _repository.signIn(email: email, password: password);
    return _applyUserResult(result);
  }

  Future<AuthFailure?> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (state.isSubmitting) {
      return null;
    }
    state = AuthState(user: state.user, isSubmitting: true);
    final result = await _repository.signUp(
      fullName: fullName,
      email: email,
      password: password,
    );
    return _applyUserResult(result);
  }

  Future<AuthFailure?> signOut() async {
    if (state.isSubmitting) {
      return null;
    }
    state = AuthState(user: state.user, isSubmitting: true);
    final result = await _repository.signOut();
    switch (result) {
      case AuthSuccess():
        state = const AuthState();
        return null;
      case AuthFailureResult(:final failure):
        state = AuthState(user: state.user);
        return failure;
    }
  }

  AuthFailure? _applyUserResult(AuthResult<AuthUser> result) {
    switch (result) {
      case AuthSuccess(:final value):
        state = AuthState(user: value);
        return null;
      case AuthFailureResult(:final failure):
        state = AuthState(user: state.user);
        return failure;
    }
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
