import 'dart:async';

import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/features/auth/domain/entities/auth_user.dart';
import 'package:app_medicament/features/care_space/domain/repositories/invitation_repository.dart';
import 'package:app_medicament/features/care_space/presentation/pages/accept_invitation_page.dart';
import 'package:app_medicament/features/care_space/presentation/pages/recipient_setup_page.dart';
import 'package:app_medicament/features/home/presentation/pages/home_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fake_invitation_repository.dart';
import '../../../helpers/fake_space_membership_repository.dart';
import '../../../helpers/test_app.dart';

const _unverifiedUser = AuthUser(
  uid: 'test-user',
  email: 'test.user@example.test',
  fullName: 'Test User',
  emailVerified: false,
);

void main() {
  Future<
    ({
      FakeInvitationRepository invitations,
      FakeSpaceMembershipRepository membership,
    })
  >
  pumpAcceptFlow(
    WidgetTester tester, {
    FakeInvitationRepository? invitations,
    AuthUser? user,
    Locale? locale,
  }) async {
    final repository = invitations ?? FakeInvitationRepository();
    final membership = FakeSpaceMembershipRepository();
    await pumpFamilyCareApp(
      tester,
      locale: locale,
      authRepository: FakeAuthRepository(currentUser: user ?? testAuthUser),
      membershipRepository: membership,
      invitationRepository: repository,
    );
    expect(find.byKey(RecipientSetupPage.pageKey), findsOneWidget);
    await tester.tap(find.byKey(RecipientSetupPage.haveInvitationButtonKey));
    await tester.pumpAndSettle();
    expect(find.byKey(AcceptInvitationPage.pageKey), findsOneWidget);
    return (invitations: repository, membership: membership);
  }

  testWidgets('opens from recipient setup and validates the code field', (
    tester,
  ) async {
    final flow = await pumpAcceptFlow(tester);

    expect(
      find.text(
        'Paste the invitation link or code you received to join '
        "your family's care space.",
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(AcceptInvitationPage.submitButtonKey));
    await tester.pumpAndSettle();
    expect(find.text('Paste the invitation link or code.'), findsOneWidget);
    expect(flow.invitations.acceptCalls, 0);

    await tester.enterText(
      find.byKey(AcceptInvitationPage.codeFieldKey),
      'not a valid code',
    );
    await tester.tap(find.byKey(AcceptInvitationPage.submitButtonKey));
    await tester.pumpAndSettle();
    expect(
      find.text(
        "This link or code doesn't look right. Check it and try again.",
      ),
      findsOneWidget,
    );
    expect(flow.invitations.acceptCalls, 0);
  });

  testWidgets('accepts a pasted full invitation link and goes to Home', (
    tester,
  ) async {
    final flow = await pumpAcceptFlow(tester);

    await tester.enterText(
      find.byKey(AcceptInvitationPage.codeFieldKey),
      'http://127.0.0.1:7357/#/accept-invitation'
      '?invitationId=inv-1&token=tok_123',
    );
    // Simulate the server mirror becoming visible after the call.
    flow.membership.membership = testSpaceMembership;
    await tester.tap(find.byKey(AcceptInvitationPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(flow.invitations.acceptRequests, [
      (invitationId: 'inv-1', token: 'tok_123'),
    ]);
    expect(find.byKey(HomePage.pageKey), findsOneWidget);
  });

  testWidgets('a deep link prefills the code field', (tester) async {
    final flow = await pumpAcceptFlow(tester);
    final context = tester.element(find.byKey(AcceptInvitationPage.pageKey));
    GoRouter.of(context).go(
      Uri(
        path: AppRoutes.acceptInvitation,
        queryParameters: {'invitationId': 'inv-9', 'token': 'tok_9'},
      ).toString(),
    );
    await tester.pumpAndSettle();

    final field = tester.widget<TextFormField>(
      find.descendant(
        of: find.byKey(AcceptInvitationPage.codeFieldKey),
        matching: find.byType(TextFormField),
      ),
    );
    expect(field.controller?.text, 'inv-9.tok_9');

    flow.membership.membership = testSpaceMembership;
    await tester.tap(find.byKey(AcceptInvitationPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(flow.invitations.acceptRequests, [
      (invitationId: 'inv-9', token: 'tok_9'),
    ]);
    expect(find.byKey(HomePage.pageKey), findsOneWidget);
  });

  testWidgets('unverified users see the blocker and cannot submit', (
    tester,
  ) async {
    final flow = await pumpAcceptFlow(tester, user: _unverifiedUser);

    expect(
      find.text('Verify your email address before accepting this invitation.'),
      findsOneWidget,
    );
    final button = tester.widget<FilledButton>(
      find.byKey(AcceptInvitationPage.submitButtonKey),
    );
    expect(button.onPressed, isNull);

    await tester.enterText(
      find.byKey(AcceptInvitationPage.codeFieldKey),
      'inv-1.tok_123',
    );
    await tester.tap(
      find.byKey(AcceptInvitationPage.submitButtonKey),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(flow.invitations.acceptCalls, 0);
  });

  testWidgets('shows a friendly failure for the wrong account and retries', (
    tester,
  ) async {
    final invitations = FakeInvitationRepository()
      ..acceptFailureCode = InvitationFailureCode.wrongAccount;
    final flow = await pumpAcceptFlow(tester, invitations: invitations);

    await tester.enterText(
      find.byKey(AcceptInvitationPage.codeFieldKey),
      'inv-1.tok_123',
    );
    await tester.tap(find.byKey(AcceptInvitationPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(find.byKey(AcceptInvitationPage.pageKey), findsOneWidget);
    expect(
      find.text(
        'Sign in with the email address you were invited at and verify it '
        'first.',
      ),
      findsOneWidget,
    );
    expect(invitations.acceptCalls, 1);

    invitations.acceptFailureCode = null;
    flow.membership.membership = testSpaceMembership;
    await tester.tap(find.byKey(AcceptInvitationPage.submitButtonKey));
    await tester.pumpAndSettle();

    expect(invitations.acceptCalls, 2);
    expect(find.byKey(HomePage.pageKey), findsOneWidget);
  });

  testWidgets('guards against double submit while accepting', (tester) async {
    final pending = Completer<void>();
    final invitations = FakeInvitationRepository()..acceptPending = pending;
    final flow = await pumpAcceptFlow(tester, invitations: invitations);

    await tester.enterText(
      find.byKey(AcceptInvitationPage.codeFieldKey),
      'inv-1.tok_123',
    );
    await tester.tap(find.byKey(AcceptInvitationPage.submitButtonKey));
    await tester.pump();

    expect(invitations.acceptCalls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.byKey(AcceptInvitationPage.submitButtonKey),
    );
    expect(button.onPressed, isNull);

    await tester.tap(
      find.byKey(AcceptInvitationPage.submitButtonKey),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(invitations.acceptCalls, 1);

    flow.membership.membership = testSpaceMembership;
    pending.complete();
    await tester.pumpAndSettle();

    expect(invitations.acceptCalls, 1);
    expect(find.byKey(HomePage.pageKey), findsOneWidget);
  });

  testWidgets('renders Arabic labels right-to-left', (tester) async {
    await pumpAcceptFlow(tester, locale: const Locale('ar'));

    expect(find.text('انضم إلى عائلتك'), findsWidgets);
    expect(
      Directionality.of(
        tester.element(find.byKey(AcceptInvitationPage.pageKey)),
      ),
      TextDirection.rtl,
    );
  });
}
