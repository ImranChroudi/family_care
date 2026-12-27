import 'dart:async';

import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/features/care_space/domain/entities/care_recipient.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_member.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:app_medicament/features/medications/domain/entities/medication.dart';
import 'package:app_medicament/features/medications/domain/repositories/medication_repository.dart';
import 'package:app_medicament/features/medications/presentation/pages/medication_details_page.dart';
import 'package:app_medicament/features/medications/presentation/pages/medication_form_page.dart';
import 'package:app_medicament/features/medications/presentation/providers/medication_providers.dart';
import 'package:app_medicament/features/medications/presentation/widgets/medication_form.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_care_space_repository.dart';
import '../../../helpers/fake_medication_repository.dart';
import '../../../helpers/fake_member_repository.dart';
import '../../../helpers/test_app.dart';

final DateTime _now = DateTime.utc(2026, 1, 1, 10);

const CareRecipient _utcRecipient = CareRecipient(
  id: 'test-recipient',
  fullName: 'Youssef Bennani',
  relationshipLabel: 'Dad',
  timeZone: 'UTC',
);

const List<SpaceMember> _members = [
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
    uid: 'removed-user',
    role: SpaceRole.caregiver,
    status: MemberStatus.removed,
    displayName: 'Former Member',
  ),
  SpaceMember(
    uid: 'suspended-user',
    role: SpaceRole.caregiver,
    status: MemberStatus.suspended,
    displayName: 'Suspended Member',
  ),
  SpaceMember(
    uid: 'recipient-user',
    role: SpaceRole.careRecipient,
    status: MemberStatus.active,
    displayName: 'Youssef',
  ),
];

Medication _existingMedication({
  MedicationStatus status = MedicationStatus.paused,
  List<MedicationSchedule>? schedules,
}) {
  return Medication(
    id: 'med-1',
    recipientId: 'test-recipient',
    name: 'Paracetamol',
    prescribedDosage: '500 mg',
    instructions: '  Take with food  ',
    status: status,
    caregiverUids: const ['test-user', 'caregiver-1'],
    schedules:
        schedules ??
        [
          MedicationSchedule(
            id: 'sched-1',
            localTime: '08:00',
            recurrenceType: ScheduleRecurrence.daily,
            startDate: DateTime.utc(2025, 12, 1),
            active: true,
          ),
          MedicationSchedule(
            id: 'sched-2',
            localTime: '20:00',
            recurrenceType: ScheduleRecurrence.weekdays,
            weekdays: const [1, 3, 5],
            startDate: DateTime.utc(2025, 12, 1),
            active: true,
          ),
          MedicationSchedule(
            id: 'sched-old',
            localTime: '12:00',
            recurrenceType: ScheduleRecurrence.daily,
            startDate: DateTime.utc(2025, 11, 1),
            active: false,
          ),
        ],
    createdByUid: 'test-user',
    createdAt: DateTime.utc(2025, 12, 1),
    updatedAt: DateTime.utc(2025, 12, 2),
  );
}

FakeCareSpaceRepository _careRepo() {
  return FakeCareSpaceRepository(recipient: _utcRecipient);
}

FakeMemberRepository _memberRepo([List<SpaceMember> members = _members]) {
  return FakeMemberRepository()..result = MembersLoaded(members);
}

GoRouter _router(WidgetTester tester) {
  return GoRouter.of(tester.element(find.byType(Scaffold).first));
}

Future<void> _pushRoute(WidgetTester tester, String location) async {
  _router(tester).push(location);
  await tester.pumpAndSettle();
}

Finder _textField(Key key) {
  return find.descendant(
    of: find.byKey(key),
    matching: find.byType(EditableText),
  );
}

String _controllerText(WidgetTester tester, Key key) {
  return tester.widget<EditableText>(_textField(key)).controller.text;
}

String _formatTime(WidgetTester tester, int hour, int minute) {
  final context = tester.element(find.byType(Scaffold).last);
  return MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay(hour: hour, minute: minute),
    alwaysUse24HourFormat: true,
  );
}

MedicationTimePicker _queueTimePicker(List<TimeOfDay?> times) {
  var index = 0;
  return (context, initialTime) async {
    final value = index < times.length ? times[index] : null;
    index++;
    return value;
  };
}

