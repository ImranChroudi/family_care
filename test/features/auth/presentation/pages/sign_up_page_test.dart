import 'dart:async';

import 'package:app_medicament/features/auth/domain/auth_result.dart';
import 'package:app_medicament/features/auth/domain/entities/auth_user.dart';
import 'package:app_medicament/features/auth/domain/failures/auth_failure.dart';
import 'package:app_medicament/features/auth/presentation/pages/sign_in_page.dart';
import 'package:app_medicament/features/auth/presentation/pages/sign_up_page.dart';
import 'package:app_medicament/features/home/presentation/pages/home_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/test_app.dart';

Future<void> _pumpSignUp(
  WidgetTester tester, {
  required FakeAuthRepository repository,
  Locale? locale,
}) async {
  await pumpFamilyCareApp(tester, authRepository: repository, locale: locale);
  await tester.tap(find.byKey(SignInPage.signUpLinkKey));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('validates empty fields on submit without calling the backend', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    await _pumpSignUp(tester, repository: repository);

    await tester.tap(find.byKey(SignUpPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(find.text('Enter your full name.'), findsOneWidget);
    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(repository.signUpCalls, 0);
  });

  testWidgets('validates malformed email and short password on submit', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    await _pumpSignUp(tester, repository: repository);

    await tester.enterText(
      find.byKey(SignUpPage.nameFieldKey),
      'Test Caregiver',
    );
    await tester.enterText(find.byKey(SignUpPage.emailFieldKey), 'invalid');
    await tester.enterText(find.byKey(SignUpPage.passwordFieldKey), 'short');
    await tester.tap(find.byKey(SignUpPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    expect(repository.signUpCalls, 0);
  });

  testWidgets('validates fields when focus leaves them', (tester) async {
    final repository = FakeAuthRepository();
    await _pumpSignUp(tester, repository: repository);

    await tester.enterText(find.byKey(SignUpPage.nameFieldKey), '   ');
    await tester.pump();
    expect(find.text('Enter your full name.'), findsNothing);

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();

    expect(find.text('Enter your full name.'), findsOneWidget);
    expect(repository.signUpCalls, 0);
  });

  testWidgets('creates an account, trims input, and redirects to Home', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    await _pumpSignUp(tester, repository: repository);

    await tester.enterText(
      find.byKey(SignUpPage.nameFieldKey),
      '  New Caregiver  ',
    );
    await tester.enterText(
      find.byKey(SignUpPage.emailFieldKey),
      ' new@example.test ',
    );
    await tester.enterText(
      find.byKey(SignUpPage.passwordFieldKey),
      'password123',
    );
    await tester.tap(find.byKey(SignUpPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(find.byKey(HomePage.pageKey), findsOneWidget);
    expect(find.byKey(SignUpPage.pageKey), findsNothing);
    expect(repository.signUpCalls, 1);
    expect(repository.lastSignUpName, 'New Caregiver');
    expect(repository.lastSignUpEmail, 'new@example.test');
    expect(repository.lastSignUpPassword, 'password123');
  });

  testWidgets('shows a friendly localized error when sign up fails', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    repository.onSignUp = (name, email, password) async =>
        const AuthFailureResult(AuthFailure.emailAlreadyInUse);
    await _pumpSignUp(tester, repository: repository);

    await tester.enterText(
      find.byKey(SignUpPage.nameFieldKey),
      'New Caregiver',
    );
    await tester.enterText(
      find.byKey(SignUpPage.emailFieldKey),
      'new@example.test',
    );
    await tester.enterText(
      find.byKey(SignUpPage.passwordFieldKey),
      'password123',
    );
    await tester.tap(find.byKey(SignUpPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(find.byKey(SignUpPage.pageKey), findsOneWidget);
    expect(find.byKey(SignUpPage.errorBannerKey), findsOneWidget);
    expect(
      find.text('An account with this email already exists.'),
      findsOneWidget,
    );
  });

  testWidgets('disables submit, shows progress, and blocks double submit', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    final completer = Completer<AuthResult<AuthUser>>();
    repository.onSignUp = (name, email, password) => completer.future;
    await _pumpSignUp(tester, repository: repository);

    await tester.enterText(
      find.byKey(SignUpPage.nameFieldKey),
      'New Caregiver',
    );
    await tester.enterText(
      find.byKey(SignUpPage.emailFieldKey),
      'new@example.test',
    );
    await tester.enterText(
      find.byKey(SignUpPage.passwordFieldKey),
      'password123',
    );
    await tester.tap(find.byKey(SignUpPage.submitButtonKey));
    await tester.pump();

    expect(repository.signUpCalls, 1);
    final button = tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(SignUpPage.submitButtonKey),
        matching: find.byType(FilledButton),
      ),
    );
    expect(button.onPressed, isNull);
    expect(
      find.descendant(
        of: find.byKey(SignUpPage.submitButtonKey),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(SignUpPage.submitButtonKey),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(repository.signUpCalls, 1);

    completer.complete(const AuthSuccess(testAuthUser));
    await tester.pumpAndSettle();

    expect(find.byKey(HomePage.pageKey), findsOneWidget);
  });

  testWidgets('navigates back to Sign in from the link', (tester) async {
    await _pumpSignUp(tester, repository: FakeAuthRepository());

    await tester.tap(find.byKey(SignUpPage.signInLinkKey));
    await tester.pumpAndSettle();

    expect(find.byKey(SignInPage.pageKey), findsOneWidget);
  });

  testWidgets('renders Arabic right-to-left with localized labels', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    await _pumpSignUp(
      tester,
      repository: repository,
      locale: const Locale('ar'),
    );

    expect(
      Directionality.of(tester.element(find.byKey(SignUpPage.pageKey))),
      TextDirection.rtl,
    );
    expect(find.text('إنشاء حساب'), findsOneWidget);
    expect(find.text('الاسم الكامل'), findsOneWidget);
    expect(find.text('البريد الإلكتروني'), findsOneWidget);
    expect(find.text('كلمة المرور'), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
  });
}
