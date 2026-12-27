import 'dart:async';

import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/core/widgets/offline_banner.dart';
import 'package:app_medicament/core/widgets/status_chip.dart';
import 'package:app_medicament/features/care_space/domain/entities/care_recipient.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_member.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:app_medicament/features/medications/domain/entities/dose.dart';
import 'package:app_medicament/features/medications/domain/entities/medication.dart';
import 'package:app_medicament/features/medications/domain/repositories/medication_repository.dart';
import 'package:app_medicament/features/medications/presentation/pages/medication_details_page.dart';
import 'package:app_medicament/features/medications/presentation/pages/medication_form_page.dart';
import 'package:app_medicament/features/medications/presentation/widgets/dose_card.dart';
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
];

Medication _medication({
  MedicationStatus status = MedicationStatus.active,
  String? instructions = '  Take with food  ',
  List<MedicationSchedule>? schedules,
}) {
  return Medication(
    id: 'med-1',
    recipientId: 'test-recipient',
    name: 'Paracetamol',
    prescribedDosage: '500 mg',
    instructions: instructions,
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
            endDate: DateTime.utc(2025, 12, 1),
            active: false,
          ),
        ],
    createdByUid: 'test-user',
    createdAt: DateTime.utc(2025, 12, 1),
    updatedAt: DateTime.utc(2025, 12, 2),
  );
}

Dose _dose({
  String id = 'dose-1',
  DoseStatus status = DoseStatus.taken,
  String? confirmedByUid = 'caregiver-1',
  DateTime? confirmedAt,
}) {
  return Dose(
    id: id,
    medicationId: 'med-1',
    scheduleId: 'sched-1',
    recipientId: 'test-recipient',
    medicationName: 'Paracetamol',
    prescribedDosage: '500 mg',
    caregiverUids: const ['test-user', 'caregiver-1'],
    scheduledAt: DateTime.utc(2026, 1, 1, 8),
    localDate: '2026-01-01',
    status: status,
    confirmedByUid: confirmedByUid,
    confirmedAt: confirmedAt ?? DateTime.utc(2026, 1, 1, 8, 10),
  );
}

FakeCareSpaceRepository _careRepo() {
  return FakeCareSpaceRepository(recipient: _utcRecipient);
}

FakeMemberRepository _memberRepo() {
  return FakeMemberRepository()..result = const MembersLoaded(_members);
}

GoRouter _router(WidgetTester tester) {
  return GoRouter.of(tester.element(find.byType(Scaffold).first));
}

Future<void> _pushDetails(WidgetTester tester, String id) async {
  _router(tester).push(AppRoutes.medicationDetailsPath(id));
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
    alwaysUse24HourFormat: false,
  );
}

