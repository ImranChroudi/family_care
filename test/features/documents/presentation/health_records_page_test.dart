import 'dart:async';

import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/core/widgets/offline_banner.dart';
import 'package:app_medicament/features/appointments/domain/entities/appointment.dart';
import 'package:app_medicament/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:app_medicament/features/appointments/presentation/pages/appointment_details_page.dart';
import 'package:app_medicament/features/care_space/domain/entities/care_recipient.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_member.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:app_medicament/features/documents/domain/entities/health_record.dart';
import 'package:app_medicament/features/documents/domain/entities/health_record_file.dart';
import 'package:app_medicament/features/documents/domain/repositories/health_record_repository.dart';
import 'package:app_medicament/features/documents/presentation/pages/health_records_page.dart';
import 'package:app_medicament/features/documents/presentation/widgets/health_record_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_appointment_repository.dart';
import '../../../helpers/fake_care_space_repository.dart';
import '../../../helpers/fake_health_record_repository.dart';
import '../../../helpers/fake_member_repository.dart';
import '../../../helpers/test_app.dart';

const CareRecipient _recipient = CareRecipient(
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
];

HealthRecord _record({
  required String id,
  required String title,
  required HealthRecordCategory category,
  String? appointmentId = 'appt-1',
}) {
  return HealthRecord(
    id: id,
    recipientId: 'test-recipient',
    appointmentId: appointmentId,
    title: title,
    category: category,
    createdByUid: 'test-user',
    files: [
      HealthRecordFile(
        fileId: id,
        storagePath: 'spaces/test-space/files/$id',
        originalName: '$id.pdf',
        contentType: HealthDocumentContentTypes.pdf,
        sizeBytes: 128,
        uploadedByUid: 'test-user',
        uploadedAt: DateTime.utc(2026, 1, 2, 11, 0),
      ),
    ],
    recordDate: DateTime.utc(2026, 1, 2),
    createdAt: DateTime.utc(2026, 1, 2, 11, 0),
  );
}

Future<void> _openHealthRecordsFromSidebar(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.folder_shared_outlined));
  await tester.pumpAndSettle();
  expect(find.byKey(HealthRecordsPage.pageKey), findsOneWidget);
}

void main() {
  group('HealthRecordsPage', () {
    testWidgets('shows loading skeleton before stream emits', (tester) async {
      final gate = Completer<void>();
      final healthRecords = FakeHealthRecordRepository()..recordsGate = gate;

      await pumpFamilyCareApp(
        tester,
        size: wideSize,
        healthRecordRepository: healthRecords,
      );
      await tester.tap(find.byIcon(Icons.folder_shared_outlined));
      await tester.pump();

      expect(find.byKey(HealthRecordsPage.pageKey), findsOneWidget);
      expect(find.byType(LoadingSkeleton), findsWidgets);

      gate.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('shows privacy note, zero category counts, and empty state', (
      tester,
    ) async {
      await pumpFamilyCareApp(
        tester,
        size: wideSize,
        healthRecordRepository: FakeHealthRecordRepository(),
      );
      await _openHealthRecordsFromSidebar(tester);

      expect(find.byKey(HealthRecordsPage.privacyCardKey), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
      expect(find.text('No health records yet'), findsOneWidget);
      expect(
        find.byKey(
          HealthRecordsPage.categoryCardKey(HealthRecordCategory.prescription),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(
          HealthRecordsPage.categoryCardKey(HealthRecordCategory.doctorNote),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(
          HealthRecordsPage.categoryCardKey(
            HealthRecordCategory.medicalHistory,
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(
          HealthRecordsPage.categoryCardKey(HealthRecordCategory.other),
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows error state with offline banner and retries', (
      tester,
    ) async {
      final healthRecords = FakeHealthRecordRepository()
        ..recordsResult = const HealthRecordsFailed(
          HealthRecordFailureCode.unavailable,
        );

      await pumpFamilyCareApp(
        tester,
        size: wideSize,
        healthRecordRepository: healthRecords,
      );
      await _openHealthRecordsFromSidebar(tester);

      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(
        find.text(
          'Couldn\'t load health records. Check your connection and try again.',
        ),
        findsOneWidget,
      );

      healthRecords.recordsResult = const HealthRecordsLoaded(<HealthRecord>[]);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('No health records yet'), findsOneWidget);
    });

    testWidgets(
      'groups records by category, filters on category tap, and opens appointment details',
      (tester) async {
        final healthRecords = FakeHealthRecordRepository()
          ..recordsResult = HealthRecordsLoaded([
            _record(
              id: 'rec-rx',
              title: 'Prescription sheet',
              category: HealthRecordCategory.prescription,
              appointmentId: 'appt-1',
            ),
            _record(
              id: 'rec-note',
              title: 'Cardiology summary',
              category: HealthRecordCategory.doctorNote,
              appointmentId: 'appt-2',
            ),
          ]);
        final appointments = FakeAppointmentRepository()
          ..appointmentResult = AppointmentLoaded(
            Appointment(
              id: 'appt-1',
              recipientId: 'test-recipient',
              title: 'Cardiology visit',
              startsAt: DateTime.utc(2026, 1, 2, 9, 30),
              timeZone: 'UTC',
              caregiverUids: const ['test-user'],
              status: AppointmentStatus.completed,
              createdByUid: 'test-user',
              completedByUid: 'test-user',
              completedAt: DateTime.utc(2026, 1, 2, 11, 0),
            ),
          );

        await pumpFamilyCareApp(
          tester,
          size: wideSize,
          careSpaceRepository: FakeCareSpaceRepository(recipient: _recipient),
          memberRepository: FakeMemberRepository()
            ..result = const MembersLoaded(_members),
          appointmentRepository: appointments,
          healthRecordRepository: healthRecords,
        );
        await _openHealthRecordsFromSidebar(tester);

        expect(find.byKey(HealthRecordTile.tileKey('rec-rx')), findsOneWidget);
        expect(
          find.byKey(HealthRecordTile.tileKey('rec-note')),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(
            HealthRecordsPage.categoryCardKey(
              HealthRecordCategory.prescription,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(HealthRecordTile.tileKey('rec-rx')), findsOneWidget);
        expect(find.byKey(HealthRecordTile.tileKey('rec-note')), findsNothing);

        await tester.tap(find.byKey(HealthRecordTile.tileKey('rec-rx')));
        await tester.pumpAndSettle();

        expect(find.byKey(AppointmentDetailsPage.pageKey), findsOneWidget);
        expect(appointments.lastDetailAppointmentId, 'appt-1');
      },
    );

    testWidgets('renders cleanly in Arabic RTL at 200% text scale', (
      tester,
    ) async {
      final healthRecords = FakeHealthRecordRepository()
        ..recordsResult = HealthRecordsLoaded([
          _record(
            id: 'rec-1',
            title: 'تقرير الزيارة',
            category: HealthRecordCategory.doctorNote,
          ),
        ]);

      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await pumpFamilyCareApp(
        tester,
        locale: const Locale('ar'),
        size: wideSize,
        healthRecordRepository: healthRecords,
      );
      await _openHealthRecordsFromSidebar(tester);

      expect(find.byKey(HealthRecordsPage.privacyCardKey), findsOneWidget);
      expect(find.byKey(HealthRecordTile.tileKey('rec-1')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

