import 'package:app_medicament/core/widgets/email_verification_banner.dart';
import 'package:app_medicament/features/auth/domain/value_objects/auth_result.dart';
import 'package:app_medicament/features/auth/presentation/pages/sign_in_page.dart';
import 'package:app_medicament/features/auth/presentation/pages/sign_up_page.dart';
import 'package:app_medicament/features/care_space/presentation/pages/recipient_setup_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fake_space_membership_repository.dart';
import '../../../helpers/test_app.dart';

void main() {
  Future<void> pumpSignUp(WidgetTester tester, FakeAuthRepository auth) async {
    await pumpFamilyCareApp(
      tester,
      authRepository: auth,
      membershipRepository: FakeSpaceMembershipRepository(),
    );
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
  }

  Future<void> fillFields(
    WidgetTester tester, {
    required String name,
    required String email,
    required String password,
  }) async {
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), name);
    await tester.enterText(fields.at(1), email);
    await tester.enterText(fields.at(2), password);
  }

  testWidgets('validates empty fields and short password', (tester) async {
    final auth = FakeAuthRepository();
    await pumpSignUp(tester, auth);

    expect(find.byKey(SignUpPage.pageKey), findsOneWidget);
    await tester.tap(find.byKey(SignUpPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(find.text('Enter your full name.'), findsOneWidget);
    expect(find.text('Enter your email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(auth.signUpCalls, 0);

    await fillFields(
      tester,
      name: 'Sara',
      email: 'sara@example.test',
      password: '123',
    );
    await tester.tap(find.byKey(SignUpPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(
      find.text('Password must be at least 6 characters.'),
      findsOneWidget,
    );
    expect(auth.signUpCalls, 0);
  });

  testWidgets('creates the account and redirects to setup with banner', (
    tester,
  ) async {
    final auth = FakeAuthRepository();
    await pumpSignUp(tester, auth);

    await fillFields(
      tester,
      name: '  Sara Bennani  ',
      email: '  sara@example.test  ',
      password: 'secret1',
    );
    await tester.tap(find.byKey(SignUpPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(auth.signUpCalls, 1);
    expect(auth.lastSignUpName, 'Sara Bennani');
    expect(auth.lastSignUpEmail, 'sara@example.test');
    expect(auth.lastSignUpPassword, 'secret1');
    expect(find.byKey(RecipientSetupPage.pageKey), findsOneWidget);
    expect(find.byKey(EmailVerificationBanner.bannerKey), findsOneWidget);
    expect(find.text('Verify your email'), findsOneWidget);
  });

  testWidgets('shows friendly error when email is already in use', (
    tester,
  ) async {
    final auth = FakeAuthRepository()
      ..signUpResult = const AuthFailure(AuthFailureCode.emailAlreadyInUse);
    await pumpSignUp(tester, auth);

    await fillFields(
      tester,
      name: 'Sara',
      email: 'sara@example.test',
      password: 'secret1',
    );
    await tester.tap(find.byKey(SignUpPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(find.byKey(SignUpPage.pageKey), findsOneWidget);
    expect(
      find.text('An account already exists for this email.'),
      findsOneWidget,
    );
  });

  testWidgets('navigates back to sign in', (tester) async {
    await pumpSignUp(tester, FakeAuthRepository());

    await tester.tap(find.text('Back to sign in'));
    await tester.pumpAndSettle();

    expect(find.byKey(SignInPage.pageKey), findsOneWidget);
  });
}
