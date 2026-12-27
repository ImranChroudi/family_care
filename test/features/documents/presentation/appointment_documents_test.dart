import 'dart:async';
import 'dart:typed_data';

import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/widgets/app_text_field.dart';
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
import 'package:app_medicament/features/documents/domain/repositories/document_file_picker.dart';
import 'package:app_medicament/features/documents/domain/repositories/health_record_repository.dart';
import 'package:app_medicament/features/documents/domain/value_objects/health_record_draft.dart';
import 'package:app_medicament/features/documents/presentation/widgets/appointment_documents_section.dart';
import 'package:app_medicament/features/documents/presentation/widgets/document_image_preview_dialog.dart';
import 'package:app_medicament/features/documents/presentation/widgets/document_upload_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_appointment_repository.dart';
import '../../../helpers/fake_care_space_repository.dart';
import '../../../helpers/fake_health_record_repository.dart';
import '../../../helpers/fake_member_repository.dart';
import '../../../helpers/test_app.dart';

final Uint8List _validPngBytes = Uint8List.fromList(const [
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0A,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
]);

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

Appointment _appointment({required AppointmentStatus status}) {
  return Appointment(
    id: 'appt-1',
    recipientId: 'test-recipient',
    title: 'Cardiology visit',
    startsAt: DateTime.utc(2026, 1, 2, 9, 30),
    timeZone: 'UTC',
    caregiverUids: const ['test-user'],
    status: status,
    createdByUid: 'test-user',
    completedByUid: status == AppointmentStatus.completed ? 'test-user' : null,
    completedAt: status == AppointmentStatus.completed
        ? DateTime.utc(2026, 1, 2, 11, 0)
        : null,
  );
}

HealthRecord _record({
  String id = 'rec-1',
  String title = 'Visit report',
  HealthRecordCategory category = HealthRecordCategory.doctorNote,
  String originalName = 'report.pdf',
  String contentType = HealthDocumentContentTypes.pdf,
}) {
  return HealthRecord(
    id: id,
    recipientId: 'test-recipient',
    appointmentId: 'appt-1',
    title: title,
    category: category,
    createdByUid: 'test-user',
    files: [
      HealthRecordFile(
        fileId: id,
        storagePath: 'spaces/test-space/files/$id',
        originalName: originalName,
        contentType: contentType,
        sizeBytes: 64,
        uploadedByUid: 'test-user',
        uploadedAt: DateTime.utc(2026, 1, 2, 11, 5),
      ),
    ],
    createdAt: DateTime.utc(2026, 1, 2, 11, 5),
  );
}

Future<void> _openAppointmentDetails(WidgetTester tester) async {
  final context = tester.element(find.byType(Scaffold).first);
  GoRouter.of(context).push(AppRoutes.appointmentDetailsPath('appt-1'));
  await tester.pumpAndSettle();
  expect(find.byKey(AppointmentDetailsPage.pageKey), findsOneWidget);
}

