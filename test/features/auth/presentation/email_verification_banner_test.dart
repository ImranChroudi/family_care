import 'package:app_medicament/core/widgets/email_verification_banner.dart';
import 'package:app_medicament/features/auth/domain/entities/auth_user.dart';
import 'package:app_medicament/features/care_space/presentation/pages/recipient_setup_page.dart';
import 'package:app_medicament/features/home/presentation/pages/home_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fake_space_membership_repository.dart';
import '../../../helpers/test_app.dart';

void main() {
  const unverifiedUser = AuthUser(
    uid: 'test-user',
    email: 'test.user@example.test',
    fullName: 'Test User',
    emailVerified: false,
  );

  testWidgets(
    'shows the non-blocking banner for an unverified user in the shell',
    (tester) async {
      await pumpFamilyCareApp(
        tester,
        authRepository: FakeAuthRepository(currentUser: unverifiedUser),
      );

      expect(find.byKey(HomePage.pageKey), findsOneWidget);
      expect(find.byKey(EmailVerificationBanner.bannerKey), findsOneWidget);
      expect(find.text('Verify your email'), findsOneWidget);
      expect(
        find.text(
          'We sent a verification link to your email. You can keep using the app '
          'while unverified.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('hides the banner for a verified user', (tester) async {
    await pumpFamilyCareApp(tester);

    expect(find.byKey(HomePage.pageKey), findsOneWidget);
    expect(find.byKey(EmailVerificationBanner.bannerKey), findsNothing);
    expect(find.text('Verify your email'), findsNothing);
  });

  testWidgets('shows the banner on the setup placeholder for a new account', (
    tester,
  ) async {
    await pumpFamilyCareApp(
      tester,
      authRepository: FakeAuthRepository(currentUser: unverifiedUser),
      membershipRepository: FakeSpaceMembershipRepository(),
    );

    expect(find.byKey(RecipientSetupPage.pageKey), findsOneWidget);
    expect(find.byKey(EmailVerificationBanner.bannerKey), findsOneWidget);
  });
}