void main() {
  testWidgets('details show loading, all fields, schedules, and recent doses', (
    tester,
  ) async {
    final medicationPending = Completer<void>();
    final medications = FakeMedicationRepository()
      ..medications['med-1'] = _medication()
      ..medicationPending = medicationPending
      ..medicationDoses['med-1'] = [_dose()];

    await pumpFamilyCareApp(
      tester,
      size: const Size(400, 2200),
      careSpaceRepository: _careRepo(),
      medicationRepository: medications,
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    _router(tester).push(AppRoutes.medicationDetailsPath('med-1'));
    await tester.pumpAndSettle();

    expect(find.byKey(MedicationDetailsPage.pageKey), findsOneWidget);
    expect(find.byType(LoadingSkeleton), findsWidgets);
    expect(medications.medicationFetchCalls, 1);

    medicationPending.complete();
    await tester.pumpAndSettle();

    expect(find.byType(LoadingSkeleton), findsNothing);
    expect(find.text('Medication details'), findsOneWidget);
    expect(find.text('Paracetamol'), findsWidgets);
    expect(find.text('500 mg'), findsWidgets);
    expect(find.text('  Take with food  '), findsOneWidget);
    expect(find.byKey(MedicationDetailsPage.editButtonKey), findsOneWidget);

    final activeChip = tester.widget<StatusChip>(find.byType(StatusChip).first);
    expect(activeChip.status.name, 'active');

    expect(find.text(_formatTime(tester, 8, 0)), findsWidgets);
    expect(find.text(_formatTime(tester, 20, 0)), findsOneWidget);
    expect(find.text(_formatTime(tester, 12, 0)), findsOneWidget);
    expect(find.text('No longer active'), findsOneWidget);
    expect(find.text('Selected days'), findsOneWidget);
    expect(find.text('Mon'), findsOneWidget);
    expect(find.text('Wed'), findsOneWidget);
    expect(find.text('Fri'), findsOneWidget);
    expect(find.text('Active'), findsWidgets);
    expect(find.text('Status'), findsOneWidget);

    expect(find.text('Sara'), findsOneWidget);
    expect(find.text('Omar'), findsOneWidget);

    expect(medications.medicationDosesCalls, 1);
    expect(medications.lastMedicationDosesMedicationId, 'med-1');
    expect(medications.lastMedicationDosesLimit, 10);

    final doseCard = find.byKey(DoseCard.cardKey('dose-1'));
    expect(doseCard, findsOneWidget);
    expect(
      find.descendant(of: doseCard, matching: find.text('Taken')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: doseCard,
        matching: find.textContaining('Confirmed by Omar'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: doseCard, matching: find.textContaining('8:10')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: doseCard,
        matching: find.byKey(DoseCard.confirmButtonKey('dose-1')),
      ),
      findsNothing,
    );
  });

  testWidgets('details show not-found state', (tester) async {
    await pumpFamilyCareApp(
      tester,
      careSpaceRepository: _careRepo(),
      medicationRepository: FakeMedicationRepository(),
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await _pushDetails(tester, 'missing-med');

    expect(find.byKey(MedicationDetailsPage.pageKey), findsOneWidget);
    expect(
      find.text('This medication is no longer available.'),
      findsOneWidget,
    );
    expect(find.byKey(MedicationDetailsPage.editButtonKey), findsNothing);
  });

  testWidgets('details show offline error and retry recovers', (tester) async {
    final medications = FakeMedicationRepository()
      ..medicationFailureCode = MedicationFailureCode.unavailable;

    await pumpFamilyCareApp(
      tester,
      careSpaceRepository: _careRepo(),
      medicationRepository: medications,
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await _pushDetails(tester, 'med-1');

    expect(find.byKey(OfflineBanner.bannerKey), findsOneWidget);
    expect(
      find.text(
        "Couldn't load this medication. Check your connection and try again.",
      ),
      findsOneWidget,
    );

    medications.medicationFailureCode = null;
    medications.medications['med-1'] = _medication();
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(medications.medicationFetchCalls, 2);
    expect(find.text('Paracetamol'), findsWidgets);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('recent doses handle loading, empty, error, and retry', (
    tester,
  ) async {
    final dosesPending = Completer<void>();
    final medications = FakeMedicationRepository()
      ..medications['med-1'] = _medication()
      ..medicationDosesPending = dosesPending;

    await pumpFamilyCareApp(
      tester,
      size: const Size(400, 1800),
      careSpaceRepository: _careRepo(),
      medicationRepository: medications,
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await _pushDetails(tester, 'med-1');

    expect(find.byType(LoadingSkeleton), findsNWidgets(2));
    expect(find.text('No doses recorded yet.'), findsNothing);

    dosesPending.complete();
    await tester.pumpAndSettle();

    expect(find.byType(LoadingSkeleton), findsNothing);
    expect(find.text('No doses recorded yet.'), findsOneWidget);
  });

  testWidgets('recent doses error shows offline banner and retries', (
    tester,
  ) async {
    final failing = FakeMedicationRepository()
      ..medications['med-1'] = _medication()
      ..medicationDosesFailureCode = MedicationFailureCode.unavailable;

    await pumpFamilyCareApp(
      tester,
      size: const Size(400, 1800),
      careSpaceRepository: _careRepo(),
      medicationRepository: failing,
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await _pushDetails(tester, 'med-1');

    expect(find.byKey(OfflineBanner.bannerKey), findsOneWidget);
    expect(find.text("Couldn't load recent doses."), findsOneWidget);

    failing.medicationDosesFailureCode = null;
    failing.medicationDoses['med-1'] = [
      _dose(
        id: 'dose-retry',
        status: DoseStatus.unconfirmed,
        confirmedByUid: null,
      ),
    ];
    final retryFinder = find.byKey(MedicationDetailsPage.recentDosesRetryKey);
    await tester.ensureVisible(retryFinder);
    await tester.tap(retryFinder);
    await tester.pumpAndSettle();

    expect(failing.medicationDosesCalls, 2);
    expect(find.byKey(DoseCard.cardKey('dose-retry')), findsOneWidget);
    expect(find.text("Couldn't load recent doses."), findsNothing);
  });

  testWidgets(
    'details offline banner shows when member lookup is unavailable',
    (tester) async {
      final medications = FakeMedicationRepository()
        ..medications['med-1'] = _medication()
        ..medicationDoses['med-1'] = [_dose()];
      final members = FakeMemberRepository()
        ..result = const MembersFailed(MemberFailureCode.unavailable);

      await pumpFamilyCareApp(
        tester,
        size: const Size(400, 1800),
        careSpaceRepository: _careRepo(),
        medicationRepository: medications,
        memberRepository: members,
        now: () => _now,
      );
      await _pushDetails(tester, 'med-1');

      expect(find.byKey(OfflineBanner.bannerKey), findsOneWidget);
      expect(find.text('Family member'), findsWidgets);
    },
  );

  testWidgets('Edit opens prefilled form and refreshes details after save', (
    tester,
  ) async {
    final medications = FakeMedicationRepository()
      ..medications['med-1'] = _medication(status: MedicationStatus.paused)
      ..medicationDoses['med-1'] = [_dose()];

    await pumpFamilyCareApp(
      tester,
      size: const Size(400, 2600),
      careSpaceRepository: _careRepo(),
      medicationRepository: medications,
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await _pushDetails(tester, 'med-1');

    await tester.tap(find.byKey(MedicationDetailsPage.editButtonKey));
    await tester.pumpAndSettle();

    expect(find.byKey(MedicationFormPage.pageKey), findsOneWidget);
    expect(find.text('Edit medication'), findsOneWidget);
    expect(_controllerText(tester, MedicationForm.nameFieldKey), 'Paracetamol');
    expect(_controllerText(tester, MedicationForm.dosageFieldKey), '500 mg');
    expect(
      _controllerText(tester, MedicationForm.instructionsFieldKey),
      '  Take with food  ',
    );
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
    expect(find.byKey(MedicationForm.timePickerKey(0)), findsOneWidget);
    expect(find.byKey(MedicationForm.timePickerKey(1)), findsOneWidget);
    expect(find.byKey(MedicationForm.timePickerKey(2)), findsNothing);
    expect(find.text(_formatTime(tester, 8, 0)), findsOneWidget);
    expect(find.text(_formatTime(tester, 20, 0)), findsOneWidget);

    await tester.enterText(
      _textField(MedicationForm.nameFieldKey),
      'Paracetamol 650',
    );
    await tester.pump();
    await tester.tap(find.byKey(MedicationForm.saveButtonKey));
    await tester.pumpAndSettle();

    expect(medications.updateCalls, 1);
    expect(medications.lastUpdateExisting?.id, 'med-1');
    expect(medications.lastUpdateDraft?.name, 'Paracetamol 650');
    expect(medications.lastUpdateDraft?.status, MedicationStatus.paused);
    expect(medications.lastUpdateDraft?.schedules, hasLength(3));
    final schedules = medications.lastUpdateDraft!.schedules;
    expect(schedules[0].active, isTrue);
    expect(schedules[1].active, isTrue);
    expect(schedules[2].active, isFalse);
    expect(schedules.map((schedule) => schedule.id), [
      'sched-1',
      'sched-2',
      'sched-old',
    ]);

    expect(find.byKey(MedicationDetailsPage.pageKey), findsOneWidget);
    expect(find.byKey(MedicationFormPage.pageKey), findsNothing);
    expect(find.text('Paracetamol 650'), findsWidgets);
    expect(medications.medicationFetchCalls, 2);
  });
}
