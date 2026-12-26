import 'package:app_medicament/core/router/app_destinations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/widgets/sign_out_button.dart';
import 'package:app_medicament/features/auth/domain/value_objects/auth_result.dart';
import 'package:app_medicament/features/auth/presentation/pages/sign_in_page.dart';
import 'package:app_medicament/features/auth/presentation/pages/sign_up_page.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/space_membership_repository.dart';
import 'package:app_medicament/features/care_space/presentation/pages/accept_invitation_page.dart';
import 'package:app_medicament/features/care_space/presentation/pages/invite_family_setup_page.dart';
import 'package:app_medicament/features/care_space/presentation/pages/recipient_setup_page.dart';
import 'package:app_medicament/features/dads_view/presentation/pages/dads_view_page.dart';
import 'package:app_medicament/features/home/presentation/pages/home_page.dart';
import 'package:app_medicament/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_space_membership_repository.dart';
import '../../helpers/test_app.dart';

void main() {
  testWidgets('signed out redirects to sign in', (tester) async {
    await pumpFamilyCareApp(
      tester,
      authRepository: FakeAuthRepository(),
      membershipRepository: FakeSpaceMembershipRepository(),
    );

    expect(find.byKey(SignInPage.pageKey), findsOneWidget);
  });

  testWidgets('signed in without a space redirects to recipient setup', (
    tester,
  ) async {
    await pumpFamilyCareApp(
      tester,
      authRepository: FakeAuthRepository(currentUser: testAuthUser),
      membershipRepository: FakeSpaceMembershipRepository(),
    );

    expect(find.byKey(RecipientSetupPage.pageKey), findsOneWidget);
  });

  testWidgets('signed in with a space redirects to Home', (tester) async {
    await pumpFamilyCareApp(tester);

    expect(find.byKey(HomePage.pageKey), findsOneWidget);
  });

  testWidgets('care recipient with a space redirects to Dad\'s view', (
    tester,
  ) async {
    await pumpFamilyCareApp(
      tester,
      membershipRepository: FakeSpaceMembershipRepository(
        membership: const SpaceMembership(
          spaceId: 'test-space',
          spaceName: 'Test Family',
          role: SpaceRole.careRecipient,
        ),
      ),
    );

    expect(find.byKey(DadsViewPage.pageKey), findsOneWidget);
    expect(find.byKey(HomePage.pageKey), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('care recipient cannot navigate to Home or invite setup', (
    tester,
  ) async {
    await pumpFamilyCareApp(
      tester,
      membershipRepository: FakeSpaceMembershipRepository(
        membership: const SpaceMembership(
          spaceId: 'test-space',
          spaceName: 'Test Family',
          role: SpaceRole.careRecipient,
        ),
      ),
    );

    final context = tester.element(find.byKey(DadsViewPage.pageKey));
    GoRouter.of(context).go(AppDestination.home.path);
    await tester.pumpAndSettle();
    expect(find.byKey(DadsViewPage.pageKey), findsOneWidget);

    GoRouter.of(context).go(AppRoutes.inviteSetup);
    await tester.pumpAndSettle();
    expect(find.byKey(DadsViewPage.pageKey), findsOneWidget);

    GoRouter.of(context).go(AppRoutes.acceptInvitation);
    await tester.pumpAndSettle();
    expect(find.byKey(DadsViewPage.pageKey), findsOneWidget);
  });

  testWidgets(
    'signed out deep link to accept invitation preserves from through auth',
    (tester) async {
      await pumpFamilyCareApp(
        tester,
        authRepository: FakeAuthRepository(),
        membershipRepository: FakeSpaceMembershipRepository(),
      );
      expect(find.byKey(SignInPage.pageKey), findsOneWidget);

      final deepLink = Uri(
        path: AppRoutes.acceptInvitation,
        queryParameters: {'invitationId': 'inv-1', 'token': 'tok_123'},
      ).toString();
      GoRouter.of(tester.element(find.byKey(SignInPage.pageKey))).go(deepLink);
      await tester.pumpAndSettle();

      expect(find.byKey(SignInPage.pageKey), findsOneWidget);
      var uri = GoRouterState.of(tester.element(find.byKey(SignInPage.pageKey)))
          .uri;
      expect(uri.queryParameters['from'], deepLink);

      await tester.tap(find.text('Create an account'));
      await tester.pumpAndSettle();
      expect(find.byKey(SignUpPage.pageKey), findsOneWidget);
      uri = GoRouterState.of(tester.element(find.byKey(SignUpPage.pageKey)))
          .uri;
      expect(uri.queryParameters['from'], deepLink);

      await tester.tap(find.text('Back to sign in'));
      await tester.pumpAndSettle();
      expect(find.byKey(SignInPage.pageKey), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'invited@example.test');
      await tester.enterText(fields.at(1), 'secret1');
      await tester.tap(find.byKey(SignInPage.submitButtonKey));
      await tester.pumpAndSettle();

      expect(find.byKey(AcceptInvitationPage.pageKey), findsOneWidget);
      final acceptUri = GoRouterState.of(
        tester.element(find.byKey(AcceptInvitationPage.pageKey)),
      ).uri;
      expect(acceptUri.path, AppRoutes.acceptInvitation);
      expect(acceptUri.queryParameters['invitationId'], 'inv-1');
      expect(acceptUri.queryParameters['token'], 'tok_123');
      final field = tester.widget<TextFormField>(
        find.descendant(
          of: find.byKey(AcceptInvitationPage.codeFieldKey),
          matching: find.byType(TextFormField),
        ),
      );
      expect(field.controller?.text, 'inv-1.tok_123');
    },
  );

  testWidgets('signed in users without a space can open accept invitation', (
    tester,
  ) async {
    await pumpFamilyCareApp(
      tester,
      authRepository: FakeAuthRepository(currentUser: testAuthUser),
      membershipRepository: FakeSpaceMembershipRepository(),
    );
    expect(find.byKey(RecipientSetupPage.pageKey), findsOneWidget);

    GoRouter.of(tester.element(find.byKey(RecipientSetupPage.pageKey)))
        .go(AppRoutes.acceptInvitation);
    await tester.pumpAndSettle();

    expect(find.byKey(AcceptInvitationPage.pageKey), findsOneWidget);
    expect(find.byKey(RecipientSetupPage.pageKey), findsNothing);
  });

  testWidgets('external from params are ignored', (tester) async {
    await pumpFamilyCareApp(
      tester,
      authRepository: FakeAuthRepository(currentUser: testAuthUser),
      membershipRepository: FakeSpaceMembershipRepository(),
    );
    expect(find.byKey(RecipientSetupPage.pageKey), findsOneWidget);

    GoRouter.of(tester.element(find.byKey(RecipientSetupPage.pageKey))).go(
      Uri(
        path: AppRoutes.signIn,
        queryParameters: {'from': 'https://evil.test/steal'},
      ).toString(),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(RecipientSetupPage.pageKey), findsOneWidget);
  });

  testWidgets(
    'signed in users with a space are redirected away from accept invitation',
    (tester) async {
      await pumpFamilyCareApp(tester);
      expect(find.byKey(HomePage.pageKey), findsOneWidget);

      GoRouter.of(tester.element(find.byKey(HomePage.pageKey)))
          .go(AppRoutes.acceptInvitation);
      await tester.pumpAndSettle();

      expect(find.byKey(HomePage.pageKey), findsOneWidget);
      expect(find.byKey(AcceptInvitationPage.pageKey), findsNothing);
    },
  );

  testWidgets('admin with a space can open invite setup', (tester) async {
    await pumpFamilyCareApp(tester);

    final context = tester.element(find.byKey(HomePage.pageKey));
    GoRouter.of(context).go(AppRoutes.inviteSetup);
    await tester.pumpAndSettle();

    expect(find.byKey(InviteFamilySetupPage.pageKey), findsOneWidget);
    expect(find.byKey(HomePage.pageKey), findsNothing);
  });

  testWidgets('caregiver with a space is redirected away from invite setup', (
    tester,
  ) async {
    await pumpFamilyCareApp(
      tester,
      membershipRepository: FakeSpaceMembershipRepository(
        membership: const SpaceMembership(
          spaceId: 'test-space',
          spaceName: 'Test Family',
          role: SpaceRole.caregiver,
        ),
      ),
    );

    final context = tester.element(find.byKey(HomePage.pageKey));
    GoRouter.of(context).go(AppRoutes.inviteSetup);
    await tester.pumpAndSettle();

    expect(find.byKey(HomePage.pageKey), findsOneWidget);
    expect(find.byKey(InviteFamilySetupPage.pageKey), findsNothing);
  });

  testWidgets('signed in users with a space are redirected away from recipient '
      'setup', (tester) async {
    await pumpFamilyCareApp(tester);

    final context = tester.element(find.byKey(HomePage.pageKey));
    GoRouter.of(context).go(AppRoutes.recipientSetup);
    await tester.pumpAndSettle();

    expect(find.byKey(HomePage.pageKey), findsOneWidget);
    expect(find.byKey(RecipientSetupPage.pageKey), findsNothing);
  });

  testWidgets('signed out users cannot navigate to app shell routes', (
    tester,
  ) async {
    await pumpFamilyCareApp(
      tester,
      authRepository: FakeAuthRepository(),
      membershipRepository: FakeSpaceMembershipRepository(),
    );

    final context = tester.element(find.byKey(SignInPage.pageKey));
    GoRouter.of(context).go(AppDestination.home.path);
    await tester.pumpAndSettle();

    expect(find.byKey(SignInPage.pageKey), findsOneWidget);
    expect(find.byKey(HomePage.pageKey), findsNothing);
  });

  testWidgets('signed in users without a space cannot navigate to Home', (
    tester,
  ) async {
    await pumpFamilyCareApp(
      tester,
      authRepository: FakeAuthRepository(currentUser: testAuthUser),
      membershipRepository: FakeSpaceMembershipRepository(),
    );

    final context = tester.element(find.byKey(RecipientSetupPage.pageKey));
    GoRouter.of(context).go(AppDestination.home.path);
    await tester.pumpAndSettle();

    expect(find.byKey(RecipientSetupPage.pageKey), findsOneWidget);

    GoRouter.of(context).go(AppRoutes.inviteSetup);
    await tester.pumpAndSettle();

    expect(find.byKey(RecipientSetupPage.pageKey), findsOneWidget);
    expect(find.byKey(InviteFamilySetupPage.pageKey), findsNothing);
  });

  testWidgets(
    'signed in users with a space are redirected away from auth routes',
    (tester) async {
      await pumpFamilyCareApp(tester);

      final context = tester.element(find.byKey(HomePage.pageKey));
      GoRouter.of(context).go(AppRoutes.signIn);
      await tester.pumpAndSettle();

      expect(find.byKey(HomePage.pageKey), findsOneWidget);
      expect(find.byKey(SignInPage.pageKey), findsNothing);
    },
  );

  testWidgets('profile sign out returns to sign in', (tester) async {
    final auth = FakeAuthRepository(currentUser: testAuthUser);
    await pumpFamilyCareApp(tester, authRepository: auth);

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    expect(find.byKey(ProfilePage.pageKey), findsOneWidget);

    await tester.tap(find.byKey(SignOutButton.buttonKey));
    await tester.pumpAndSettle();

    expect(auth.signOutCalls, 1);
    expect(find.byKey(SignInPage.pageKey), findsOneWidget);
  });

  testWidgets('recipient setup lets a new user sign out', (tester) async {
    final auth = FakeAuthRepository(currentUser: testAuthUser);
    await pumpFamilyCareApp(
      tester,
      authRepository: auth,
      membershipRepository: FakeSpaceMembershipRepository(),
    );

    await tester.tap(find.byKey(SignOutButton.buttonKey));
    await tester.pumpAndSettle();

    expect(auth.signOutCalls, 1);
    expect(find.byKey(SignInPage.pageKey), findsOneWidget);
  });

  testWidgets('session loading failure shows retry and recovers', (
    tester,
  ) async {
    final membership = FakeSpaceMembershipRepository(
      membership: testSpaceMembership,
    )..failureCode = SpaceMembershipFailureCode.unavailable;
    await pumpFamilyCareApp(tester, membershipRepository: membership);

    expect(find.text("Couldn't load your account"), findsOneWidget);

    membership.failureCode = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.byKey(HomePage.pageKey), findsOneWidget);
  });

  testWidgets('sign out error is shown without leaving Profile', (
    tester,
  ) async {
    final auth = FakeAuthRepository(currentUser: testAuthUser)
      ..signOutResult = const AuthFailure(AuthFailureCode.unknown);
    await pumpFamilyCareApp(tester, authRepository: auth);

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(SignOutButton.buttonKey));
    await tester.pumpAndSettle();

    expect(find.byKey(ProfilePage.pageKey), findsOneWidget);
    expect(find.text("Couldn't sign out. Please try again."), findsOneWidget);
  });
}
