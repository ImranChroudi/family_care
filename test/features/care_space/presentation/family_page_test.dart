import 'dart:async';

import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/features/care_space/domain/entities/family_invitation.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/invitation_repository.dart';
import 'package:app_medicament/features/care_space/presentation/pages/family_page.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/invite_family_form.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/invite_family_sheet.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/pending_invitation_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_invitation_repository.dart';
import '../../../helpers/fake_space_membership_repository.dart';
import '../../../helpers/test_app.dart';

FamilyInvitation _invitation({
  String id = 'inv-1',
  String email = 'new.member@example.test',
}) {
  return FamilyInvitation(
    id: id,
    email: email,
    role: 'caregiver',
    status: InvitationStatus.pending,
    createdAt: DateTime.utc(2026, 1, 1),
  );
}

Future<void> _openFamily(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.people_outline));
  await tester.pumpAndSettle();
  expect(find.byKey(FamilyPage.pageKey), findsOneWidget);
}

void main() {
  testWidgets('admin sees pending invitations and can invite from the sheet', (
    tester,
  ) async {
    final invitations = FakeInvitationRepository()
      ..pendingInvitations = [_invitation()];
    await pumpFamilyCareApp(tester, invitationRepository: invitations);
    await _openFamily(tester);

    expect(find.text('Pending invitations'), findsOneWidget);
    expect(find.text('new.member@example.test'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(invitations.fetchSpaceIds, ['test-space']);

    await tester.tap(find.byKey(FamilyPage.inviteFamilyButtonKey));
    await tester.pumpAndSettle();
    expect(find.byKey(InviteFamilySheet.sheetKey), findsOneWidget);

    await tester.enterText(
      find.byKey(InviteFamilyForm.emailFieldKey),
      'second.member@example.test',
    );
    await tester.tap(find.byKey(InviteFamilyForm.addButtonKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(InviteFamilyForm.continueButtonKey));
    await tester.pumpAndSettle();

    expect(find.byKey(InviteFamilySheet.sheetKey), findsNothing);
    expect(invitations.createRequests, [
      (
        spaceId: 'test-space',
        email: 'second.member@example.test',
        role: 'caregiver',
      ),
    ]);
    expect(invitations.fetchCalls, 2);
    expect(find.text('second.member@example.test'), findsOneWidget);
  });

  testWidgets('pending list shows loading and empty states', (tester) async {
    final pending = Completer<void>();
    final invitations = FakeInvitationRepository()..fetchPending = pending;
    await pumpFamilyCareApp(tester, invitationRepository: invitations);

    await tester.tap(find.byIcon(Icons.people_outline));
    await tester.pump();
    await tester.pump();

    expect(find.byKey(FamilyPage.pageKey), findsOneWidget);
    expect(find.byType(LoadingSkeleton), findsNWidgets(2));

    pending.complete();
    await tester.pumpAndSettle();

    expect(find.text('No pending invitations.'), findsOneWidget);
    expect(find.text('new.member@example.test'), findsNothing);
  });

  testWidgets('load failure shows retry and recovers', (tester) async {
    final invitations = FakeInvitationRepository()
      ..fetchFailureCode = InvitationFailureCode.unavailable;
    await pumpFamilyCareApp(tester, invitationRepository: invitations);
    await _openFamily(tester);

    expect(
      find.text(
        "Couldn't load invitations. Check your connection and try again.",
      ),
      findsOneWidget,
    );

    invitations.fetchFailureCode = null;
    invitations.pendingInvitations = [_invitation()];
    await tester.tap(find.byKey(FamilyPage.pendingRetryButtonKey));
    await tester.pumpAndSettle();

    expect(invitations.fetchCalls, 2);
    expect(find.text('new.member@example.test'), findsOneWidget);
  });

  testWidgets('admin confirms before revoking and can cancel', (tester) async {
    final pending = Completer<void>();
    final invitations = FakeInvitationRepository()
      ..pendingInvitations = [_invitation()]
      ..revokePending = pending;
    await pumpFamilyCareApp(tester, invitationRepository: invitations);
    await _openFamily(tester);

    await tester.tap(
      find.byKey(PendingInvitationTile.revokeButtonKey('inv-1')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Revoke invitation?'), findsOneWidget);
    expect(
      find.text(
        'Revoke the invitation for new.member@example.test? '
        'They will no longer be able to join.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(FamilyPage.revokeCancelButtonKey));
    await tester.pumpAndSettle();
    expect(invitations.revokeCalls, 0);
    expect(find.text('new.member@example.test'), findsOneWidget);

    await tester.tap(
      find.byKey(PendingInvitationTile.revokeButtonKey('inv-1')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(FamilyPage.revokeConfirmButtonKey));
    await tester.pump();

    expect(invitations.revokeCalls, 1);
    expect(find.text('Revoking...'), findsOneWidget);

    pending.complete();
    await tester.pumpAndSettle();

    expect(invitations.revokeRequests, [
      (spaceId: 'test-space', invitationId: 'inv-1'),
    ]);
    expect(find.text('new.member@example.test'), findsNothing);
    expect(find.text('No pending invitations.'), findsOneWidget);
  });

  testWidgets('revoke failure is shown and the invitation stays listed', (
    tester,
  ) async {
    final invitations = FakeInvitationRepository()
      ..pendingInvitations = [_invitation()]
      ..revokeFailureCode = InvitationFailureCode.unavailable;
    await pumpFamilyCareApp(tester, invitationRepository: invitations);
    await _openFamily(tester);

    await tester.tap(
      find.byKey(PendingInvitationTile.revokeButtonKey('inv-1')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(FamilyPage.revokeConfirmButtonKey));
    await tester.pumpAndSettle();

    expect(invitations.revokeCalls, 1);
    expect(find.text('Check your connection and try again.'), findsOneWidget);
    expect(find.text('new.member@example.test'), findsOneWidget);
  });

  testWidgets('caregiver sees no admin actions and no invitation query', (
    tester,
  ) async {
    final invitations = FakeInvitationRepository()
      ..pendingInvitations = [_invitation()];
    await pumpFamilyCareApp(
      tester,
      invitationRepository: invitations,
      membershipRepository: FakeSpaceMembershipRepository(
        membership: const SpaceMembership(
          spaceId: 'test-space',
          spaceName: 'Test Family',
          role: SpaceRole.caregiver,
        ),
      ),
    );
    await _openFamily(tester);

    expect(find.byKey(FamilyPage.inviteFamilyButtonKey), findsNothing);
    expect(find.text('Pending invitations'), findsNothing);
    expect(find.text('new.member@example.test'), findsNothing);
    expect(invitations.fetchCalls, 0);
    expect(find.text('This section is coming soon.'), findsOneWidget);
  });

  testWidgets('renders Arabic labels right-to-left', (tester) async {
    final invitations = FakeInvitationRepository()
      ..pendingInvitations = [_invitation()];
    await pumpFamilyCareApp(
      tester,
      locale: const Locale('ar'),
      invitationRepository: invitations,
    );
    await tester.tap(find.byIcon(Icons.people_outline));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byKey(FamilyPage.pageKey)),
    );
    expect(find.text(l10n.familyPendingInvitationsTitle), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byKey(FamilyPage.pageKey))),
      TextDirection.rtl,
    );
  });
}
