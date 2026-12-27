import 'dart:async';

import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/core/widgets/offline_banner.dart';
import 'package:app_medicament/features/care_space/domain/entities/family_invitation.dart';
import 'package:app_medicament/features/care_space/domain/entities/family_task.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_member.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/family_task_repository.dart';
import 'package:app_medicament/features/care_space/domain/repositories/invitation_repository.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:app_medicament/features/care_space/domain/value_objects/family_task_draft.dart';
import 'package:app_medicament/features/care_space/presentation/pages/family_page.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/add_task_sheet.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/family_member_card.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/family_members_section.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/family_task_tile.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/family_tasks_section.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/invite_family_form.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/invite_family_sheet.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/pending_invitation_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_family_task_repository.dart';
import '../../../helpers/fake_invitation_repository.dart';
import '../../../helpers/fake_member_repository.dart';
import '../../../helpers/fake_space_membership_repository.dart';
import '../../../helpers/test_app.dart';

final DateTime _now = DateTime.utc(2026, 1, 1, 10);

const _members = [
  SpaceMember(
    uid: 'test-user',
    role: SpaceRole.admin,
    status: MemberStatus.active,
    displayName: 'Sara',
  ),
  SpaceMember(
    uid: 'caregiver-1',
    role: SpaceRole.caregiver,
    status: MemberStatus.active,
    displayName: 'Omar',
  ),
  SpaceMember(
    uid: 'recipient-1',
    role: SpaceRole.careRecipient,
    status: MemberStatus.active,
    displayName: 'Youssef',
  ),
];

FakeMemberRepository _memberRepo() {
  return FakeMemberRepository()..result = const MembersLoaded(_members);
}