void main() {
  testWidgets(
    'add form validates, preserves exact text, and blocks double submit',
    (tester) async {
      final createPending = Completer<void>();
      final medications = FakeMedicationRepository()
        ..createPending = createPending
        ..createdMedicationId = 'created-medication';

      await pumpFamilyCareApp(
        tester,
        size: const Size(400, 2600),
        careSpaceRepository: _careRepo(),
        medicationRepository: medications,
        memberRepository: _memberRepo(),
        now: () => _now,
        timePicker: _queueTimePicker(const [
          TimeOfDay(hour: 8, minute: 0),
          TimeOfDay(hour: 20, minute: 30),
        ]),
      );
      await _pushRoute(tester, AppRoutes.medicationNew);

      expect(find.byKey(MedicationFormPage.pageKey), findsOneWidget);
      expect(find.text('Add medication'), findsOneWidget);
      expect(
        find.text('Enter details exactly as written on the prescription.'),
        findsOneWidget,
      );
      expect(find.text('Times shown in UTC'), findsOneWidget);
      expect(
        find.byKey(MedicationForm.caregiverTileKey('test-user')),
        findsOneWidget,
      );
      expect(
        find.byKey(MedicationForm.caregiverTileKey('caregiver-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(MedicationForm.caregiverTileKey('removed-user')),
        findsNothing,
      );
      expect(
        find.byKey(MedicationForm.caregiverTileKey('suspended-user')),
        findsNothing,
      );
      expect(
        find.byKey(MedicationForm.caregiverTileKey('recipient-user')),
        findsNothing,
      );
      expect(find.text('Choose time'), findsOneWidget);

      await tester.tap(find.byKey(MedicationForm.saveButtonKey));
      await tester.pumpAndSettle();

      expect(medications.createCalls, 0);
      expect(find.text('Enter the medication name.'), findsOneWidget);
      expect(find.text('Enter the prescribed dosage.'), findsOneWidget);
      expect(find.text('Choose a time.'), findsOneWidget);
      expect(find.text('Choose at least one caregiver.'), findsOneWidget);

      await tester.enterText(
        _textField(MedicationForm.nameFieldKey),
        '  Paracetamol  ',
      );
      await tester.enterText(
        _textField(MedicationForm.dosageFieldKey),
        ' 500 mg ',
      );
      await tester.enterText(
        _textField(MedicationForm.instructionsFieldKey),
        '  1 tablet  with food\n',
      );
      await tester.pump();

      await tester.tap(find.byKey(MedicationForm.timePickerKey(0)));
      await tester.pumpAndSettle();
      expect(find.text(_formatTime(tester, 8, 0)), findsOneWidget);

      await tester.tap(
        find.byKey(
          MedicationForm.recurrenceKey(0, ScheduleRecurrence.weekdays),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(MedicationForm.weekdayKey(0, DateTime.monday)),
        findsOneWidget,
      );

      await tester.tap(find.byKey(MedicationForm.saveButtonKey));
      await tester.pumpAndSettle();
      expect(medications.createCalls, 0);
      expect(find.text('Choose at least one day.'), findsOneWidget);

      await tester.tap(
        find.byKey(MedicationForm.weekdayKey(0, DateTime.monday)),
      );
      await tester.tap(
        find.byKey(MedicationForm.weekdayKey(0, DateTime.wednesday)),
      );
      await tester.pump();
      expect(find.text('Choose at least one day.'), findsNothing);

      await tester.tap(find.byKey(MedicationForm.addTimeButtonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(MedicationForm.timePickerKey(1)));
      await tester.pumpAndSettle();
      expect(find.text(_formatTime(tester, 20, 30)), findsOneWidget);

      await tester.tap(
        find.byKey(MedicationForm.caregiverTileKey('caregiver-1')),
      );
      await tester.pump();

      await tester.tap(find.byKey(MedicationForm.saveButtonKey));
      await tester.pump();

      expect(medications.createCalls, 1);
      expect(find.text('Saving...'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(MedicationForm.saveButtonKey))
            .onPressed,
        isNull,
      );
      await tester.tap(
        find.byKey(MedicationForm.saveButtonKey),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(medications.createCalls, 1);

      createPending.complete();
      await tester.pumpAndSettle();

      expect(find.byKey(MedicationDetailsPage.pageKey), findsOneWidget);
      expect(find.byKey(MedicationFormPage.pageKey), findsNothing);
      expect(medications.createCalls, 1);
      expect(medications.lastCreateSpaceId, 'test-space');
      expect(medications.lastCreateCreatedByUid, 'test-user');

      final draft = medications.lastCreateDraft!;
      expect(draft.recipientId, 'test-recipient');
      expect(draft.name, '  Paracetamol  ');
      expect(draft.prescribedDosage, ' 500 mg ');
      expect(draft.instructions, '  1 tablet  with food\n');
      expect(draft.status, MedicationStatus.active);
      expect(draft.caregiverUids, ['caregiver-1']);
      expect(draft.schedules, hasLength(2));
      final first = draft.schedules[0];
      final second = draft.schedules[1];
      expect(first.localTime, '08:00');
      expect(first.recurrenceType, ScheduleRecurrence.weekdays);
      expect(first.weekdays, [1, 3]);
      expect(first.active, isTrue);
      expect(first.startDate, _now);
      expect(second.localTime, '20:30');
      expect(second.recurrenceType, ScheduleRecurrence.daily);
      expect(second.weekdays, isEmpty);
      expect(second.active, isTrue);
      expect(second.startDate, _now);
      expect(first.id, isNotEmpty);
      expect(second.id, isNotEmpty);
      expect(first.id, isNot(second.id));

      expect(find.text('  Paracetamol  '), findsWidgets);
    },
  );

  testWidgets('save failure shows banner and retry succeeds', (tester) async {
    final medications = FakeMedicationRepository()
      ..createFailureCode = MedicationFailureCode.unavailable;

    await pumpFamilyCareApp(
      tester,
      size: const Size(400, 2600),
      careSpaceRepository: _careRepo(),
      medicationRepository: medications,
      memberRepository: _memberRepo(),
      now: () => _now,
      timePicker: _queueTimePicker(const [TimeOfDay(hour: 8, minute: 0)]),
    );
    await _pushRoute(tester, AppRoutes.medicationNew);

    await tester.enterText(
      _textField(MedicationForm.nameFieldKey),
      'Paracetamol',
    );
    await tester.enterText(_textField(MedicationForm.dosageFieldKey), '500 mg');
    await tester.tap(find.byKey(MedicationForm.timePickerKey(0)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(MedicationForm.caregiverTileKey('test-user')));
    await tester.pump();

    await tester.tap(find.byKey(MedicationForm.saveButtonKey));
    await tester.pumpAndSettle();

    expect(medications.createCalls, 1);
    expect(find.byKey(MedicationFormPage.pageKey), findsOneWidget);
    expect(find.byKey(MedicationForm.formErrorBannerKey), findsOneWidget);
    expect(find.text('Check your connection and try again.'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(MedicationForm.saveButtonKey))
          .onPressed,
      isNotNull,
    );

    medications.createFailureCode = null;
    await tester.tap(find.byKey(MedicationForm.saveButtonKey));
    await tester.pumpAndSettle();

    expect(medications.createCalls, 2);
    expect(find.byKey(MedicationDetailsPage.pageKey), findsOneWidget);
    expect(find.byKey(MedicationFormPage.pageKey), findsNothing);
  });

  testWidgets('discard changes dialog keeps editing or discards', (
    tester,
  ) async {
    final medications = FakeMedicationRepository();
    await pumpFamilyCareApp(
      tester,
      size: const Size(400, 2400),
      careSpaceRepository: _careRepo(),
      medicationRepository: medications,
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await _pushRoute(tester, AppRoutes.medicationNew);

    await tester.enterText(
      _textField(MedicationForm.nameFieldKey),
      'Unsaved name',
    );
    await tester.pump();

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byKey(MedicationForm.discardDialogKey), findsOneWidget);
    expect(find.text('Discard changes?'), findsOneWidget);
    expect(find.text("Your changes haven't been saved."), findsOneWidget);

    await tester.tap(find.byKey(MedicationForm.keepEditingKey));
    await tester.pumpAndSettle();

    expect(find.byKey(MedicationForm.discardDialogKey), findsNothing);
    expect(find.byKey(MedicationFormPage.pageKey), findsOneWidget);
    expect(
      _controllerText(tester, MedicationForm.nameFieldKey),
      'Unsaved name',
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(MedicationForm.discardConfirmKey));
    await tester.pumpAndSettle();

    expect(find.byKey(MedicationForm.discardDialogKey), findsNothing);
    expect(find.byKey(MedicationFormPage.pageKey), findsNothing);
    expect(medications.createCalls, 0);
    expect(medications.updateCalls, 0);
  });

  testWidgets('edit form preserves status and replaces changed schedules', (
    tester,
  ) async {
    final medications = FakeMedicationRepository()
      ..medications['med-1'] = _existingMedication();

    await pumpFamilyCareApp(
      tester,
      size: const Size(400, 2600),
      careSpaceRepository: _careRepo(),
      medicationRepository: medications,
      memberRepository: _memberRepo(),
      now: () => _now,
      timePicker: _queueTimePicker(const [TimeOfDay(hour: 9, minute: 30)]),
    );
    await _pushRoute(tester, AppRoutes.medicationEditPath('med-1'));

    expect(find.byKey(MedicationFormPage.pageKey), findsOneWidget);
    expect(find.text('Edit medication'), findsOneWidget);
    expect(_controllerText(tester, MedicationForm.nameFieldKey), 'Paracetamol');
    expect(_controllerText(tester, MedicationForm.dosageFieldKey), '500 mg');
    expect(
      _controllerText(tester, MedicationForm.instructionsFieldKey),
      '  Take with food  ',
    );
    expect(find.byKey(MedicationForm.timePickerKey(0)), findsOneWidget);
    expect(find.byKey(MedicationForm.timePickerKey(1)), findsOneWidget);
    expect(find.byKey(MedicationForm.timePickerKey(2)), findsNothing);
    expect(find.text(_formatTime(tester, 8, 0)), findsOneWidget);
    expect(find.text(_formatTime(tester, 20, 0)), findsOneWidget);
    expect(
      tester
          .widget<CheckboxListTile>(
            find.byKey(MedicationForm.caregiverTileKey('test-user')),
          )
          .value,
      isTrue,
    );
    expect(
      tester
          .widget<CheckboxListTile>(
            find.byKey(MedicationForm.caregiverTileKey('caregiver-1')),
          )
          .value,
      isTrue,
    );
    expect(
      tester
          .widget<FilterChip>(
            find.byKey(MedicationForm.weekdayKey(1, DateTime.monday)),
          )
          .selected,
      isTrue,
    );
    expect(
      tester
          .widget<FilterChip>(
            find.byKey(MedicationForm.weekdayKey(1, DateTime.tuesday)),
          )
          .selected,
      isFalse,
    );

    await tester.tap(find.byKey(MedicationForm.timePickerKey(0)));
    await tester.pumpAndSettle();
    expect(find.text(_formatTime(tester, 9, 30)), findsOneWidget);

    await tester.tap(find.byKey(MedicationForm.removeTimeKey(1)));
    await tester.pumpAndSettle();
    expect(find.byKey(MedicationForm.timePickerKey(1)), findsNothing);

    await tester.tap(find.byKey(MedicationForm.saveButtonKey));
    await tester.pumpAndSettle();

    expect(medications.updateCalls, 1);
    expect(medications.lastUpdateExisting?.id, 'med-1');
    expect(find.byKey(MedicationFormPage.pageKey), findsNothing);

    final draft = medications.lastUpdateDraft!;
    expect(draft.name, 'Paracetamol');
    expect(draft.prescribedDosage, '500 mg');
    expect(draft.instructions, '  Take with food  ');
    expect(draft.status, MedicationStatus.paused);
    expect(draft.caregiverUids, containsAll(['test-user', 'caregiver-1']));
    expect(draft.schedules, hasLength(4));

    final byId = {
      for (final schedule in draft.schedules) schedule.id: schedule,
    };
    expect(byId['sched-1']!.active, isFalse);
    expect(byId['sched-2']!.active, isFalse);
    expect(byId['sched-old']!.active, isFalse);
    expect(byId.keys.where((id) => id.startsWith('schedule_')), hasLength(1));

    final added = draft.schedules.last;
    expect(added.id, startsWith('schedule_'));
    expect(added.active, isTrue);
    expect(added.localTime, '09:30');
    expect(added.recurrenceType, ScheduleRecurrence.daily);
    expect(added.weekdays, isEmpty);
    expect(added.startDate, _now);
  });

  testWidgets('caregiver list error retries', (tester) async {
    final members = FakeMemberRepository()
      ..result = const MembersFailed(MemberFailureCode.unavailable);

    await pumpFamilyCareApp(
      tester,
      size: const Size(400, 2400),
      careSpaceRepository: _careRepo(),
      medicationRepository: FakeMedicationRepository(),
      memberRepository: members,
      now: () => _now,
    );
    await _pushRoute(tester, AppRoutes.medicationNew);

    expect(
      find.text("Couldn't load family members. Try again."),
      findsOneWidget,
    );
    expect(find.byKey(MedicationForm.caregiversRetryKey), findsOneWidget);
    expect(
      find.byKey(MedicationForm.caregiverTileKey('test-user')),
      findsNothing,
    );

    members.result = const MembersLoaded(_members);
    await tester.tap(find.byKey(MedicationForm.caregiversRetryKey));
    await tester.pumpAndSettle();

    expect(members.fetchCalls, 2);
    expect(find.text("Couldn't load family members. Try again."), findsNothing);
    expect(
      find.byKey(MedicationForm.caregiverTileKey('test-user')),
      findsOneWidget,
    );
    expect(
      find.byKey(MedicationForm.caregiverTileKey('caregiver-1')),
      findsOneWidget,
    );
  });

  testWidgets('medication time picker uses 24-hour 00-23 format', (
    tester,
  ) async {
    await pumpFamilyCareApp(
      tester,
      size: const Size(400, 2400),
      careSpaceRepository: _careRepo(),
      medicationRepository: FakeMedicationRepository(),
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await _pushRoute(tester, AppRoutes.medicationNew);
    await tester.tap(find.byKey(MedicationForm.timePickerKey(0)));
    await tester.pumpAndSettle();

    final dialogContext = tester.element(find.byType(Dialog).last);
    expect(MediaQuery.alwaysUse24HourFormatOf(dialogContext), isTrue);
    expect(find.text('AM'), findsNothing);
    expect(find.text('PM'), findsNothing);
  });
}
