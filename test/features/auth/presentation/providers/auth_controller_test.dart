import 'dart:async';

import 'package:app_medicament/features/auth/domain/auth_result.dart';
import 'package:app_medicament/features/auth/domain/entities/auth_user.dart';
import 'package:app_medicament/features/auth/domain/failures/auth_failure.dart';
import 'package:app_medicament/features/auth/presentation/providers/auth_controller.dart';
import 'package:app_medicament/features/auth/presentation/providers/auth_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth_repository.dart';

ProviderContainer _createContainer(FakeAuthRepository repository) {
  final container = ProviderContainer(
    overrides: [authRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('starts from the repository current user', () {
    final fake = FakeAuthRepository(initialUser: testAuthUser);
    final container = _createContainer(fake);

    final state = container.read(authControllerProvider);

    expect(state.user, testAuthUser);
    expect(state.isAuthenticated, isTrue);
    expect(state.isSubmitting, isFalse);
  });

  test('signIn reports submitting, then stores the user on success', () async {
    final fake = FakeAuthRepository();
    final completer = Completer<AuthResult<AuthUser>>();
    fake.onSignIn = (email, password) => completer.future;
    final container = _createContainer(fake);
    final notifier = container.read(authControllerProvider.notifier);

    final pending = notifier.signIn(
      email: 'caregiver@example.test',
      password: 'password123',
    );

    expect(container.read(authControllerProvider).isSubmitting, isTrue);
    expect(container.read(authControllerProvider).user, isNull);
    expect(fake.signInCalls, 1);

    completer.complete(const AuthSuccess(testAuthUser));

    expect(await pending, isNull);
    final state = container.read(authControllerProvider);
    expect(state.user, testAuthUser);
    expect(state.isSubmitting, isFalse);
  });

  test(
    'signIn returns failure and clears submitting without signing in',
    () async {
      final fake = FakeAuthRepository();
      fake.onSignIn = (email, password) async =>
          const AuthFailureResult(AuthFailure.invalidCredentials);
      final container = _createContainer(fake);
      final notifier = container.read(authControllerProvider.notifier);

      final failure = await notifier.signIn(
        email: 'caregiver@example.test',
        password: 'wrong-password',
      );

      expect(failure, AuthFailure.invalidCredentials);
      final state = container.read(authControllerProvider);
      expect(state.user, isNull);
      expect(state.isSubmitting, isFalse);
    },
  );

  test('prevents duplicate signIn submissions', () async {
    final fake = FakeAuthRepository();
    final completer = Completer<AuthResult<AuthUser>>();
    fake.onSignIn = (email, password) => completer.future;
    final container = _createContainer(fake);
    final notifier = container.read(authControllerProvider.notifier);

    final first = notifier.signIn(
      email: 'caregiver@example.test',
      password: 'password123',
    );
    final second = await notifier.signIn(
      email: 'caregiver@example.test',
      password: 'password123',
    );

    expect(second, isNull);
    expect(fake.signInCalls, 1);

    completer.complete(const AuthSuccess(testAuthUser));
    await first;
    expect(container.read(authControllerProvider).user, testAuthUser);
  });

  test('signUp stores the new user and reports failures', () async {
    final fake = FakeAuthRepository();
    final container = _createContainer(fake);
    final notifier = container.read(authControllerProvider.notifier);

    final failure = await () {
      fake.onSignUp = (name, email, password) async =>
          const AuthFailureResult(AuthFailure.emailAlreadyInUse);
      return notifier.signUp(
        fullName: 'Test Caregiver',
        email: 'caregiver@example.test',
        password: 'password123',
      );
    }();

    expect(failure, AuthFailure.emailAlreadyInUse);
    expect(container.read(authControllerProvider).user, isNull);

    fake.onSignUp = null;
    final success = await notifier.signUp(
      fullName: 'New Caregiver',
      email: 'new@example.test',
      password: 'password123',
    );

    expect(success, isNull);
    final state = container.read(authControllerProvider);
    expect(state.user?.email, 'new@example.test');
    expect(state.user?.displayName, 'New Caregiver');
    expect(fake.signUpCalls, 2);
  });

  test('prevents duplicate signUp submissions', () async {
    final fake = FakeAuthRepository();
    final completer = Completer<AuthResult<AuthUser>>();
    fake.onSignUp = (name, email, password) => completer.future;
    final container = _createContainer(fake);
    final notifier = container.read(authControllerProvider.notifier);

    final first = notifier.signUp(
      fullName: 'Test Caregiver',
      email: 'caregiver@example.test',
      password: 'password123',
    );
    final second = await notifier.signUp(
      fullName: 'Test Caregiver',
      email: 'caregiver@example.test',
      password: 'password123',
    );

    expect(second, isNull);
    expect(fake.signUpCalls, 1);

    completer.complete(const AuthSuccess(testAuthUser));
    await first;
  });

  test('signOut clears the user on success', () async {
    final fake = FakeAuthRepository(initialUser: testAuthUser);
    final container = _createContainer(fake);
    final notifier = container.read(authControllerProvider.notifier);

    final failure = await notifier.signOut();

    expect(failure, isNull);
    expect(container.read(authControllerProvider).user, isNull);
    expect(container.read(authControllerProvider).isSubmitting, isFalse);
    expect(fake.signOutCalls, 1);
  });

  test('signOut keeps the user on failure', () async {
    final fake = FakeAuthRepository(initialUser: testAuthUser);
    fake.onSignOut = () async => const AuthFailureResult(AuthFailure.network);
    final container = _createContainer(fake);
    final notifier = container.read(authControllerProvider.notifier);

    final failure = await notifier.signOut();

    expect(failure, AuthFailure.network);
    final state = container.read(authControllerProvider);
    expect(state.user, testAuthUser);
    expect(state.isSubmitting, isFalse);
  });

  test('prevents duplicate signOut submissions', () async {
    final fake = FakeAuthRepository(initialUser: testAuthUser);
    final completer = Completer<AuthResult<void>>();
    fake.onSignOut = () => completer.future;
    final container = _createContainer(fake);
    final notifier = container.read(authControllerProvider.notifier);

    final first = notifier.signOut();
    final second = await notifier.signOut();

    expect(second, isNull);
    expect(fake.signOutCalls, 1);

    completer.complete(const AuthSuccess<void>(null));
    await first;
  });

  test('follows repository user changes', () async {
    final fake = FakeAuthRepository();
    final container = _createContainer(fake);
    container.read(authControllerProvider);

    fake.emitUser(testAuthUser);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(authControllerProvider).user, testAuthUser);

    fake.emitUser(null);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(authControllerProvider).user, isNull);
  });
}