FamilyTask _task({
  String id = 'task-1',
  String title = 'Pick up the fictional prescription',
  FamilyTaskStatus status = FamilyTaskStatus.open,
  String? assignedToUid = 'caregiver-1',
  DateTime? dueAt,
  String? completedByUid,
  DateTime? completedAt,
}) {
  return FamilyTask(
    id: id,
    title: title,
    status: status,
    createdByUid: 'test-user',
    assignedToUid: assignedToUid,
    dueAt: dueAt,
    completedByUid: completedByUid,
    completedAt: completedAt,
    createdAt: DateTime.utc(2026, 1, 1, 9),
  );
}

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
    expect(find.byType(LoadingSkeleton), findsAtLeastNWidgets(2));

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

  testWidgets('caregiver sees members and tasks but no admin actions', (
    tester,
  ) async {
    final invitations = FakeInvitationRepository()
      ..pendingInvitations = [_invitation()];
    final tasks = FakeFamilyTaskRepository()
      ..tasksResult = TasksLoaded([_task(title: 'Call the fictional clinic')]);
    await pumpFamilyCareApp(
      tester,
      invitationRepository: invitations,
      memberRepository: _memberRepo(),
      familyTaskRepository: tasks,
      membershipRepository: FakeSpaceMembershipRepository(
        membership: const SpaceMembership(
          spaceId: 'test-space',
          spaceName: 'Test Family',
          role: SpaceRole.caregiver,
        ),
      ),
      now: () => _now,
    );
    await _openFamily(tester);

    expect(find.byKey(FamilyPage.inviteFamilyButtonKey), findsNothing);
    expect(find.text('Pending invitations'), findsNothing);
    expect(find.text('new.member@example.test'), findsNothing);
    expect(invitations.fetchCalls, 0);
    expect(find.text('This section is coming soon.'), findsNothing);

    expect(find.byKey(FamilyMemberCard.cardKey('test-user')), findsOneWidget);
    expect(find.byKey(FamilyMemberCard.cardKey('caregiver-1')), findsOneWidget);
    expect(find.byKey(FamilyMemberCard.cardKey('recipient-1')), findsOneWidget);
    expect(find.text('Administrator'), findsOneWidget);
    expect(find.text('Caregiver'), findsOneWidget);
    expect(find.text('Care recipient'), findsOneWidget);
    expect(find.text('Call the fictional clinic'), findsOneWidget);
    expect(find.byKey(FamilyTasksSection.addTaskButtonKey), findsOneWidget);
    expect(tasks.watchCalls, 1);
    expect(tasks.lastWatchSpaceId, 'test-space');
  });

  testWidgets(
    'task list renders assignee, due text, done label, and 48px target',
    (tester) async {
      final tasks = FakeFamilyTaskRepository()
        ..tasksResult = TasksLoaded([
          _task(id: 'open-task', dueAt: DateTime.utc(2026, 1, 1, 22, 59, 59)),
          _task(
            id: 'done-task',
            title: 'Done fictional task',
            status: FamilyTaskStatus.done,
            completedByUid: 'test-user',
            completedAt: DateTime.utc(2026, 1, 1, 8),
          ),
        ]);
      await pumpFamilyCareApp(
        tester,
        memberRepository: _memberRepo(),
        familyTaskRepository: tasks,
        now: () => _now,
      );
      await _openFamily(tester);

      expect(find.text('Pick up the fictional prescription'), findsOneWidget);
      expect(find.text('Done fictional task'), findsOneWidget);
      expect(find.text('Due today'), findsOneWidget);
      expect(find.text('Omar'), findsWidgets);
      expect(find.text('Done'), findsOneWidget);
      final checkboxSize = tester.getSize(
        find.byKey(FamilyTaskTile.checkboxKey('open-task')),
      );
      expect(checkboxSize.width, greaterThanOrEqualTo(48));
      expect(checkboxSize.height, greaterThanOrEqualTo(48));
      final doneTitle = tester.widget<Text>(find.text('Done fictional task'));
      expect(doneTitle.style?.decoration, TextDecoration.lineThrough);
    },
  );

  testWidgets('task list handles loading, empty, error, and retry', (
    tester,
  ) async {
    final gate = Completer<void>();
    final tasks = FakeFamilyTaskRepository()..tasksGate = gate;
    await pumpFamilyCareApp(
      tester,
      memberRepository: _memberRepo(),
      familyTaskRepository: tasks,
      now: () => _now,
    );
    await tester.tap(find.byIcon(Icons.people_outline));
    await tester.pump();
    await tester.pump();
    expect(find.byType(LoadingSkeleton), findsAtLeastNWidgets(3));

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('No tasks yet'), findsOneWidget);
    expect(
      find.text('Add a task to share responsibilities with your family.'),
      findsOneWidget,
    );

    tasks.emitTasks(const TasksFailed(FamilyTaskFailureCode.unavailable));
    await tester.pumpAndSettle();
    expect(
      find.text("Couldn't load tasks. Check your connection and try again."),
      findsOneWidget,
    );
    expect(find.byKey(OfflineBanner.bannerKey), findsOneWidget);

    tasks.tasksResult = TasksLoaded([_task(title: 'Recovered fictional task')]);
    await tester.tap(find.byKey(FamilyTasksSection.retryButtonKey));
    await tester.pumpAndSettle();
    expect(tasks.watchCalls, 2);
    expect(find.text('Recovered fictional task'), findsOneWidget);
  });

  testWidgets('member load failure shows retry and recovers', (tester) async {
    final members = FakeMemberRepository()
      ..result = const MembersFailed(MemberFailureCode.unavailable);
    await pumpFamilyCareApp(
      tester,
      memberRepository: members,
      familyTaskRepository: FakeFamilyTaskRepository(),
      now: () => _now,
    );
    await _openFamily(tester);
    expect(
      find.text(
        "Couldn't load family members. Check your connection and try again.",
      ),
      findsOneWidget,
    );

    members.result = const MembersLoaded(_members);
    await tester.tap(find.byKey(FamilyMembersSection.retryButtonKey));
    await tester.pumpAndSettle();
    expect(find.byKey(FamilyMemberCard.cardKey('caregiver-1')), findsOneWidget);
  });

  testWidgets('checkbox marks done and reopens with double-tap guard', (
    tester,
  ) async {
    final pending = Completer<void>();
    final tasks = FakeFamilyTaskRepository()
      ..tasksResult = TasksLoaded([_task()])
      ..setDonePending = pending;
    await pumpFamilyCareApp(
      tester,
      memberRepository: _memberRepo(),
      familyTaskRepository: tasks,
      now: () => _now,
    );
    await _openFamily(tester);

    await tester.tap(find.byKey(FamilyTaskTile.checkboxKey('task-1')));
    await tester.pump();
    expect(tasks.setDoneCalls, 1);
    expect(tasks.setDoneRequests.single.done, isTrue);
    expect(tasks.setDoneRequests.single.actorUid, 'test-user');
    expect(tasks.setDoneRequests.single.taskId, 'task-1');
    expect(tasks.setDoneRequests.single.spaceId, 'test-space');

    await tester.tap(find.byKey(FamilyTaskTile.checkboxKey('task-1')));
    await tester.pump();
    expect(tasks.setDoneCalls, 1);

    pending.complete();
    await tester.pump();
    tasks.emitTasks(
      TasksLoaded([
        _task(
          status: FamilyTaskStatus.done,
          completedByUid: 'test-user',
          completedAt: DateTime.utc(2026, 1, 1, 10),
        ),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsOneWidget);

    await tester.tap(find.byKey(FamilyTaskTile.checkboxKey('task-1')));
    await tester.pumpAndSettle();
    expect(tasks.setDoneCalls, 2);
    expect(tasks.setDoneRequests.last.done, isFalse);
  });

  testWidgets('checkbox failure leaves the task unchanged and shows error', (
    tester,
  ) async {
    final tasks = FakeFamilyTaskRepository()
      ..tasksResult = TasksLoaded([_task()])
      ..setDoneFailureCode = FamilyTaskFailureCode.permissionDenied;
    await pumpFamilyCareApp(
      tester,
      memberRepository: _memberRepo(),
      familyTaskRepository: tasks,
      now: () => _now,
    );
    await _openFamily(tester);

    await tester.tap(find.byKey(FamilyTaskTile.checkboxKey('task-1')));
    await tester.pumpAndSettle();

    expect(find.text("You don't have permission to do this."), findsOneWidget);
    expect(find.text('Done'), findsNothing);
    expect(
      tester
          .widget<Checkbox>(find.byKey(FamilyTaskTile.checkboxKey('task-1')))
          .value,
      isFalse,
    );
  });

  testWidgets('add task validates, guards double submit, and assigns', (
    tester,
  ) async {
    final pending = Completer<void>();
    final tasks = FakeFamilyTaskRepository()
      ..tasksResult = const TasksLoaded([])
      ..createPending = pending;
    await pumpFamilyCareApp(
      tester,
      memberRepository: _memberRepo(),
      familyTaskRepository: tasks,
      now: () => _now,
    );
    await _openFamily(tester);

    await tester.tap(find.byKey(FamilyTasksSection.addTaskButtonKey));
    await tester.pumpAndSettle();
    expect(find.byKey(AddTaskSheet.sheetKey), findsOneWidget);

    await tester.tap(find.byKey(AddTaskSheet.assignButtonKey));
    await tester.pumpAndSettle();
    expect(find.text('Enter a task title.'), findsOneWidget);
    expect(tasks.createCalls, 0);

    await tester.enterText(
      find.byKey(AddTaskSheet.titleFieldKey),
      '  Call the fictional clinic  ',
    );
    await tester.tap(find.byKey(AddTaskSheet.assigneeChipKey('caregiver-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AddTaskSheet.dueChipKey(TaskDueOption.today)));
    await tester.pumpAndSettle();
    expect(
      find.byKey(AddTaskSheet.assigneeChipKey('recipient-1')),
      findsNothing,
    );

    await tester.tap(find.byKey(AddTaskSheet.assignButtonKey));
    await tester.pump();
    expect(tasks.createCalls, 1);
    expect(find.text('Assigning...'), findsOneWidget);
    await tester.tap(find.byKey(AddTaskSheet.assignButtonKey));
    await tester.pump();
    expect(tasks.createCalls, 1);

    pending.complete();
    await tester.pumpAndSettle();

    expect(find.byKey(AddTaskSheet.sheetKey), findsNothing);
    expect(tasks.lastCreateSpaceId, 'test-space');
    expect(tasks.lastCreateCreatedByUid, 'test-user');
    expect(tasks.lastCreateDraft?.title, 'Call the fictional clinic');
    expect(tasks.lastCreateDraft?.assignedToUid, 'caregiver-1');
    // Casablanca is UTC+1 in January: end of Jan 1 local is 22:59:59 UTC.
    expect(tasks.lastCreateDraft?.dueAt, DateTime.utc(2026, 1, 1, 22, 59, 59));
    expect(find.text('Task added.'), findsOneWidget);
  });

  testWidgets('add task supports picking a date', (tester) async {
    DateTime? pickerInitial;
    final tasks = FakeFamilyTaskRepository()
      ..tasksResult = const TasksLoaded([]);
    await pumpFamilyCareApp(
      tester,
      memberRepository: _memberRepo(),
      familyTaskRepository: tasks,
      now: () => _now,
      taskDatePicker: (context, initialDate) async {
        pickerInitial = initialDate;
        return DateTime(2026, 2, 14, 15, 30);
      },
    );
    await _openFamily(tester);
    await tester.tap(find.byKey(FamilyTasksSection.addTaskButtonKey));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(AddTaskSheet.titleFieldKey),
      'Book fictional visit',
    );
    await tester.tap(
      find.byKey(AddTaskSheet.dueChipKey(TaskDueOption.pickDate)),
    );
    await tester.pumpAndSettle();
    expect(pickerInitial, DateTime(2026, 1, 1));

    await tester.tap(find.byKey(AddTaskSheet.assignButtonKey));
    await tester.pumpAndSettle();

    expect(tasks.createCalls, 1);
    expect(tasks.lastCreateDraft?.dueAt, DateTime.utc(2026, 2, 14, 22, 59, 59));
  });

  testWidgets('add task failure keeps the sheet open and shows the error', (
    tester,
  ) async {
    final tasks = FakeFamilyTaskRepository()
      ..tasksResult = const TasksLoaded([])
      ..createFailureCode = FamilyTaskFailureCode.permissionDenied;
    await pumpFamilyCareApp(
      tester,
      memberRepository: _memberRepo(),
      familyTaskRepository: tasks,
      now: () => _now,
    );
    await _openFamily(tester);
    await tester.tap(find.byKey(FamilyTasksSection.addTaskButtonKey));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(AddTaskSheet.titleFieldKey),
      'Fictional task',
    );
    await tester.tap(find.byKey(AddTaskSheet.assignButtonKey));
    await tester.pumpAndSettle();

    expect(find.byKey(AddTaskSheet.sheetKey), findsOneWidget);
    expect(find.byKey(AddTaskSheet.errorBannerKey), findsOneWidget);
    expect(find.text("You don't have permission to do this."), findsOneWidget);
    expect(find.text('Assign'), findsOneWidget);
  });

  testWidgets('renders Arabic labels right-to-left', (tester) async {
    final invitations = FakeInvitationRepository()
      ..pendingInvitations = [_invitation()];
    final tasks = FakeFamilyTaskRepository()
      ..tasksResult = TasksLoaded([_task()]);
    await pumpFamilyCareApp(
      tester,
      locale: const Locale('ar'),
      invitationRepository: invitations,
      memberRepository: _memberRepo(),
      familyTaskRepository: tasks,
      now: () => _now,
    );
    await tester.tap(find.byIcon(Icons.people_outline));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byKey(FamilyPage.pageKey)),
    );
    expect(find.text(l10n.familyPendingInvitationsTitle), findsOneWidget);
    expect(find.text(l10n.familyMembersTitle), findsOneWidget);
    expect(find.text(l10n.familyTasksTitle), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byKey(FamilyPage.pageKey))),
      TextDirection.rtl,
    );
  });
}
