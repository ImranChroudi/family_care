import 'dart:async';

import 'package:app_medicament/features/auth/domain/value_objects/auth_result.dart';
import 'package:app_medicament/features/auth/presentation/pages/sign_in_page.dart';
import 'package:app_medicament/features/care_space/presentation/pages/recipient_setup_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fake_space_membership_repository.dart';
import '../../../helpers/test_app.dart';

void main() {
  Future<void> pumpSignIn(
    WidgetTester tester,
    FakeAuthRepository auth, {
    Locale? locale,
  }) async {
    await pumpFamilyCareApp(
      tester,
      locale: locale,
      authRepository: auth,
      membershipRepository: FakeSpaceMembershipRepository(),
    );
  }

  Future<void> fillFields(
    WidgetTester tester, {
    required String email,
    required String password,
  }) async {
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), email);
    await tester.enterText(fields.at(1), password);
  }

  testWidgets('shows sign in form and validates empty fields', (tester) async {
    final auth = FakeAuthRepository();
    await pumpSignIn(tester, auth);

    expect(find.byKey(SignInPage.pageKey), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);

    await tester.tap(find.byKey(SignInPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(find.text('Enter your email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(auth.signInCalls, 0);
  });

  testWidgets('validates email format', (tester) async {
    final auth = FakeAuthRepository();
    await pumpSignIn(tester, auth);

    await fillFields(tester, email: 'not-an-email', password: 'secret1');
    await tester.tap(find.byKey(SignInPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(auth.signInCalls, 0);
  });

  testWidgets('shows/hide password toggle changes field visibility', (
    tester,
  ) async {
    await pumpSignIn(tester, FakeAuthRepository());

    final editable = tester.widget<EditableText>(
      find.byType(EditableText).at(1),
    );
    expect(editable.obscureText, isTrue);
    expect(find.byTooltip('Show password'), findsOneWidget);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();

    final revealed = tester.widget<EditableText>(
      find.byType(EditableText).at(1),
    );
    expect(revealed.obscureText, isFalse);
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  testWidgets('signs in, guards double submit, and redirects with no space', (
    tester,
  ) async {
    final pending = Completer<void>();
    final auth = FakeAuthRepository()..signInPending = pending;
    await pumpSignIn(tester, auth);

    await fillFields(
      tester,
      email: '  sara@example.test  ',
      password: ' secret1 ',
    );
    await tester.tap(find.byKey(SignInPage.submitButtonKey));
    await tester.pump();

    expect(auth.signInCalls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.byKey(SignInPage.submitButtonKey),
    );
    expect(button.onPressed, isNull);

    pending.complete();
    await tester.pumpAndSettle();

    expect(auth.signInCalls, 1);
    expect(auth.lastSignInEmail, 'sara@example.test');
    expect(auth.lastSignInPassword, ' secret1 ');
    expect(find.byKey(RecipientSetupPage.pageKey), findsOneWidget);
  });

  testWidgets('shows friendly error for wrong password', (tester) async {
    final auth = FakeAuthRepository()
      ..signInResult = const AuthFailure(AuthFailureCode.wrongPassword);
    await pumpSignIn(tester, auth);

    await fillFields(tester, email: 'sara@example.test', password: 'bad');
    await tester.tap(find.byKey(SignInPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(find.byKey(SignInPage.pageKey), findsOneWidget);
    expect(find.text('Incorrect password. Please try again.'), findsOneWidget);
  });

  testWidgets('navigates to sign up', (tester) async {
    await pumpSignIn(tester, FakeAuthRepository());

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sign_up_page')), findsOneWidget);
  });

  testWidgets('renders Arabic labels right-to-left', (tester) async {
    await pumpSignIn(tester, FakeAuthRepository(), locale: const Locale('ar'));

    expect(find.text('تسجيل الدخول'), findsWidgets);
    expect(find.text('البريد الإلكتروني'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byKey(SignInPage.pageKey))),
      TextDirection.rtl,
    );
  });
}
