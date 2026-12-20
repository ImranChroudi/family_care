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

Future<void> _pumpSignedOut(
  WidgetTester tester, {
  required FakeAuthRepository repository,
  Locale? locale,
}) {
  return pumpFamilyCareApp(tester, authRepository: repository, locale: locale);
}

TextField _passwordField(WidgetTester tester) {
  return tester.widget<TextField>(
    find.descendant(
      of: find.byKey(SignInPage.passwordFieldKey),
      matching: find.byType(TextField),
    ),
  );
}

void main() {
  testWidgets('validates empty fields on submit without calling the backend', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    await _pumpSignedOut(tester, repository: repository);

    await tester.tap(find.byKey(SignInPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(repository.signInCalls, 0);
  });

  testWidgets('validates malformed email and short password on submit', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    await _pumpSignedOut(tester, repository: repository);

    await tester.enterText(
      find.byKey(SignInPage.emailFieldKey),
      'not-an-email',
    );
    await tester.enterText(find.byKey(SignInPage.passwordFieldKey), 'short');
    await tester.tap(find.byKey(SignInPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    expect(repository.signInCalls, 0);
  });

  testWidgets('validates a field when focus leaves it', (tester) async {
    final repository = FakeAuthRepository();
    await _pumpSignedOut(tester, repository: repository);

    await tester.enterText(find.byKey(SignInPage.emailFieldKey), 'bad-email');
    await tester.pump();
    expect(find.text('Enter a valid email address.'), findsNothing);

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(repository.signInCalls, 0);
  });

  testWidgets('toggles password visibility with localized tooltips', (
    tester,
  ) async {
    await _pumpSignedOut(tester, repository: FakeAuthRepository());

    expect(_passwordField(tester).obscureText, isTrue);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();

    expect(_passwordField(tester).obscureText, isFalse);
    expect(find.byTooltip('Hide password'), findsOneWidget);

    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();

    expect(_passwordField(tester).obscureText, isTrue);
    expect(find.byTooltip('Show password'), findsOneWidget);
  });

  testWidgets('signs in, trims the email, and redirects to Home', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    await _pumpSignedOut(tester, repository: repository);

    await tester.enterText(
      find.byKey(SignInPage.emailFieldKey),
      ' caregiver@example.test ',
    );
    await tester.enterText(
      find.byKey(SignInPage.passwordFieldKey),
      'password123',
    );
    await tester.tap(find.byKey(SignInPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(find.byKey(HomePage.pageKey), findsOneWidget);
    expect(find.byKey(SignInPage.pageKey), findsNothing);
    expect(repository.signInCalls, 1);
    expect(repository.lastSignInEmail, 'caregiver@example.test');
    expect(repository.lastSignInPassword, 'password123');
  });

  testWidgets('shows a friendly localized error when sign in fails', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    repository.onSignIn = (email, password) async =>
        const AuthFailureResult(AuthFailure.invalidCredentials);
    await _pumpSignedOut(tester, repository: repository);

    await tester.enterText(
      find.byKey(SignInPage.emailFieldKey),
      'caregiver@example.test',
    );
    await tester.enterText(
      find.byKey(SignInPage.passwordFieldKey),
      'password123',
    );
    await tester.tap(find.byKey(SignInPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(find.byKey(SignInPage.pageKey), findsOneWidget);
    expect(find.byKey(SignInPage.errorBannerKey), findsOneWidget);
    expect(find.text('The email or password is incorrect.'), findsOneWidget);
    expect(repository.signInCalls, 1);
  });

  testWidgets('disables submit, shows progress, and blocks double submit', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    final completer = Completer<AuthResult<AuthUser>>();
    repository.onSignIn = (email, password) => completer.future;
    await _pumpSignedOut(tester, repository: repository);

    await tester.enterText(
      find.byKey(SignInPage.emailFieldKey),
      'caregiver@example.test',
    );
    await tester.enterText(
      find.byKey(SignInPage.passwordFieldKey),
      'password123',
    );
    await tester.tap(find.byKey(SignInPage.submitButtonKey));
    await tester.pump();

    expect(repository.signInCalls, 1);
    final button = tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(SignInPage.submitButtonKey),
        matching: find.byType(FilledButton),
      ),
    );
    expect(button.onPressed, isNull);
    expect(
      find.descendant(
        of: find.byKey(SignInPage.submitButtonKey),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    expect(find.text('Loading'), findsOneWidget);

    await tester.tap(
      find.byKey(SignInPage.submitButtonKey),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(repository.signInCalls, 1);

    completer.complete(const AuthSuccess(testAuthUser));
    await tester.pumpAndSettle();

    expect(find.byKey(HomePage.pageKey), findsOneWidget);
  });

  testWidgets('navigates to Sign up from the link', (tester) async {
    await _pumpSignedOut(tester, repository: FakeAuthRepository());

    await tester.tap(find.byKey(SignInPage.signUpLinkKey));
    await tester.pumpAndSettle();

    expect(find.byKey(SignUpPage.pageKey), findsOneWidget);
  });

  testWidgets('renders Arabic right-to-left with localized labels', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    await _pumpSignedOut(
      tester,
      repository: repository,
      locale: const Locale('ar'),
    );

    expect(
      Directionality.of(tester.element(find.byKey(SignInPage.pageKey))),
      TextDirection.rtl,
    );
    expect(find.text('تسجيل الدخول'), findsWidgets);
    expect(find.text('البريد الإلكتروني'), findsOneWidget);
    expect(find.text('كلمة المرور'), findsOneWidget);
    expect(find.byTooltip('إظهار كلمة المرور'), findsOneWidget);

    await tester.tap(find.byKey(SignInPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(find.text('أدخل بريدك الإلكتروني.'), findsOneWidget);
    expect(find.text('أدخل كلمة المرور.'), findsOneWidget);

    repository.onSignIn = (email, password) async =>
        const AuthFailureResult(AuthFailure.invalidCredentials);
    await tester.enterText(
      find.byKey(SignInPage.emailFieldKey),
      'caregiver@example.test',
    );
    await tester.enterText(
      find.byKey(SignInPage.passwordFieldKey),
      'password123',
    );
    await tester.tap(find.byKey(SignInPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(
      find.text('البريد الإلكتروني أو كلمة المرور غير صحيحة.'),
      findsOneWidget,
    );
  });
}
