import 'package:app_medicament/features/auth/domain/value_objects/auth_result.dart';
import 'package:app_medicament/features/auth/presentation/pages/sign_in_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fake_space_membership_repository.dart';
import '../../../helpers/test_app.dart';

void main() {
  Future<FakeAuthRepository> openForgotPassword(
    WidgetTester tester, {
    AuthResult resetResult = const AuthSuccess(),
  }) async {
    final auth = FakeAuthRepository()..passwordResetResult = resetResult;
    await pumpFamilyCareApp(
      tester,
      authRepository: auth,
      membershipRepository: FakeSpaceMembershipRepository(),
    );
    await tester.enterText(
      find.byType(TextFormField).first,
      'sara@example.test',
    );
    await tester.tap(find.byKey(SignInPage.forgotPasswordKey));
    await tester.pumpAndSettle();
    return auth;
  }

  testWidgets('prefills email, validates, and sends reset link', (
    tester,
  ) async {
    final auth = await openForgotPassword(tester);

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Reset password'), findsOneWidget);

    final dialogField = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(dialogField, 'bad-email');
    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(auth.passwordResetCalls, 0);

    await tester.enterText(dialogField, ' sara@example.test ');
    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();

    expect(auth.passwordResetCalls, 1);
    expect(auth.lastPasswordResetEmail, 'sara@example.test');
    expect(find.text('Check your email'), findsOneWidget);
    expect(
      find.text(
        'If an account exists for this email, a password reset link has been '
        'sent.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('shows friendly error for unknown email', (tester) async {
    await openForgotPassword(
      tester,
      resetResult: const AuthFailure(AuthFailureCode.userNotFound),
    );

    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();

    expect(find.text('No account found for this email.'), findsOneWidget);
    expect(find.text('Send reset link'), findsOneWidget);
  });

  testWidgets('uses the email typed on the sign-in form', (tester) async {
    final auth = FakeAuthRepository();
    await pumpFamilyCareApp(
      tester,
      authRepository: auth,
      membershipRepository: FakeSpaceMembershipRepository(),
    );

    await tester.enterText(
      find.byType(TextFormField).first,
      'typed@example.test',
    );
    await tester.tap(find.byKey(SignInPage.forgotPasswordKey));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();

    expect(auth.lastPasswordResetEmail, 'typed@example.test');
  });
}
