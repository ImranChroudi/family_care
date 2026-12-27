import 'dart:async';

import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/widgets/app_status.dart';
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
import 'package:app_medicament/features/medications/presentation/pages/medications_page.dart';
import 'package:app_medicament/features/medications/presentation/widgets/dose_card.dart';
import 'package:app_medicament/features/medications/presentation/widgets/history_doses_tab.dart';
import 'package:app_medicament/features/medications/presentation/widgets/medications_list_tab.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_care_space_repository.dart';
import '../../../helpers/fake_medication_repository.dart';
import '../../../helpers/fake_member_repository.dart';
import '../../../helpers/fake_space_membership_repository.dart';
import '../../../helpers/test_app.dart';

final DateTime _now = DateTime.utc(2026, 1, 1, 10);

const CareRecipient _utcRecipient = CareRecipient(
  id: 'test-recipient',
  fullName: 'Youssef Bennani',
  relationshipLabel: 'Dad',
  timeZone: 'UTC',
);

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
];

Dose _dose({
  required String id,
  DateTime? scheduledAt,
  String localDate = '2026-01-01',
  DoseStatus status = DoseStatus.pending,
  String medicationId = 'med-1',
  String medicationName = 'Paracetamol',
  String prescribedDosage = '500 mg',
  List<String> caregiverUids = const ['caregiver-1'],
  String? confirmedByUid,
  DateTime? confirmedAt,
}) {
  return Dose(
    id: id,
    medicationId: medicationId,
    scheduleId: 'schedule-1',
    recipientId: 'test-recipient',
    medicationName: medicationName,
    prescribedDosage: prescribedDosage,
    caregiverUids: caregiverUids,
    scheduledAt: scheduledAt ?? DateTime.utc(2026, 1, 1, 8),
    localDate: localDate,
    status: status,
    confirmedByUid: confirmedByUid,
    confirmedAt: confirmedAt,
  );
}

Medication _medication({
  String id = 'med-1',
  String name = 'Paracetamol',
  String dosage = '500 mg',
  String? instructions = 'Take exactly with food.',
}) {
  return Medication(
    id: id,
    recipientId: 'test-recipient',
    name: name,
    prescribedDosage: dosage,
    instructions: instructions,
    status: MedicationStatus.active,
    caregiverUids: const ['test-user'],
    schedules: [
      MedicationSchedule(
        id: 'schedule-1',
        localTime: '08:00',
        recurrenceType: ScheduleRecurrence.daily,
        startDate: DateTime.utc(2025, 12, 1),
        active: true,
      ),
    ],
    createdByUid: 'test-user',
  );
}

FakeMemberRepository _memberRepo() {
  return FakeMemberRepository()..result = const MembersLoaded(_members);
}

FakeCareSpaceRepository _careRepo() {
  return FakeCareSpaceRepository(recipient: _utcRecipient);
}

Future<void> _openMedications(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.medication_outlined));
  await tester.pumpAndSettle();
  expect(find.byKey(MedicationsPage.pageKey), findsOneWidget);
}

Future<void> _tapTab(WidgetTester tester, Key key) async {
  final tab = find.byKey(key);
  await tester.ensureVisible(tab);
  await tester.pumpAndSettle();
  await tester.tap(tab);
  await tester.pumpAndSettle();
}

Future<void> _openTodayTab(WidgetTester tester) async {
  await _tapTab(tester, MedicationsPage.todayTabKey);
}

String _formatTime(WidgetTester tester, int hour, int minute) {
  final context = tester.element(find.byType(Scaffold).last);
  return MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay(hour: hour, minute: minute),
    alwaysUse24HourFormat: true,
  );
}

