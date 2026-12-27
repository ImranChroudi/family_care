import 'dart:async';

import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/time/recipient_time.dart';
import 'package:app_medicament/core/widgets/offline_banner.dart';
import 'package:app_medicament/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:app_medicament/features/appointments/presentation/pages/appointment_form_page.dart';
import 'package:app_medicament/features/appointments/presentation/pages/appointments_page.dart';
import 'package:app_medicament/features/appointments/presentation/providers/appointment_providers.dart';
import 'package:app_medicament/features/appointments/presentation/widgets/appointment_form.dart';
import 'package:app_medicament/features/care_space/domain/entities/care_recipient.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_member.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_appointment_repository.dart';
import '../../../helpers/fake_care_space_repository.dart';
import '../../../helpers/fake_member_repository.dart';
import '../../../helpers/test_app.dart';

final DateTime _now = DateTime.utc(2026, 1, 1, 10);

const CareRecipient _utcRecipient = CareRecipient(
  id: 'test-recipient',
  fullName: 'Youssef Bennani',
  relationshipLabel: 'Dad',
  timeZone: 'UTC',
);

const CareRecipient _casablancaRecipient = CareRecipient(
  id: 'test-recipient',
  fullName: 'Youssef Bennani',
  relationshipLabel: 'Dad',
  timeZone: 'Africa/Casablanca',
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

FakeCareSpaceRepository _careRepo([CareRecipient recipient = _utcRecipient]) {
  return FakeCareSpaceRepository(recipient: recipient);
}

FakeMemberRepository _memberRepo([List<SpaceMember> members = _members]) {
  return FakeMemberRepository()..result = MembersLoaded(members);
}

Finder _textField(Key key) {
  return find.descendant(
    of: find.byKey(key),
    matching: find.byType(EditableText),
  );
}

String _formatDate(WidgetTester tester, DateTime date) {
  final context = tester.element(find.byType(Scaffold).last);
  return MaterialLocalizations.of(context).formatMediumDate(date);
}

String _formatTime(WidgetTester tester, TimeOfDay time) {
  final context = tester.element(find.byType(Scaffold).last);
  return MaterialLocalizations.of(context)
      .formatTimeOfDay(time, alwaysUse24HourFormat: true);
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pump();
}

Future<void> _openForm(
  WidgetTester tester, {
  FakeAppointmentRepository? appointments,
  FakeCareSpaceRepository? careSpace,
  FakeMemberRepository? members,
  AppointmentDatePicker? datePicker,
  AppointmentTimePicker? timePicker,
}) async {
  await pumpFamilyCareApp(
    tester,
    size: const Size(400, 2600),
    careSpaceRepository: careSpace ?? _careRepo(),
    appointmentRepository: appointments ?? FakeAppointmentRepository(),
    memberRepository: members ?? _memberRepo(),
    now: () => _now,
    appointmentDatePicker: datePicker,
    appointmentTimePicker: timePicker,
  );
  await tester.tap(find.byIcon(Icons.calendar_month_outlined));
  await tester.pumpAndSettle();
  await _tapVisible(
    tester,
    find.byKey(AppointmentsPage.addAppointmentButtonKey),
  );
  await tester.pumpAndSettle();
  expect(find.byKey(AppointmentFormPage.pageKey), findsOneWidget);
}

void main() {
  testWidgets(
    'add form validates, saves trimmed fields, and blocks double submit',
    (tester) async {
      final createPending = Completer<void>();
      final appointments = FakeAppointmentRepository()
        ..createPending = createPending;
      final pickedDate = DateTime(2026, 1, 3);
      const pickedTime = TimeOfDay(hour: 21, minute: 5);
      DateTime? datePickerInitial;
      TimeOfDay? timePickerInitial;

      await _openForm(
        tester,
        appointments: appointments,
        datePicker: (context, initialDate) async {
          datePickerInitial = initialDate;
          return pickedDate;
        },
        timePicker: (context, initialTime) async {
          timePickerInitial = initialTime;
          return pickedTime;
        },
      );

      expect(find.text('Add appointment'), findsOneWidget);
      expect(find.text('Times shown in UTC'), findsOneWidget);
      expect(find.text('Choose date'), findsOneWidget);
      expect(find.text('Choose time'), findsOneWidget);
      expect(
        find.byKey(AppointmentForm.caregiverTileKey('test-user')),
        findsOneWidget,
      );
      expect(
        find.byKey(AppointmentForm.caregiverTileKey('caregiver-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(AppointmentForm.caregiverTileKey('removed-user')),
        findsNothing,
      );
      expect(
        find.byKey(AppointmentForm.caregiverTileKey('suspended-user')),
        findsNothing,
      );
      expect(
        find.byKey(AppointmentForm.caregiverTileKey('recipient-user')),
        findsNothing,
      );

      await _tapVisible(tester, find.byKey(AppointmentForm.saveButtonKey));
      await tester.pumpAndSettle();

      expect(appointments.createCalls, 0);
      expect(find.text('Enter an appointment name.'), findsOneWidget);
      expect(find.text('Choose a date.'), findsOneWidget);
      expect(find.text('Choose a time.'), findsOneWidget);
      expect(
        find.text('Choose at least one accompanying caregiver.'),
        findsOneWidget,
      );

      await tester.enterText(
        _textField(AppointmentForm.titleFieldKey),
        '  Fictional cardiology visit  ',
      );
      await tester.enterText(
        _textField(AppointmentForm.doctorFieldKey),
        '  Dr. Fictional  ',
      );
      await tester.enterText(
        _textField(AppointmentForm.locationFieldKey),
        '  Fictional Clinic  ',
      );
      await tester.enterText(
        _textField(AppointmentForm.notesFieldKey),
        '  Bring the fictional prescription list.  ',
      );
      await _tapVisible(tester, find.byKey(AppointmentForm.datePickerKey));
      await tester.pumpAndSettle();
      expect(datePickerInitial, DateTime(2026, 1, 1));
      expect(find.text(_formatDate(tester, pickedDate)), findsOneWidget);
      await _tapVisible(tester, find.byKey(AppointmentForm.timePickerKey));
      await tester.pumpAndSettle();
      expect(timePickerInitial, const TimeOfDay(hour: 9, minute: 0));
      expect(find.text(_formatTime(tester, pickedTime)), findsOneWidget);
      expect(find.text('21:05'), findsOneWidget);

      await _tapVisible(
        tester,
        find.byKey(AppointmentForm.caregiverTileKey('test-user')),
      );
      await _tapVisible(
        tester,
        find.byKey(AppointmentForm.caregiverTileKey('caregiver-1')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Choose a date.'), findsNothing);
      expect(find.text('Choose a time.'), findsNothing);
      expect(
        find.text('Choose at least one accompanying caregiver.'),
        findsNothing,
      );

      await _tapVisible(tester, find.byKey(AppointmentForm.saveButtonKey));
      await tester.pump();

      expect(appointments.createCalls, 1);
      expect(appointments.lastCreateSpaceId, 'test-space');
      expect(appointments.lastCreateCreatedByUid, 'test-user');
      expect(find.text('Saving...'), findsOneWidget);
      expect(find.text('Save appointment'), findsNothing);

      await tester.tap(
        find.byKey(AppointmentForm.saveButtonKey),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(appointments.createCalls, 1);

      createPending.complete();
      await tester.pumpAndSettle();

      final draft = appointments.lastCreateDraft;
      expect(draft, isNotNull);
      expect(draft!.recipientId, 'test-recipient');
      expect(draft.title, 'Fictional cardiology visit');
      expect(draft.clinicianName, 'Dr. Fictional');
      expect(draft.location, 'Fictional Clinic');
      expect(draft.notes, 'Bring the fictional prescription list.');
      expect(draft.startsAt, DateTime.utc(2026, 1, 3, 21, 5));
      expect(draft.timeZone, 'UTC');
      expect(draft.caregiverUids.toSet(), {'test-user', 'caregiver-1'});

      expect(find.byKey(AppointmentFormPage.pageKey), findsNothing);
      expect(find.byKey(AppointmentsPage.pageKey), findsOneWidget);
      expect(find.text('Appointment added.'), findsOneWidget);
    },
  );

  testWidgets(
    'add form stores the recipient time zone and converts local time',
    (tester) async {
      final appointments = FakeAppointmentRepository();
      const pickedTime = TimeOfDay(hour: 9, minute: 30);

      await _openForm(
        tester,
        appointments: appointments,
        careSpace: _careRepo(_casablancaRecipient),
        datePicker: (context, initialDate) async => DateTime(2026, 1, 3),
        timePicker: (context, initialTime) async => pickedTime,
      );

      expect(find.text('Times shown in Africa/Casablanca'), findsOneWidget);
      await tester.enterText(
        _textField(AppointmentForm.titleFieldKey),
        'Fictional visit',
      );
      await _tapVisible(tester, find.byKey(AppointmentForm.datePickerKey));
      await _tapVisible(tester, find.byKey(AppointmentForm.timePickerKey));
      await _tapVisible(
        tester,
        find.byKey(AppointmentForm.caregiverTileKey('test-user')),
      );
      await tester.pumpAndSettle();
      await _tapVisible(tester, find.byKey(AppointmentForm.saveButtonKey));
      await tester.pumpAndSettle();

      final draft = appointments.lastCreateDraft;
      expect(draft, isNotNull);
      expect(draft!.timeZone, 'Africa/Casablanca');
      expect(draft.startsAt, DateTime.utc(2026, 1, 3, 8, 30));
      final local = recipientLocalTime(draft.startsAt, draft.timeZone);
      expect(local.year, 2026);
      expect(local.month, 1);
      expect(local.day, 3);
      expect(local.hour, 9);
      expect(local.minute, 30);
      expect(draft.clinicianName, isNull);
      expect(draft.location, isNull);
      expect(draft.notes, isNull);
    },
  );

  testWidgets('add form rejects overly long optional fields', (tester) async {
    final appointments = FakeAppointmentRepository();
    await _openForm(tester, appointments: appointments);

    await tester.enterText(
      _textField(AppointmentForm.titleFieldKey),
      'a' * 121,
    );
    await tester.enterText(
      _textField(AppointmentForm.doctorFieldKey),
      'b' * 121,
    );
    await tester.enterText(
      _textField(AppointmentForm.locationFieldKey),
      'c' * 201,
    );
    await tester.enterText(
      _textField(AppointmentForm.notesFieldKey),
      'd' * 1001,
    );
    await _tapVisible(tester, find.byKey(AppointmentForm.saveButtonKey));
    await tester.pumpAndSettle();

    expect(appointments.createCalls, 0);
    expect(
      find.text('Appointment name must be 120 characters or fewer.'),
      findsOneWidget,
    );
    expect(
      find.text("Doctor's name must be 120 characters or fewer."),
      findsOneWidget,
    );
    expect(
      find.text('Location must be 200 characters or fewer.'),
      findsOneWidget,
    );
    expect(
      find.text('Notes must be 1000 characters or fewer.'),
      findsOneWidget,
    );
  });

  testWidgets('add form ask before discarding unsaved changes', (tester) async {
    final appointments = FakeAppointmentRepository();
    await _openForm(tester, appointments: appointments);

    await tester.enterText(
      _textField(AppointmentForm.titleFieldKey),
      'Fictional unsaved visit',
    );
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byKey(AppointmentForm.discardDialogKey), findsOneWidget);
    expect(find.text('Discard changes?'), findsOneWidget);

    await tester.tap(find.byKey(AppointmentForm.keepEditingKey));
    await tester.pumpAndSettle();

    expect(find.byKey(AppointmentForm.discardDialogKey), findsNothing);
    expect(find.byKey(AppointmentFormPage.pageKey), findsOneWidget);
    expect(
      tester
          .widget<EditableText>(_textField(AppointmentForm.titleFieldKey))
          .controller
          .text,
      'Fictional unsaved visit',
    );
    expect(appointments.createCalls, 0);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppointmentForm.discardConfirmKey));
    await tester.pumpAndSettle();

    expect(find.byKey(AppointmentFormPage.pageKey), findsNothing);
    expect(find.byKey(AppointmentsPage.pageKey), findsOneWidget);
    expect(appointments.createCalls, 0);
  });

  testWidgets('add form shows create failure and retries successfully', (
    tester,
  ) async {
    final appointments = FakeAppointmentRepository()
      ..createFailureCode = AppointmentFailureCode.unavailable;

    await _openForm(
      tester,
      appointments: appointments,
      datePicker: (context, initialDate) async => DateTime(2026, 1, 3),
      timePicker: (context, initialTime) async =>
          const TimeOfDay(hour: 9, minute: 30),
    );

    await tester.enterText(
      _textField(AppointmentForm.titleFieldKey),
      'Fictional visit',
    );
    await _tapVisible(tester, find.byKey(AppointmentForm.datePickerKey));
    await _tapVisible(tester, find.byKey(AppointmentForm.timePickerKey));
    await _tapVisible(
      tester,
      find.byKey(AppointmentForm.caregiverTileKey('test-user')),
    );
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(AppointmentForm.saveButtonKey));
    await tester.pumpAndSettle();

    expect(appointments.createCalls, 1);
    expect(find.byKey(AppointmentFormPage.pageKey), findsOneWidget);
    expect(find.byKey(OfflineBanner.bannerKey), findsOneWidget);
    expect(find.text('Check your connection and try again.'), findsOneWidget);

    appointments.createFailureCode = null;
    await _tapVisible(tester, find.byKey(AppointmentForm.saveButtonKey));
    await tester.pumpAndSettle();

    expect(appointments.createCalls, 2);
    expect(find.byKey(AppointmentFormPage.pageKey), findsNothing);
    expect(find.text('Appointment added.'), findsOneWidget);
  });

  testWidgets('add form limits accompanying caregivers to five', (
    tester,
  ) async {
    const members = [
      SpaceMember(
        uid: 'member-1',
        role: SpaceRole.admin,
        status: MemberStatus.active,
        displayName: 'Member One',
      ),
      SpaceMember(
        uid: 'member-2',
        role: SpaceRole.caregiver,
        status: MemberStatus.active,
        displayName: 'Member Two',
      ),
      SpaceMember(
        uid: 'member-3',
        role: SpaceRole.caregiver,
        status: MemberStatus.active,
        displayName: 'Member Three',
      ),
      SpaceMember(
        uid: 'member-4',
        role: SpaceRole.caregiver,
        status: MemberStatus.active,
        displayName: 'Member Four',
      ),
      SpaceMember(
        uid: 'member-5',
        role: SpaceRole.caregiver,
        status: MemberStatus.active,
        displayName: 'Member Five',
      ),
      SpaceMember(
        uid: 'member-6',
        role: SpaceRole.caregiver,
        status: MemberStatus.active,
        displayName: 'Member Six',
      ),
    ];
    await _openForm(tester, members: _memberRepo(members));

    for (var index = 1; index <= 5; index++) {
      await _tapVisible(
        tester,
        find.byKey(AppointmentForm.caregiverTileKey('member-$index')),
      );
    }
    await tester.pumpAndSettle();

    final sixth = tester.widget<CheckboxListTile>(
      find.byKey(AppointmentForm.caregiverTileKey('member-6')),
    );
    expect(sixth.value, isFalse);
    expect(sixth.onChanged, isNull);

    await tester.tap(
      find.byKey(AppointmentForm.caregiverTileKey('member-6')),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(
      tester
          .widget<CheckboxListTile>(
            find.byKey(AppointmentForm.caregiverTileKey('member-6')),
          )
          .value,
      isFalse,
    );
  });

  testWidgets('add form shows caregiver load error and retries', (
    tester,
  ) async {
    final members = FakeMemberRepository()
      ..result = const MembersFailed(MemberFailureCode.unavailable);
    await _openForm(tester, members: members);

    expect(
      find.text("Couldn't load family members. Try again."),
      findsOneWidget,
    );
    expect(find.byKey(AppointmentForm.caregiversRetryKey), findsOneWidget);

    members.result = const MembersLoaded(_members);
    await _tapVisible(tester, find.byKey(AppointmentForm.caregiversRetryKey));
    await tester.pumpAndSettle();

    expect(members.fetchCalls, 2);
    expect(
      find.byKey(AppointmentForm.caregiverTileKey('test-user')),
      findsOneWidget,
    );
  });

  testWidgets('admin can open the add appointment form route', (tester) async {
    await pumpFamilyCareApp(
      tester,
      careSpaceRepository: _careRepo(),
      appointmentRepository: FakeAppointmentRepository(),
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    router.push(AppRoutes.appointmentNew);
    await tester.pumpAndSettle();
    expect(find.byKey(AppointmentFormPage.pageKey), findsOneWidget);
    expect(find.text('Add appointment'), findsOneWidget);
  });

  testWidgets('add form labels are localized in Arabic', (tester) async {
    await pumpFamilyCareApp(
      tester,
      locale: const Locale('ar'),
      size: const Size(400, 2600),
      careSpaceRepository: _careRepo(_casablancaRecipient),
      appointmentRepository: FakeAppointmentRepository(),
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    router.push(AppRoutes.appointmentNew);
    await tester.pumpAndSettle();

    expect(
      Directionality.of(
        tester.element(find.byKey(AppointmentFormPage.pageKey)),
      ),
      TextDirection.rtl,
    );
    expect(find.text('إضافة موعد'), findsOneWidget);
    expect(find.text('اسم الموعد'), findsOneWidget);
    expect(find.text('الطبيب (اختياري)'), findsOneWidget);
    expect(find.text('المكان (اختياري)'), findsOneWidget);
    expect(find.text('ملاحظات (اختياري)'), findsOneWidget);
    expect(find.text('حفظ الموعد'), findsOneWidget);
    expect(
      find.text(
        AppLocalizations.of(
          tester.element(find.byKey(AppointmentFormPage.pageKey)),
        ).appointmentsTimeZoneNote('Africa/Casablanca'),
      ),
      findsOneWidget,
    );
  });
}
