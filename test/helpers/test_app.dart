import 'package:app_medicament/app.dart';
import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme.dart';
import 'package:app_medicament/core/time/clock_providers.dart';
import 'package:app_medicament/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:app_medicament/features/appointments/presentation/providers/appointment_providers.dart';
import 'package:app_medicament/features/auth/domain/entities/auth_user.dart';
import 'package:app_medicament/features/auth/domain/repositories/auth_repository.dart';
import 'package:app_medicament/features/care_space/domain/entities/care_recipient.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/care_space_repository.dart';
import 'package:app_medicament/features/care_space/domain/repositories/family_task_repository.dart';
import 'package:app_medicament/features/care_space/domain/repositories/invitation_repository.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:app_medicament/features/care_space/domain/repositories/space_membership_repository.dart';
import 'package:app_medicament/features/care_space/presentation/providers/family_task_providers.dart';
import 'package:app_medicament/features/documents/domain/repositories/document_file_picker.dart';
import 'package:app_medicament/features/documents/domain/repositories/health_document_platform.dart';
import 'package:app_medicament/features/documents/domain/repositories/health_record_repository.dart';
import 'package:app_medicament/features/medications/domain/repositories/medication_repository.dart';
import 'package:app_medicament/features/medications/presentation/providers/medication_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_appointment_repository.dart';
import 'fake_auth_repository.dart';
import 'fake_care_space_repository.dart';
import 'fake_family_task_repository.dart';
import 'fake_health_record_repository.dart';
import 'fake_invitation_repository.dart';
import 'fake_medication_repository.dart';
import 'fake_member_repository.dart';
import 'fake_space_membership_repository.dart';

const Size narrowSize = Size(400, 800);
const Size wideSize = Size(1200, 900);

const AuthUser testAuthUser = AuthUser(
  uid: 'test-user',
  email: 'test.user@example.test',
  fullName: 'Test User',
  emailVerified: true,
);

const SpaceMembership testSpaceMembership = SpaceMembership(
  spaceId: 'test-space',
  spaceName: 'Test Family',
  role: SpaceRole.admin,
);

const CareRecipient testCareRecipient = CareRecipient(
  id: 'test-recipient',
  fullName: 'Youssef Bennani',
  relationshipLabel: 'Dad',
);

Future<void> pumpFamilyCareApp(
  WidgetTester tester, {
  Locale? locale,
  Size size = narrowSize,
  AuthRepository? authRepository,
  SpaceMembershipRepository? membershipRepository,
  CareSpaceRepository? careSpaceRepository,
  InvitationRepository? invitationRepository,
  MemberRepository? memberRepository,
  FamilyTaskRepository? familyTaskRepository,
  MedicationRepository? medicationRepository,
  AppointmentRepository? appointmentRepository,
  HealthRecordRepository? healthRecordRepository,
  DocumentFilePicker? documentFilePicker,
  HealthDocumentPlatform? healthDocumentPlatform,
  DateTime Function()? now,
  MedicationTimePicker? timePicker,
  TaskDatePicker? taskDatePicker,
  AppointmentDatePicker? appointmentDatePicker,
  AppointmentTimePicker? appointmentTimePicker,
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final auth = authRepository ?? FakeAuthRepository(currentUser: testAuthUser);
  final membership =
      membershipRepository ??
      FakeSpaceMembershipRepository(membership: testSpaceMembership);
  final careSpace =
      careSpaceRepository ??
      FakeCareSpaceRepository(recipient: testCareRecipient);
  final invitations = invitationRepository ?? FakeInvitationRepository();
  final members = memberRepository ?? FakeMemberRepository();
  final tasks = familyTaskRepository ?? FakeFamilyTaskRepository();
  final medications = medicationRepository ?? FakeMedicationRepository();
  final appointments = appointmentRepository ?? FakeAppointmentRepository();
  final healthRecords =
      healthRecordRepository ?? FakeHealthRecordRepository();
  final filePicker = documentFilePicker ?? FakeDocumentFilePicker();
  final documentPlatform =
      healthDocumentPlatform ?? FakeHealthDocumentPlatform();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        spaceMembershipRepositoryProvider.overrideWithValue(membership),
        careSpaceRepositoryProvider.overrideWithValue(careSpace),
        invitationRepositoryProvider.overrideWithValue(invitations),
        memberRepositoryProvider.overrideWithValue(members),
        familyTaskRepositoryProvider.overrideWithValue(tasks),
        medicationRepositoryProvider.overrideWithValue(medications),
        appointmentRepositoryProvider.overrideWithValue(appointments),
        healthRecordRepositoryProvider.overrideWithValue(healthRecords),
        documentFilePickerProvider.overrideWithValue(filePicker),
        healthDocumentPlatformProvider.overrideWithValue(documentPlatform),
        currentInstantProvider.overrideWithValue(now ?? DateTime.now),
        if (timePicker != null)
          medicationTimePickerProvider.overrideWithValue(timePicker),
        if (taskDatePicker != null)
          taskDatePickerProvider.overrideWithValue(taskDatePicker),
        if (appointmentDatePicker != null)
          appointmentDatePickerProvider.overrideWithValue(
            appointmentDatePicker,
          ),
        if (appointmentTimePicker != null)
          appointmentTimePickerProvider.overrideWithValue(
            appointmentTimePicker,
          ),
      ],
      child: FamilyCareApp(locale: locale),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

Future<void> pumpLocalizedWidget(
  WidgetTester tester,
  Widget child, {
  Locale? locale,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
  await tester.pumpAndSettle();
}