void main() {
  testWidgets(
    'All medications lists every medication even without generated doses',
    (tester) async {
      final active = _medication();
      final paused =
          _medication(
            id: 'med-2',
            name: 'Vitamin D',
            dosage: '1 drop',
            instructions: null,
          ).copyWith(
            status: MedicationStatus.paused,
            caregiverUids: const ['caregiver-1'],
            schedules: [
              MedicationSchedule(
                id: 'sched-paused-1',
                localTime: '20:00',
                recurrenceType: ScheduleRecurrence.daily,
                startDate: DateTime.utc(2025, 12, 1),
                active: true,
              ),
              MedicationSchedule(
                id: 'sched-paused-old',
                localTime: '12:00',
                recurrenceType: ScheduleRecurrence.daily,
                startDate: DateTime.utc(2025, 11, 1),
                active: false,
              ),
            ],
          );
      final medications = FakeMedicationRepository()
        ..medicationsResult = MedicationsLoaded([active, paused])
        ..medications['med-1'] = active
        ..medications['med-2'] = paused;

      await pumpFamilyCareApp(
        tester,
        size: const Size(400, 1400),
        careSpaceRepository: _careRepo(),
        medicationRepository: medications,
        memberRepository: _memberRepo(),
        now: () => _now,
      );
      await _openMedications(tester);

      expect(medications.medicationsWatchCalls, 1);
      expect(medications.lastMedicationsSpaceId, 'test-space');
      expect(find.text('Paracetamol'), findsOneWidget);
      expect(find.text('500 mg'), findsOneWidget);
      expect(find.text('Take exactly with food.'), findsOneWidget);
      expect(find.text('Vitamin D'), findsOneWidget);
      expect(find.text('1 drop'), findsOneWidget);
      expect(find.text(_formatTime(tester, 8, 0)), findsOneWidget);
      expect(find.text(_formatTime(tester, 20, 0)), findsOneWidget);
      expect(find.text(_formatTime(tester, 12, 0)), findsNothing);
      expect(find.byTooltip('Sara'), findsOneWidget);
      expect(find.byTooltip('Omar'), findsOneWidget);

      final activeCard = find.byKey(
        MedicationsListTab.medicationCardKey('med-1'),
      );
      final pausedCard = find.byKey(
        MedicationsListTab.medicationCardKey('med-2'),
      );
      expect(
        tester
            .widget<StatusChip>(
              find.descendant(
                of: activeCard,
                matching: find.byType(StatusChip),
              ),
            )
            .status,
        AppStatus.active,
      );
      expect(
        tester
            .widget<StatusChip>(
              find.descendant(
                of: pausedCard,
                matching: find.byType(StatusChip),
              ),
            )
            .status,
        AppStatus.paused,
      );

      await tester.tap(activeCard);
      await tester.pumpAndSettle();
      expect(find.byKey(MedicationDetailsPage.pageKey), findsOneWidget);
    },
  );

  testWidgets('All medications shows loading then the empty state', (
    tester,
  ) async {
    final gate = Completer<void>();
    final medications = FakeMedicationRepository()
      ..medicationsStreamGate = gate;

    await pumpFamilyCareApp(
      tester,
      careSpaceRepository: _careRepo(),
      medicationRepository: medications,
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await tester.tap(find.byIcon(Icons.medication_outlined));
    await tester.pump();
    await tester.pump();

    expect(find.byKey(MedicationsPage.pageKey), findsOneWidget);
    expect(find.byType(LoadingSkeleton), findsWidgets);
    expect(find.text('No medications yet'), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();

    expect(find.byType(LoadingSkeleton), findsNothing);
    expect(find.text('No medications yet'), findsOneWidget);
    expect(find.text('Add a medication to see it here.'), findsOneWidget);
    expect(find.byKey(MedicationsPage.addMedicationButtonKey), findsOneWidget);
  });

  testWidgets('All medications shows offline error and retries', (
    tester,
  ) async {
    final medications = FakeMedicationRepository()
      ..medicationsResult = const MedicationsFailed(
        MedicationFailureCode.unavailable,
      );

    await pumpFamilyCareApp(
      tester,
      careSpaceRepository: _careRepo(),
      medicationRepository: medications,
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await _openMedications(tester);

    expect(find.byKey(OfflineBanner.bannerKey), findsOneWidget);
    expect(
      find.text(
        "Couldn't load medications. Check your connection and try again.",
      ),
      findsOneWidget,
    );

    medications.medicationsResult = MedicationsLoaded([_medication()]);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(medications.medicationsWatchCalls, 2);
    expect(
      find.byKey(MedicationsListTab.medicationCardKey('med-1')),
      findsOneWidget,
    );
    expect(find.byKey(OfflineBanner.bannerKey), findsNothing);
  });

  testWidgets('All medications updates live when a medication is added', (
    tester,
  ) async {
    final medications = FakeMedicationRepository();

    await pumpFamilyCareApp(
      tester,
      careSpaceRepository: _careRepo(),
      medicationRepository: medications,
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await _openMedications(tester);
    expect(find.text('No medications yet'), findsOneWidget);

    medications.emitMedications(
      MedicationsLoaded([
        _medication(
          id: 'new-med',
          name: 'Ibuprofen',
          dosage: '200 mg',
          instructions: null,
        ),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.text('No medications yet'), findsNothing);
    expect(find.text('Ibuprofen'), findsOneWidget);
    expect(find.text('200 mg'), findsOneWidget);
  });

  testWidgets(
    'Today tab groups doses by time with pending first and exact details',
    (tester) async {
      final medications = FakeMedicationRepository()
        ..todayResult = DosesLoaded([
          _dose(
            id: 'morning-taken',
            scheduledAt: DateTime.utc(2026, 1, 1, 7),
            status: DoseStatus.taken,
            confirmedByUid: 'test-user',
            confirmedAt: DateTime.utc(2026, 1, 1, 7, 5),
            prescribedDosage: '1 tablet (500 mg)',
          ),
          _dose(
            id: 'morning-pending-1',
            scheduledAt: DateTime.utc(2026, 1, 1, 8),
          ),
          _dose(
            id: 'morning-pending-2',
            scheduledAt: DateTime.utc(2026, 1, 1, 9),
            medicationId: 'med-2',
            medicationName: 'Vitamin D',
            prescribedDosage: '1 drop',
            caregiverUids: const ['test-user'],
          ),
          _dose(
            id: 'evening-unconfirmed',
            scheduledAt: DateTime.utc(2026, 1, 1, 19),
            status: DoseStatus.unconfirmed,
            medicationId: 'med-2',
            medicationName: 'Vitamin D',
            prescribedDosage: '1 drop',
          ),
        ])
        ..medications['med-1'] = _medication();
      final members = _memberRepo();

      await pumpFamilyCareApp(
        tester,
        size: const Size(400, 1800),
        careSpaceRepository: _careRepo(),
        medicationRepository: medications,
        memberRepository: members,
        now: () => _now,
      );
      await _openMedications(tester);
      await _openTodayTab(tester);

      expect(medications.todayWatchCalls, 1);
      expect(medications.lastWatchSpaceId, 'test-space');
      expect(medications.lastWatchLocalDate, '2026-01-01');
      expect(medications.historyCalls, 0);

      expect(find.text('Times shown in UTC'), findsOneWidget);
      expect(find.text('Morning'), findsOneWidget);
      expect(find.text('Evening'), findsOneWidget);
      expect(find.text('Afternoon'), findsNothing);
      expect(find.text('Night'), findsNothing);

      final cards = tester
          .widgetList<DoseCard>(find.byType(DoseCard))
          .map((card) => card.dose.id)
          .toList();
      expect(cards, [
        'morning-pending-1',
        'morning-pending-2',
        'morning-taken',
        'evening-unconfirmed',
      ]);

      expect(find.text('1 tablet (500 mg)'), findsOneWidget);
      expect(find.text('Take exactly with food.'), findsWidgets);
      expect(find.byTooltip('Omar'), findsNWidgets(3));
      expect(find.byTooltip('Sara'), findsOneWidget);

      final confirmedCard = find.byKey(DoseCard.cardKey('morning-taken'));
      expect(
        find.descendant(of: confirmedCard, matching: find.text('Taken')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: confirmedCard,
          matching: find.textContaining('Confirmed by Sara'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: confirmedCard,
          matching: find.textContaining('07:05'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: confirmedCard,
          matching: find.byKey(DoseCard.confirmButtonKey('morning-taken')),
        ),
        findsNothing,
      );

      final pendingCard = find.byKey(DoseCard.cardKey('morning-pending-1'));
      expect(
        tester
            .widget<StatusChip>(
              find.descendant(
                of: pendingCard,
                matching: find.byType(StatusChip),
              ),
            )
            .status,
        AppStatus.pending,
      );
      expect(
        find.descendant(
          of: pendingCard,
          matching: find.byKey(DoseCard.confirmButtonKey('morning-pending-1')),
        ),
        findsOneWidget,
      );

      final unconfirmedCard = find.byKey(
        DoseCard.cardKey('evening-unconfirmed'),
      );
      expect(
        tester
            .widget<StatusChip>(
              find.descendant(
                of: unconfirmedCard,
                matching: find.byType(StatusChip),
              ),
            )
            .status,
        AppStatus.notConfirmed,
      );
      expect(
        find.descendant(of: unconfirmedCard, matching: find.text('Taken')),
        findsNothing,
      );
      expect(
        find.descendant(
          of: unconfirmedCard,
          matching: find.byKey(
            DoseCard.confirmButtonKey('evening-unconfirmed'),
          ),
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    'confirming a dose shows progress, blocks double taps, then Taken',
    (tester) async {
      final confirmPending = Completer<void>();
      final medications = FakeMedicationRepository()
        ..todayResult = DosesLoaded([
          _dose(id: 'pending-1', scheduledAt: DateTime.utc(2026, 1, 1, 8)),
        ])
        ..confirmPending = confirmPending
        ..confirmerUid = 'test-user'
        ..confirmedAt = DateTime.utc(2026, 1, 1, 8, 5);

      await pumpFamilyCareApp(
        tester,
        careSpaceRepository: _careRepo(),
        medicationRepository: medications,
        memberRepository: _memberRepo(),
        now: () => _now,
      );
      await _openMedications(tester);
      await _openTodayTab(tester);

      final confirmButton = find.byKey(DoseCard.confirmButtonKey('pending-1'));
      await tester.tap(confirmButton);
      await tester.pump();

      expect(medications.confirmCalls, 1);
      expect(medications.lastConfirmSpaceId, 'test-space');
      expect(medications.lastConfirmDoseId, 'pending-1');
      expect(find.text('Confirming...'), findsOneWidget);
      expect(tester.widget<FilledButton>(confirmButton).onPressed, isNull);
      await tester.tap(confirmButton, warnIfMissed: false);
      await tester.pump();
      expect(medications.confirmCalls, 1);

      final card = find.byKey(DoseCard.cardKey('pending-1'));
      expect(
        tester
            .widget<StatusChip>(
              find.descendant(of: card, matching: find.byType(StatusChip)),
            )
            .status,
        AppStatus.pending,
      );
      expect(
        find.descendant(of: card, matching: find.text('Taken')),
        findsNothing,
      );

      confirmPending.complete();
      await tester.pumpAndSettle();

      expect(medications.confirmCalls, 1);
      expect(
        tester
            .widget<StatusChip>(
              find.descendant(of: card, matching: find.byType(StatusChip)),
            )
            .status,
        AppStatus.taken,
      );
      expect(
        find.descendant(of: card, matching: find.text('Taken')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: card,
          matching: find.textContaining('Confirmed by Sara'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('08:05'), findsOneWidget);
      expect(confirmButton, findsNothing);
    },
  );

  testWidgets('confirm failure stays pending and shows a friendly error', (
    tester,
  ) async {
    final medications = FakeMedicationRepository()
      ..todayResult = DosesLoaded([
        _dose(id: 'pending-1', scheduledAt: DateTime.utc(2026, 1, 1, 8)),
      ])
      ..confirmFailureCode = MedicationFailureCode.unavailable;

    await pumpFamilyCareApp(
      tester,
      careSpaceRepository: _careRepo(),
      medicationRepository: medications,
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await _openMedications(tester);
    await _openTodayTab(tester);

    await tester.tap(find.byKey(DoseCard.confirmButtonKey('pending-1')));
    await tester.pumpAndSettle();

    expect(medications.confirmCalls, 1);
    final card = find.byKey(DoseCard.cardKey('pending-1'));
    expect(
      tester
          .widget<StatusChip>(
            find.descendant(of: card, matching: find.byType(StatusChip)),
          )
          .status,
      AppStatus.pending,
    );
    expect(
      find.descendant(of: card, matching: find.text('Taken')),
      findsNothing,
    );
    expect(find.byKey(DoseCard.confirmErrorKey('pending-1')), findsOneWidget);
    expect(find.text('Check your connection and try again.'), findsOneWidget);
    expect(find.byKey(OfflineBanner.bannerKey), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(DoseCard.confirmButtonKey('pending-1')),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('Today shows a loading skeleton then the empty state', (
    tester,
  ) async {
    final gate = Completer<void>();
    final medications = FakeMedicationRepository()
      ..todayStreamGate = gate
      ..todayResult = const DosesLoaded([]);

    await pumpFamilyCareApp(
      tester,
      careSpaceRepository: _careRepo(),
      medicationRepository: medications,
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await tester.tap(find.byIcon(Icons.medication_outlined));
    await tester.pumpAndSettle();
    expect(find.byKey(MedicationsPage.pageKey), findsOneWidget);
    expect(find.byKey(MedicationsPage.todayTabKey), findsOneWidget);

    await _tapTab(tester, MedicationsPage.todayTabKey);

    expect(find.byType(LoadingSkeleton), findsWidgets);
    expect(find.text('No doses today'), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();

    expect(find.byType(LoadingSkeleton), findsNothing);
    expect(find.text('No doses today'), findsOneWidget);
    expect(
      find.text(
        'No doses are scheduled for today. You can add a medication to get started.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(MedicationsPage.addMedicationButtonKey), findsOneWidget);

    await tester.tap(find.byKey(MedicationsPage.addMedicationButtonKey));
    await tester.pumpAndSettle();
    expect(find.byKey(MedicationFormPage.pageKey), findsOneWidget);
    expect(
      find.text('Enter details exactly as written on the prescription.'),
      findsOneWidget,
    );
  });

  testWidgets('Today shows offline banner, error state, and retries', (
    tester,
  ) async {
    final medications = FakeMedicationRepository()
      ..todayResult = const DosesFailed(MedicationFailureCode.unavailable);

    await pumpFamilyCareApp(
      tester,
      careSpaceRepository: _careRepo(),
      medicationRepository: medications,
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await _openMedications(tester);
    await _openTodayTab(tester);

    expect(find.byKey(OfflineBanner.bannerKey), findsOneWidget);
    expect(
      find.text("Couldn't load doses. Check your connection and try again."),
      findsOneWidget,
    );

    medications.todayResult = DosesLoaded([
      _dose(id: 'pending-1', scheduledAt: DateTime.utc(2026, 1, 1, 8)),
    ]);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(medications.todayWatchCalls, 2);
    expect(find.byKey(DoseCard.cardKey('pending-1')), findsOneWidget);
    expect(find.byKey(OfflineBanner.bannerKey), findsNothing);
  });

  testWidgets(
    'History loads lazily, paginates, and refreshes after confirming a dose',
    (tester) async {
      final pendingInHistory = _dose(
        id: 'history-pending',
        scheduledAt: DateTime.utc(2025, 12, 31, 20),
        localDate: '2025-12-31',
      );
      final takenInHistory = _dose(
        id: 'history-taken',
        scheduledAt: DateTime.utc(2025, 12, 30, 8),
        localDate: '2025-12-30',
        status: DoseStatus.taken,
        confirmedByUid: 'caregiver-1',
        confirmedAt: DateTime.utc(2025, 12, 30, 8, 10),
      );
      final medications = FakeMedicationRepository()
        ..historyResultsByCall[1] = DosePageLoaded(
          doses: [pendingInHistory, takenInHistory],
          hasMore: true,
          nextPageToken: const FakeDosePageToken('page-2'),
        )
        ..historyResultsByCall[2] = DosePageLoaded(
          doses: [
            Dose(
              id: 'older-dose',
              medicationId: 'med-1',
              scheduleId: 'schedule-1',
              recipientId: 'test-recipient',
              medicationName: 'Paracetamol',
              prescribedDosage: '500 mg',
              caregiverUids: const ['caregiver-1'],
              scheduledAt: _olderDate,
              localDate: '2025-12-29',
              status: DoseStatus.unconfirmed,
            ),
          ],
          hasMore: false,
        )
        ..historyResultsByCall[3] = DosePageLoaded(
          doses: [
            pendingInHistory.copyWith(
              status: DoseStatus.taken,
              confirmedByUid: 'test-user',
              confirmedAt: DateTime.utc(2026, 1, 1, 10, 5),
            ),
          ],
          hasMore: false,
        );

      await pumpFamilyCareApp(
        tester,
        size: const Size(400, 1800),
        careSpaceRepository: _careRepo(),
        medicationRepository: medications,
        memberRepository: _memberRepo(),
        now: () => _now,
      );
      await _openMedications(tester);
      expect(medications.historyCalls, 0);

      await _tapTab(tester, MedicationsPage.historyTabKey);

      expect(medications.historyCalls, 1);
      expect(medications.lastHistoryPageSize, 20);
      expect(medications.lastHistoryTodayLocalDate, '2026-01-01');
      expect(medications.historyTokens, [null]);
      expect(find.byKey(DoseCard.cardKey('history-pending')), findsOneWidget);
      expect(find.byKey(DoseCard.cardKey('history-taken')), findsOneWidget);
      expect(find.textContaining('Confirmed by Omar'), findsOneWidget);

      await tester.tap(find.byKey(HistoryDosesTab.loadMoreButtonKey));
      await tester.pumpAndSettle();

      expect(medications.historyCalls, 2);
      expect(
        (medications.historyTokens[1] as FakeDosePageToken?)?.value,
        'page-2',
      );
      expect(find.byKey(DoseCard.cardKey('older-dose')), findsOneWidget);
      expect(find.byKey(HistoryDosesTab.loadMoreButtonKey), findsNothing);

      await tester.tap(
        find.byKey(DoseCard.confirmButtonKey('history-pending')),
      );
      await tester.pumpAndSettle();

      expect(medications.confirmedDoseIds, ['history-pending']);
      expect(medications.historyCalls, 3);
      final refreshedCard = find.byKey(DoseCard.cardKey('history-pending'));
      expect(
        tester
            .widget<StatusChip>(
              find.descendant(
                of: refreshedCard,
                matching: find.byType(StatusChip),
              ),
            )
            .status,
        AppStatus.taken,
      );
      expect(
        find.descendant(
          of: refreshedCard,
          matching: find.textContaining('Confirmed by Sara'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(DoseCard.confirmButtonKey('history-pending')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'History shows loading, empty, error, and keeps listeners alive',
    (tester) async {
      final historyPending = Completer<void>();
      final gate = Completer<void>();
      final medications = FakeMedicationRepository()
        ..todayStreamGate = gate
        ..todayResult = const DosesLoaded([])
        ..historyPending = historyPending
        ..historyResult = const DosePageLoaded(doses: [], hasMore: false);

      await pumpFamilyCareApp(
        tester,
        careSpaceRepository: _careRepo(),
        medicationRepository: medications,
        memberRepository: _memberRepo(),
        now: () => _now,
      );
      await _openMedications(tester);
      expect(medications.medicationsWatchCalls, 1);
      expect(medications.todayWatchCalls, 0);
      expect(medications.historyCalls, 0);

      await _tapTab(tester, MedicationsPage.todayTabKey);
      expect(find.byType(LoadingSkeleton), findsWidgets);
      expect(medications.todayWatchCalls, 1);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('No doses today'), findsOneWidget);

      await _tapTab(tester, MedicationsPage.historyTabKey);

      expect(find.byType(LoadingSkeleton), findsWidgets);
      expect(medications.historyCalls, 1);

      historyPending.complete();
      await tester.pumpAndSettle();

      expect(find.text('No past doses'), findsOneWidget);
      expect(
        find.text('Doses from earlier days will appear here.'),
        findsOneWidget,
      );

      await _tapTab(tester, MedicationsPage.allTabKey);
      await _tapTab(tester, MedicationsPage.todayTabKey);
      await _tapTab(tester, MedicationsPage.historyTabKey);

      expect(medications.medicationsWatchCalls, 1);
      expect(medications.todayWatchCalls, 1);
      expect(medications.historyCalls, 1);
    },
  );

  testWidgets('History error state retries and recovers', (tester) async {
    final failing = FakeMedicationRepository()
      ..historyResult = const DosePageFailed(MedicationFailureCode.unavailable);
    await pumpFamilyCareApp(
      tester,
      careSpaceRepository: _careRepo(),
      medicationRepository: failing,
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await _openMedications(tester);
    await _tapTab(tester, MedicationsPage.historyTabKey);

    expect(failing.historyCalls, 1);
    expect(find.byKey(OfflineBanner.bannerKey), findsOneWidget);
    expect(
      find.text("Couldn't load doses. Check your connection and try again."),
      findsOneWidget,
    );

    failing.historyResult = DosePageLoaded(
      doses: [
        _dose(
          id: 'history-1',
          scheduledAt: DateTime.utc(2025, 12, 31, 8),
          localDate: '2025-12-31',
        ),
      ],
      hasMore: false,
    );
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(failing.historyCalls, 2);
    expect(find.byKey(DoseCard.cardKey('history-1')), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('care recipient cannot open medication routes', (tester) async {
    await pumpFamilyCareApp(
      tester,
      membershipRepository: FakeSpaceMembershipRepository(
        membership: const SpaceMembership(
          spaceId: 'test-space',
          spaceName: 'Test Family',
          role: SpaceRole.careRecipient,
        ),
      ),
      careSpaceRepository: _careRepo(),
      medicationRepository: FakeMedicationRepository(),
      memberRepository: _memberRepo(),
      now: () => _now,
    );

    final context = tester.element(find.byType(Scaffold).first);
    final router = GoRouter.of(context);
    for (final location in [
      AppRoutes.medicationNew,
      AppRoutes.medicationDetailsPath('med-1'),
      AppRoutes.medicationEditPath('med-1'),
    ]) {
      router.go(location);
      await tester.pumpAndSettle();
      expect(find.byKey(MedicationsPage.pageKey), findsNothing);
      expect(find.byKey(MedicationFormPage.pageKey), findsNothing);
      expect(find.text("Dad's view"), findsWidgets);
    }
  });

  testWidgets('medications screen renders Arabic labels right-to-left', (
    tester,
  ) async {
    final medications = FakeMedicationRepository()
      ..todayResult = DosesLoaded([
        _dose(id: 'pending-1', scheduledAt: DateTime.utc(2026, 1, 1, 8)),
      ]);
    await pumpFamilyCareApp(
      tester,
      locale: const Locale('ar'),
      careSpaceRepository: _careRepo(),
      medicationRepository: medications,
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await tester.tap(find.byIcon(Icons.medication_outlined));
    await tester.pumpAndSettle();

    expect(
      Directionality.of(tester.element(find.byKey(MedicationsPage.pageKey))),
      TextDirection.rtl,
    );
    expect(find.text('كل الأدوية'), findsOneWidget);
    expect(find.text('جدول اليوم'), findsOneWidget);
    expect(find.text('السجل'), findsOneWidget);
    expect(find.text('إضافة دواء'), findsWidgets);
    expect(find.text('لا توجد أدوية بعد'), findsOneWidget);
    await _tapTab(tester, MedicationsPage.todayTabKey);
    expect(find.text('قيد الانتظار'), findsWidgets);
    expect(find.text('تأكيد'), findsOneWidget);
    expect(find.text('Times shown in UTC'), findsNothing);
    final l10n = AppLocalizations.of(
      tester.element(find.byKey(MedicationsPage.pageKey)),
    );
    expect(find.text(l10n.medicationsTimeZoneNote('UTC')), findsOneWidget);
  });
}

final DateTime _olderDate = DateTime.utc(2025, 12, 29, 8);
