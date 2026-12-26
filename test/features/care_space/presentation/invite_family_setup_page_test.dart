import 'dart:async';

import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/features/care_space/domain/repositories/invitation_repository.dart';
import 'package:app_medicament/features/care_space/presentation/pages/invite_family_setup_page.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/invite_family_form.dart';
import 'package:app_medicament/features/home/presentation/pages/home_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_invitation_repository.dart';
import '../../../helpers/test_app.dart';

void main() {
  Future<void> openInviteSetup(WidgetTester tester) async {
    final context = tester.element(find.byKey(HomePage.pageKey));
    GoRouter.of(context).go(AppRoutes.inviteSetup);
    await tester.pumpAndSettle();
    expect(find.byKey(InviteFamilySetupPage.pageKey), findsOneWidget);
  }

  Future<void> addEmail(WidgetTester tester, String email) async {
    await tester.enterText(find.byKey(InviteFamilyForm.emailFieldKey), email);
    await tester.tap(find.byKey(InviteFamilyForm.addButtonKey));
    await tester.pumpAndSettle();
  }

  testWidgets('renders the setup step and validates the email list', (
    tester,
  ) async {
    final invitations = FakeInvitationRepository();
    await pumpFamilyCareApp(tester, invitationRepository: invitations);
    await openInviteSetup(tester);

    expect(find.text('Step 2 of 2'), findsOneWidget);
    expect(find.text('Invite your family'), findsOneWidget);
    expect(find.text('No family members added yet.'), findsOneWidget);
    expect(find.textContaining('invitation links are printed'), findsOneWidget);

    await tester.tap(find.byKey(InviteFamilyForm.addButtonKey));
    await tester.pumpAndSettle();
    expect(find.text('Enter an email address.'), findsOneWidget);
    expect(invitations.createCalls, 0);

    await addEmail(tester, 'not-an-email');
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(invitations.createCalls, 0);

    await addEmail(tester, '  Sara@Example.TEST  ');
    expect(find.text('sara@example.test'), findsOneWidget);
    expect(
      find.byKey(InviteFamilyForm.emailRowKey('sara@example.test')),
      findsOneWidget,
    );

    await addEmail(tester, 'sara@example.test');
    expect(find.text('This email is already in the list.'), findsOneWidget);

    await addEmail(tester, 'omar@example.test');
    expect(
      find.byKey(InviteFamilyForm.emailRowKey('omar@example.test')),
      findsOneWidget,
    );
    expect(invitations.createCalls, 0);

    await tester.tap(
      find.byKey(InviteFamilyForm.removeButtonKey('sara@example.test')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(InviteFamilyForm.emailRowKey('sara@example.test')),
      findsNothing,
    );
    expect(
      find.byKey(InviteFamilyForm.emailRowKey('omar@example.test')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(InviteFamilySetupPage.skipButtonKey));
    await tester.pumpAndSettle();
    expect(find.byKey(HomePage.pageKey), findsOneWidget);
    expect(invitations.createCalls, 0);
  });

  testWidgets(
    'Continue with no emails finishes setup without calling backend',
    (tester) async {
      final invitations = FakeInvitationRepository();
      await pumpFamilyCareApp(tester, invitationRepository: invitations);
      await openInviteSetup(tester);

      await tester.tap(find.byKey(InviteFamilyForm.continueButtonKey));
      await tester.pumpAndSettle();

      expect(find.byKey(HomePage.pageKey), findsOneWidget);
      expect(invitations.createCalls, 0);
    },
  );

  testWidgets(
    'sends every added email with the admin space and guards double tap',
    (tester) async {
      final pending = Completer<void>();
      final invitations = FakeInvitationRepository()..createPending = pending;
      await pumpFamilyCareApp(tester, invitationRepository: invitations);
      await openInviteSetup(tester);

      await addEmail(tester, 'sara@example.test');
      await addEmail(tester, 'omar@example.test');

      await tester.tap(find.byKey(InviteFamilyForm.continueButtonKey));
      await tester.pump();

      expect(invitations.createCalls, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.byKey(InviteFamilyForm.continueButtonKey),
      );
      expect(button.onPressed, isNull);

      await tester.tap(
        find.byKey(InviteFamilyForm.continueButtonKey),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(invitations.createCalls, 1);

      pending.complete();
      await tester.pumpAndSettle();

      expect(invitations.createCalls, 2);
      expect(invitations.createRequests, [
        (spaceId: 'test-space', email: 'sara@example.test', role: 'caregiver'),
        (spaceId: 'test-space', email: 'omar@example.test', role: 'caregiver'),
      ]);
      expect(find.byKey(HomePage.pageKey), findsOneWidget);
    },
  );

  testWidgets('keeps failed emails for retry and explains the failure', (
    tester,
  ) async {
    final invitations = FakeInvitationRepository()
      ..createFailuresByEmail['pending@example.test'] =
          InvitationFailureCode.alreadyPending;
    await pumpFamilyCareApp(tester, invitationRepository: invitations);
    await openInviteSetup(tester);

    await addEmail(tester, 'ok@example.test');
    await addEmail(tester, 'pending@example.test');

    await tester.tap(find.byKey(InviteFamilyForm.continueButtonKey));
    await tester.pumpAndSettle();

    expect(find.byKey(InviteFamilySetupPage.pageKey), findsOneWidget);
    expect(
      find.text('An invitation is already pending for this email.'),
      findsOneWidget,
    );
    expect(
      find.byKey(InviteFamilyForm.emailRowKey('ok@example.test')),
      findsNothing,
    );
    expect(
      find.byKey(InviteFamilyForm.emailRowKey('pending@example.test')),
      findsOneWidget,
    );
    expect(invitations.createCalls, 2);

    invitations.createFailuresByEmail.clear();
    await tester.tap(find.byKey(InviteFamilyForm.continueButtonKey));
    await tester.pumpAndSettle();

    expect(invitations.createCalls, 3);
    expect(invitations.createRequests.last, (
      spaceId: 'test-space',
      email: 'pending@example.test',
      role: 'caregiver',
    ));
    expect(find.byKey(HomePage.pageKey), findsOneWidget);
  });
}