void main() {
  group('Appointment documents section', () {
    testWidgets('is hidden while appointment is scheduled', (tester) async {
      final appointments = FakeAppointmentRepository()
        ..appointmentResult = AppointmentLoaded(
          _appointment(status: AppointmentStatus.scheduled),
        );
      final members = FakeMemberRepository()
        ..result = const MembersLoaded(_members);

      await pumpFamilyCareApp(
        tester,
        careSpaceRepository: FakeCareSpaceRepository(recipient: _recipient),
        memberRepository: members,
        appointmentRepository: appointments,
      );
      await _openAppointmentDetails(tester);

      expect(find.byKey(AppointmentDocumentsSection.sectionKey), findsNothing);
    });

    testWidgets(
      'uploads a document on a completed appointment with Other as default category',
      (tester) async {
        final appointments = FakeAppointmentRepository()
          ..appointmentResult = AppointmentLoaded(
            _appointment(status: AppointmentStatus.completed),
          );
        final members = FakeMemberRepository()
          ..result = const MembersLoaded(_members);
        final healthRecords = FakeHealthRecordRepository();
        final picker = FakeDocumentFilePicker()
          ..result = DocumentPicked(
            PickedHealthDocument(
              originalName: 'prescription_scan.pdf',
              contentType: HealthDocumentContentTypes.pdf,
              bytes: Uint8List.fromList(const [0x25, 0x50, 0x44, 0x46]),
            ),
          );

        await pumpFamilyCareApp(
          tester,
          careSpaceRepository: FakeCareSpaceRepository(recipient: _recipient),
          memberRepository: members,
          appointmentRepository: appointments,
          healthRecordRepository: healthRecords,
          documentFilePicker: picker,
        );
        await _openAppointmentDetails(tester);

        expect(
          find.byKey(AppointmentDocumentsSection.sectionKey),
          findsOneWidget,
        );
        expect(find.textContaining('No documents yet'), findsOneWidget);

        final addButton = find.byKey(
          AppointmentDocumentsSection.addDocumentButtonKey,
        );
        await tester.ensureVisible(addButton);
        await tester.tap(addButton);
        await tester.pumpAndSettle();

        expect(find.byKey(DocumentUploadDialog.dialogKey), findsOneWidget);
        final titleField = tester.widget<AppTextField>(
          find.byKey(DocumentUploadDialog.titleFieldKey),
        );
        expect(titleField.controller.text, 'prescription_scan.pdf');
        final otherChip = tester.widget<ChoiceChip>(
          find.byKey(
            DocumentUploadDialog.categoryChipKey(HealthRecordCategory.other),
          ),
        );
        expect(otherChip.selected, isTrue);

        await tester.enterText(
          find.byKey(DocumentUploadDialog.titleFieldKey),
          'Morning prescription',
        );
        await tester.tap(
          find.byKey(
            DocumentUploadDialog.categoryChipKey(
              HealthRecordCategory.prescription,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(DocumentUploadDialog.submitButtonKey));
        await tester.pumpAndSettle();

        expect(healthRecords.createCalls, 1);
        expect(healthRecords.lastCreateDraft?.title, 'Morning prescription');
        expect(
          healthRecords.lastCreateDraft?.category,
          HealthRecordCategory.prescription,
        );
        expect(healthRecords.lastCreateDraft?.appointmentId, 'appt-1');
        expect(find.byKey(DocumentUploadDialog.dialogKey), findsNothing);
        expect(find.text('Document uploaded.'), findsOneWidget);
      },
    );

    testWidgets('guards double tap while uploading', (tester) async {
      final pending = Completer<void>();
      final appointments = FakeAppointmentRepository()
        ..appointmentResult = AppointmentLoaded(
          _appointment(status: AppointmentStatus.completed),
        );
      final healthRecords = FakeHealthRecordRepository()
        ..createPending = pending;
      final picker = FakeDocumentFilePicker()
        ..result = DocumentPicked(
          PickedHealthDocument(
            originalName: 'note.pdf',
            contentType: HealthDocumentContentTypes.pdf,
            bytes: Uint8List.fromList(const [0x25, 0x50, 0x44, 0x46]),
          ),
        );

      await pumpFamilyCareApp(
        tester,
        careSpaceRepository: FakeCareSpaceRepository(recipient: _recipient),
        memberRepository: FakeMemberRepository()
          ..result = const MembersLoaded(_members),
        appointmentRepository: appointments,
        healthRecordRepository: healthRecords,
        documentFilePicker: picker,
      );
      await _openAppointmentDetails(tester);

      final addButton = find.byKey(
        AppointmentDocumentsSection.addDocumentButtonKey,
      );
      await tester.ensureVisible(addButton);
      await tester.tap(addButton);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(DocumentUploadDialog.submitButtonKey));
      await tester.pump();
      await tester.tap(
        find.byKey(DocumentUploadDialog.submitButtonKey),
        warnIfMissed: false,
      );
      await tester.pump();

      expect(healthRecords.createCalls, 1);

      pending.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(DocumentUploadDialog.dialogKey), findsNothing);
    });

    testWidgets(
      'views image from bytes in memory and opens/saves PDF via platform',
      (tester) async {
        final imageRecord = _record(
          id: 'img-1',
          title: 'Prescription photo',
          originalName: 'scan.png',
          contentType: HealthDocumentContentTypes.png,
        );
        final pdfRecord = _record(
          id: 'pdf-1',
          title: 'Doctor summary',
          originalName: 'summary.pdf',
          contentType: HealthDocumentContentTypes.pdf,
        );
        final appointments = FakeAppointmentRepository()
          ..appointmentResult = AppointmentLoaded(
            _appointment(status: AppointmentStatus.completed),
          );
        final healthRecords = FakeHealthRecordRepository()
          ..recordsResult = HealthRecordsLoaded([imageRecord, pdfRecord])
          ..readResult = HealthFileReadLoaded(_validPngBytes);
        final platform = FakeHealthDocumentPlatform();

        await pumpFamilyCareApp(
          tester,
          careSpaceRepository: FakeCareSpaceRepository(recipient: _recipient),
          memberRepository: FakeMemberRepository()
            ..result = const MembersLoaded(_members),
          appointmentRepository: appointments,
          healthRecordRepository: healthRecords,
          healthDocumentPlatform: platform,
        );
        await _openAppointmentDetails(tester);

        final viewImage = find.byKey(
          AppointmentDocumentsSection.viewButtonKey('img-1'),
        );
        await tester.ensureVisible(viewImage);
        await tester.tap(viewImage);
        await tester.pumpAndSettle();

        expect(
          find.byKey(DocumentImagePreviewDialog.dialogKey),
          findsOneWidget,
        );
        expect(platform.openCalls, 0);
        await tester.tap(find.byKey(DocumentImagePreviewDialog.closeButtonKey));
        await tester.pumpAndSettle();

        final viewPdf = find.byKey(
          AppointmentDocumentsSection.viewButtonKey('pdf-1'),
        );
        await tester.ensureVisible(viewPdf);
        await tester.tap(viewPdf);
        await tester.pumpAndSettle();

        expect(platform.openCalls, 1);
        expect(platform.lastOpenedName, 'summary.pdf');

        final downloadPdf = find.byKey(
          AppointmentDocumentsSection.downloadButtonKey('pdf-1'),
        );
        await tester.ensureVisible(downloadPdf);
        await tester.tap(downloadPdf);
        await tester.pumpAndSettle();

        expect(platform.saveCalls, 1);
        expect(platform.lastSavedName, 'summary.pdf');
        expect(find.text('Document saved.'), findsOneWidget);
      },
    );

    testWidgets('asks confirmation before removing a document', (tester) async {
      final pdfRecord = _record(id: 'pdf-1', title: 'Doctor summary');
      final appointments = FakeAppointmentRepository()
        ..appointmentResult = AppointmentLoaded(
          _appointment(status: AppointmentStatus.completed),
        );
      final healthRecords = FakeHealthRecordRepository()
        ..recordsResult = HealthRecordsLoaded([pdfRecord]);

      await pumpFamilyCareApp(
        tester,
        careSpaceRepository: FakeCareSpaceRepository(recipient: _recipient),
        memberRepository: FakeMemberRepository()
          ..result = const MembersLoaded(_members),
        appointmentRepository: appointments,
        healthRecordRepository: healthRecords,
      );
      await _openAppointmentDetails(tester);

      final removeButton = find.byKey(
        AppointmentDocumentsSection.removeButtonKey('pdf-1'),
      );
      await tester.ensureVisible(removeButton);
      await tester.tap(removeButton);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(AppointmentDocumentsSection.removeCancelKey));
      await tester.pumpAndSettle();
      expect(healthRecords.deleteCalls, 0);

      await tester.tap(removeButton);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(AppointmentDocumentsSection.removeConfirmKey),
      );
      await tester.pumpAndSettle();

      expect(healthRecords.deleteCalls, 1);
      expect(healthRecords.lastDeletedRecord?.id, 'pdf-1');
      expect(find.text('Document removed.'), findsOneWidget);
    });

    testWidgets(
      'shows offline banner when loading documents fails as unavailable',
      (tester) async {
        final appointments = FakeAppointmentRepository()
          ..appointmentResult = AppointmentLoaded(
            _appointment(status: AppointmentStatus.completed),
          );
        final healthRecords = FakeHealthRecordRepository()
          ..recordsResult = const HealthRecordsFailed(
            HealthRecordFailureCode.unavailable,
          );

        await pumpFamilyCareApp(
          tester,
          careSpaceRepository: FakeCareSpaceRepository(recipient: _recipient),
          memberRepository: FakeMemberRepository()
            ..result = const MembersLoaded(_members),
          appointmentRepository: appointments,
          healthRecordRepository: healthRecords,
        );
        await _openAppointmentDetails(tester);

        expect(find.byType(OfflineBanner), findsOneWidget);
        expect(
          find.text(
            'Couldn\'t load documents. Check your connection and try again.',
          ),
          findsOneWidget,
        );
      },
    );
  });
}
