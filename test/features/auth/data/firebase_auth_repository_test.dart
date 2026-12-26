import 'package:app_medicament/features/auth/data/firebase_auth_repository.dart';
import 'package:app_medicament/features/auth/domain/entities/auth_user.dart';
import 'package:app_medicament/features/auth/domain/value_objects/auth_result.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockUserCredential extends Mock implements UserCredential {}

class _MockUser extends Mock implements User {}

class _FakeAuthException extends FirebaseAuthException {
  _FakeAuthException(String code) : super(code: code);
}

void main() {
  setUpAll(() {
    registerFallbackValue('');
  });

  late _MockFirebaseAuth auth;
  late FirebaseAuthRepository repository;

  setUp(() {
    auth = _MockFirebaseAuth();
    repository = FirebaseAuthRepository(auth);
  });

  group('signUp', () {
    test(
      'creates the user, sets the trimmed name, and sends verification',
      () async {
        final credential = _MockUserCredential();
        final user = _MockUser();
        when(() => user.updateDisplayName(any())).thenAnswer((_) async {});
        when(() => user.sendEmailVerification()).thenAnswer((_) async {});
        when(() => credential.user).thenReturn(user);
        when(
          () => auth.createUserWithEmailAndPassword(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) async => credential);

        final result = await repository.signUp(
          name: '  Sara Bennani  ',
          email: '  sara@example.test  ',
          password: 'secret1',
        );

        expect(result, isA<AuthSuccess>());
        verify(
          () => auth.createUserWithEmailAndPassword(
            email: 'sara@example.test',
            password: 'secret1',
          ),
        ).called(1);
        verify(() => user.updateDisplayName('Sara Bennani')).called(1);
        verify(() => user.sendEmailVerification()).called(1);
      },
    );

    test('keeps the created account when verification email fails', () async {
      final credential = _MockUserCredential();
      final user = _MockUser();
      when(() => user.updateDisplayName(any())).thenAnswer((_) async {});
      when(() => user.sendEmailVerification())
          .thenThrow(_FakeAuthException('network-request-failed'));
      when(() => credential.user).thenReturn(user);
      when(
        () => auth.createUserWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => credential);

      final result = await repository.signUp(
        name: 'Sara',
        email: 'sara@example.test',
        password: 'secret1',
      );

      expect(result, isA<AuthSuccess>());
      verifyNever(() => auth.signOut());
    });

    test('maps email-already-in-use', () async {
      when(
        () => auth.createUserWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(_FakeAuthException('email-already-in-use'));

      final result = await repository.signUp(
        name: 'Sara',
        email: 'sara@example.test',
        password: 'secret1',
      );

      expect(
        result,
        isA<AuthFailure>().having(
          (failure) => failure.code,
          'code',
          AuthFailureCode.emailAlreadyInUse,
        ),
      );
    });
  });

  group('signIn', () {
    test('signs in and returns success', () async {
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => _MockUserCredential());

      final result = await repository.signIn(
        email: ' sara@example.test ',
        password: ' secret1 ',
      );

      expect(result, isA<AuthSuccess>());
      verify(
        () => auth.signInWithEmailAndPassword(
          email: 'sara@example.test',
          password: ' secret1 ',
        ),
      ).called(1);
    });

    test('maps wrong-password and unknown errors', () async {
      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(_FakeAuthException('wrong-password'));
      final failure = await repository.signIn(
        email: 'sara@example.test',
        password: 'bad',
      );
      expect(
        failure,
        isA<AuthFailure>().having(
          (value) => value.code,
          'code',
          AuthFailureCode.wrongPassword,
        ),
      );

      when(
        () => auth.signInWithEmailAndPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(StateError('unexpected'));
      final unknown = await repository.signIn(
        email: 'sara@example.test',
        password: 'bad',
      );
      expect(
        unknown,
        isA<AuthFailure>().having(
          (value) => value.code,
          'code',
          AuthFailureCode.unknown,
        ),
      );
    });
  });

  group('signOut and password reset', () {
    test('signs out', () async {
      when(() => auth.signOut()).thenAnswer((_) async {});

      expect(await repository.signOut(), isA<AuthSuccess>());
      verify(() => auth.signOut()).called(1);
    });

    test('maps sign-out failure', () async {
      when(() => auth.signOut())
          .thenThrow(_FakeAuthException('network-request-failed'));

      final result = await repository.signOut();
      expect(
        result,
        isA<AuthFailure>().having(
          (value) => value.code,
          'code',
          AuthFailureCode.networkRequestFailed,
        ),
      );
    });

    test('sends password reset and maps user-not-found', () async {
      when(() => auth.sendPasswordResetEmail(email: any(named: 'email')))
          .thenAnswer((_) async {});
      expect(
        await repository.sendPasswordReset(email: ' sara@example.test '),
        isA<AuthSuccess>(),
      );
      verify(() => auth.sendPasswordResetEmail(email: 'sara@example.test'))
          .called(1);

      when(() => auth.sendPasswordResetEmail(email: any(named: 'email')))
          .thenThrow(_FakeAuthException('user-not-found'));
      expect(
        await repository.sendPasswordReset(email: 'missing@example.test'),
        isA<AuthFailure>().having(
          (value) => value.code,
          'code',
          AuthFailureCode.userNotFound,
        ),
      );
    });
  });

  group('authStateChanges', () {
    test('maps a Firebase user to AuthUser', () async {
      final user = _MockUser();
      when(() => user.uid).thenReturn('u1');
      when(() => user.email).thenReturn('sara@example.test');
      when(() => user.displayName).thenReturn(' Sara Bennani ');
      when(() => user.emailVerified).thenReturn(false);
      when(() => user.isAnonymous).thenReturn(false);
      when(() => auth.userChanges()).thenAnswer((_) => Stream.value(user));

      await expectLater(
        repository.authStateChanges(),
        emits(
          const AuthUser(
            uid: 'u1',
            email: 'sara@example.test',
            fullName: 'Sara Bennani',
            emailVerified: false,
          ),
        ),
      );
    });

    test('emits null for signed-out and anonymous users', () async {
      when(() => auth.userChanges())
          .thenAnswer((_) => Stream<User?>.fromIterable([null]));
      await expectLater(repository.authStateChanges(), emits(null));

      final anon = _MockUser();
      when(() => anon.isAnonymous).thenReturn(true);
      when(() => auth.userChanges()).thenAnswer((_) => Stream.value(anon));
      await expectLater(repository.authStateChanges(), emits(null));
    });
  });
}
