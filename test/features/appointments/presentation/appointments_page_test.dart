import 'dart:async';

import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/widgets/app_status.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/core/widgets/offline_banner.dart';
import 'package:app_medicament/core/widgets/status_chip.dart';
import 'package:app_medicament/features/appointments/domain/entities/appointment.dart';
import 'package:app_medicament/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:app_medicament/features/appointments/presentation/pages/appointment_details_page.dart';
import 'package:app_medicament/features/appointments/presentation/pages/appointment_form_page.dart';
import 'package:app_medicament/features/appointments/presentation/pages/appointments_page.dart';
import 'package:app_medicament/features/appointments/presentation/widgets/appointment_card.dart';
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
import '../../../helpers/fake_space_membership_repository.dart';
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
    uid: 'recipient-1',
    role: SpaceRole.careRecipient,
    status: MemberStatus.active,
    displayName: 'Youssef',
  ),
];

Appointment _appointment({
  String id = 'appt-1',
  String title = 'Fictional visit',
  DateTime? startsAt,
  AppointmentStatus status = AppointmentStatus.scheduled,
  String? clinicianName = 'Dr. Fictional',
  String? location = 'Fictional Clinic',
  String? notes = 'Bring the fictional prescription list.',
  List<String> caregiverUids = const ['caregiver-1'],
  String? completedByUid,
  DateTime? completedAt,
}) {
  return Appointment(
    id: id,
    recipientId: 'test-recipient',
    title: title,
    startsAt: startsAt ?? DateTime.utc(2026, 1, 2, 9, 30),
    timeZone: 'UTC',
    caregiverUids: caregiverUids,
    status: status,
    createdByUid: 'test-user',
    clinicianName: clinicianName,
    location: location,
    notes: notes,
    completedByUid: completedByUid,
    completedAt: completedAt,
    createdAt: DateTime.utc(2025, 12, 20),
    updatedAt: DateTime.utc(2025, 12, 20),
  );
}

FakeMemberRepository _memberRepo() {
  return FakeMemberRepository()..result = const MembersLoaded(_members);
}

FakeCareSpaceRepository _careRepo() {
  return FakeCareSpaceRepository(recipient: _utcRecipient);
}

Future<void> _openAppointments(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.calendar_month_outlined));
  await tester.pumpAndSettle();
  expect(find.byKey(AppointmentsPage.pageKey), findsOneWidget);
}

Future<void> _tapTab(WidgetTester tester, Key key) async {
  final tab = find.byKey(key);
  await tester.ensureVisible(tab);
  await tester.pumpAndSettle();
  await tester.tap(tab);
  await tester.pumpAndSettle();
}

String _mediumDate(WidgetTester tester, DateTime local) {
  final context = tester.element(find.byType(Scaffold).last);
  return MaterialLocalizations.of(context).formatMediumDate(local);
}

String _time24(WidgetTester tester, DateTime local) {
  final context = tester.element(find.byType(Scaffold).last);
  return MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay(hour: local.hour, minute: local.minute),
    alwaysUse24HourFormat: true,
  );
}

String _dateTimeLabel(WidgetTester tester, DateTime local) {
  final context = tester.element(find.byType(Scaffold).last);
  final l10n = AppLocalizations.of(context);
  return l10n.appointmentDateTime(
    _mediumDate(tester, local),
    _time24(tester, local),
  );
}

StatusChip _cardStatusChip(WidgetTester tester, String appointmentId) {
  final card = find.byKey(AppointmentCard.cardKey(appointmentId));
  return tester.widget<StatusChip>(
    find.descendant(of: card, matching: find.byType(StatusChip)),
  );
}

void main() {
  testWidgets(
    'Upcoming and Past visits split appointments with clear statuses',
    (tester) async {
      final upcoming = _appointment(
        id: 'upcoming-1',
        title: 'Fictional cardiology visit',
        startsAt: DateTime.utc(2026, 1, 2, 9, 30),
        clinicianName: 'Dr. Fictional',
        location: 'Fictional Clinic',
      );
      final followUp = _appointment(
        id: 'upcoming-2',
        title: 'Fictional follow-up',
        startsAt: DateTime.utc(2026, 1, 4, 11),
        clinicianName: null,
        location: null,
        caregiverUids: const ['test-user'],
      );
      final pastScheduled = _appointment(
        id: 'past-scheduled',
        title: 'Fictional past-date visit',
        startsAt: DateTime.utc(2025, 12, 31, 8),
        status: AppointmentStatus.scheduled,
      );
      final completed = _appointment(
        id: 'past-completed',
        title: 'Fictional completed visit',
        startsAt: DateTime.utc(2026, 1, 5, 10),
        status: AppointmentStatus.completed,
        completedByUid: 'caregiver-1',
        completedAt: DateTime.utc(2026, 1, 5, 11),
      );
      final cancelled = _appointment(
        id: 'past-cancelled',
        title: 'Fictional cancelled visit',
        startsAt: DateTime.utc(2026, 1, 6, 12),
        status: AppointmentStatus.cancelled,
      );
      final appointments = FakeAppointmentRepository()
        ..appointmentsResult = AppointmentsLoaded([
          upcoming,
          followUp,
          pastScheduled,
          completed,
          cancelled,
        ]);

      await pumpFamilyCareApp(
        tester,
        size: const Size(400, 1800),
        careSpaceRepository: _careRepo(),
        appointmentRepository: appointments,
        memberRepository: _memberRepo(),
        now: () => _now,
      );
      await _openAppointments(tester);

      expect(appointments.watchAppointmentsCalls, 1);
      expect(appointments.lastWatchSpaceId, 'test-space');
      expect(find.text('Times shown in UTC'), findsOneWidget);
      expect(
        find.byKey(AppointmentsPage.addAppointmentButtonKey),
        findsOneWidget,
      );
      expect(find.byKey(AppointmentsPage.upcomingTabKey), findsOneWidget);
      expect(find.byKey(AppointmentsPage.pastTabKey), findsOneWidget);

      expect(find.byKey(AppointmentCard.cardKey('upcoming-1')), findsOneWidget);
      expect(find.byKey(AppointmentCard.cardKey('upcoming-2')), findsOneWidget);
      expect(
        find.byKey(AppointmentCard.cardKey('past-scheduled')),
        findsNothing,
      );
      expect(find.text('Fictional cardiology visit'), findsOneWidget);
      expect(find.text('Doctor: Dr. Fictional'), findsOneWidget);
      expect(find.text('Location: Fictional Clinic'), findsOneWidget);
      expect(find.text('Accompanying: Omar'), findsOneWidget);
      expect(
        find.text(_dateTimeLabel(tester, DateTime.utc(2026, 1, 2, 9, 30))),
        findsOneWidget,
      );
      expect(_cardStatusChip(tester, 'upcoming-1').status, AppStatus.scheduled);
      expect(_cardStatusChip(tester, 'upcoming-2').status, AppStatus.scheduled);
      final firstTop = tester
          .getTopLeft(find.byKey(AppointmentCard.cardKey('upcoming-1')))
          .dy;
      final secondTop = tester
          .getTopLeft(find.byKey(AppointmentCard.cardKey('upcoming-2')))
          .dy;
      expect(firstTop, lessThan(secondTop));

      await _tapTab(tester, AppointmentsPage.pastTabKey);

      expect(
        find.byKey(AppointmentCard.cardKey('past-scheduled')),
        findsOneWidget,
      );
      expect(
        find.byKey(AppointmentCard.cardKey('past-completed')),
        findsOneWidget,
      );
      expect(
        find.byKey(AppointmentCard.cardKey('past-cancelled')),
        findsOneWidget,
      );
      expect(find.byKey(AppointmentCard.cardKey('upcoming-1')), findsNothing);
      expect(find.text('Fictional past-date visit'), findsOneWidget);
      expect(
        _cardStatusChip(tester, 'past-scheduled').status,
        AppStatus.scheduled,
      );
      expect(
        _cardStatusChip(tester, 'past-completed').status,
        AppStatus.completed,
      );
      expect(
        _cardStatusChip(tester, 'past-cancelled').status,
        AppStatus.cancelled,
      );
      final cancelledTop = tester
          .getTopLeft(find.byKey(AppointmentCard.cardKey('past-cancelled')))
          .dy;
      final completedTop = tester
          .getTopLeft(find.byKey(AppointmentCard.cardKey('past-completed')))
          .dy;
      final scheduledTop = tester
          .getTopLeft(find.byKey(AppointmentCard.cardKey('past-scheduled')))
          .dy;
      expect(cancelledTop, lessThan(completedTop));
      expect(completedTop, lessThan(scheduledTop));
    },
  );

  testWidgets('appointment details show every field and open from the card', (
    tester,
  ) async {
    final appointment = _appointment(
      id: 'appt-details',
      title: 'Fictional cardiology visit',
      startsAt: DateTime.utc(2026, 1, 2, 9, 30),
      caregiverUids: const ['test-user', 'caregiver-1'],
    );
    final appointments = FakeAppointmentRepository()
      ..appointmentsResult = AppointmentsLoaded([appointment])
      ..appointmentResult = AppointmentLoaded(appointment);

    await pumpFamilyCareApp(
      tester,
      size: const Size(400, 1800),
      careSpaceRepository: _careRepo(),
      appointmentRepository: appointments,
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await _openAppointments(tester);

    await tester.tap(find.byKey(AppointmentCard.cardKey('appt-details')));
    await tester.pumpAndSettle();

    expect(find.byKey(AppointmentDetailsPage.pageKey), findsOneWidget);
    expect(appointments.watchAppointmentCalls, 1);
    expect(appointments.lastDetailSpaceId, 'test-space');
    expect(appointments.lastDetailAppointmentId, 'appt-details');
    expect(find.text('Appointment details'), findsOneWidget);
    expect(find.text('Fictional cardiology visit'), findsOneWidget);
    expect(
      find.text(_dateTimeLabel(tester, DateTime.utc(2026, 1, 2, 9, 30))),
      findsOneWidget,
    );
    expect(find.text('Date and time'), findsOneWidget);
    expect(find.text('Time zone'), findsOneWidget);
    expect(find.text('UTC'), findsOneWidget);
    expect(find.text('Doctor'), findsOneWidget);
    expect(find.text('Dr. Fictional'), findsOneWidget);
    expect(find.text('Location'), findsOneWidget);
    expect(find.text('Fictional Clinic'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Bring the fictional prescription list.'), findsOneWidget);
    expect(find.text('Accompanying caregivers'), findsOneWidget);
    expect(find.text('Sara'), findsOneWidget);
    expect(find.text('Omar'), findsOneWidget);
    expect(
      find.byKey(AppointmentDetailsPage.markDoneButtonKey),
      findsOneWidget,
    );
    expect(find.text('Mark appointment done'), findsOneWidget);
    expect(
      tester.widget<StatusChip>(find.byType(StatusChip)).status,
      AppStatus.scheduled,
    );
  });

  testWidgets('appointment list shows loading then both empty states', (
    tester,
  ) async {
    final gate = Completer<void>();
    final appointments = FakeAppointmentRepository()..appointmentsGate = gate;

    await pumpFamilyCareApp(
      tester,
      careSpaceRepository: _careRepo(),
      appointmentRepository: appointments,
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await tester.tap(find.byIcon(Icons.calendar_month_outlined));
    await tester.pump();
    await tester.pump();

    expect(find.byKey(AppointmentsPage.pageKey), findsOneWidget);
    expect(find.byType(LoadingSkeleton), findsWidgets);
    expect(find.text('No upcoming appointments'), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();

    expect(find.text('No upcoming appointments'), findsOneWidget);
    expect(
      find.text('Add an appointment so your family can plan together.'),
      findsOneWidget,
    );
    expect(find.text('No past visits yet'), findsNothing);

    await _tapTab(tester, AppointmentsPage.pastTabKey);

    expect(find.text('No past visits yet'), findsOneWidget);
    expect(
      find.text(
        'Completed visits and appointments that have passed will appear here.',
      ),
      findsOneWidget,
    );
    expect(find.text('No upcoming appointments'), findsNothing);
  });

  testWidgets('appointment list error is offline-aware and retries', (
    tester,
  ) async {
    final appointments = FakeAppointmentRepository()
      ..appointmentsResult = const AppointmentsFailed(
        AppointmentFailureCode.unavailable,
      );

    await pumpFamilyCareApp(
      tester,
      careSpaceRepository: _careRepo(),
      appointmentRepository: appointments,
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await _openAppointments(tester);

    expect(appointments.watchAppointmentsCalls, 1);
    expect(find.byKey(OfflineBanner.bannerKey), findsOneWidget);
    expect(
      find.text(
        "Couldn't load appointments. Check your connection and try again.",
      ),
      findsOneWidget,
    );

    appointments.appointmentsResult = AppointmentsLoaded([
      _appointment(id: 'recovered', title: 'Fictional recovered visit'),
    ]);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(appointments.watchAppointmentsCalls, 2);
    expect(find.text('Fictional recovered visit'), findsOneWidget);
    expect(find.byKey(OfflineBanner.bannerKey), findsNothing);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets(
    'appointment list shows offline banner when members are offline',
    (tester) async {
      final members = FakeMemberRepository()
        ..result = const MembersFailed(MemberFailureCode.unavailable);
      final appointments = FakeAppointmentRepository()
        ..appointmentsResult = AppointmentsLoaded([
          _appointment(id: 'offline-1', title: 'Fictional visit'),
        ]);

      await pumpFamilyCareApp(
        tester,
        size: const Size(400, 1200),
        careSpaceRepository: _careRepo(),
        appointmentRepository: appointments,
        memberRepository: members,
        now: () => _now,
      );
      await _openAppointments(tester);

      expect(find.byKey(OfflineBanner.bannerKey), findsOneWidget);
      expect(find.text('Fictional visit'), findsOneWidget);
      expect(find.text('Accompanying: Family member'), findsOneWidget);
    },
  );

  testWidgets(
    'marking an appointment done guards double taps and reflects saved status',
    (tester) async {
      final scheduled = _appointment(
        id: 'appt-done',
        title: 'Fictional visit to complete',
        startsAt: DateTime.utc(2026, 1, 2, 9, 30),
      );
      final pending = Completer<void>();
      final appointments = FakeAppointmentRepository()
        ..appointmentsResult = AppointmentsLoaded([scheduled])
        ..appointmentResult = AppointmentLoaded(scheduled)
        ..markCompletedPending = pending;

      await pumpFamilyCareApp(
        tester,
        size: const Size(400, 1800),
        careSpaceRepository: _careRepo(),
        appointmentRepository: appointments,
        memberRepository: _memberRepo(),
        now: () => _now,
      );
      await _openAppointments(tester);
      await tester.tap(find.byKey(AppointmentCard.cardKey('appt-done')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(AppointmentDetailsPage.markDoneButtonKey));
      await tester.pump();

      expect(appointments.markCompletedCalls, 1);
      expect(appointments.markCompletedRequests, [
        (
          spaceId: 'test-space',
          appointmentId: 'appt-done',
          actorUid: 'test-user',
        ),
      ]);
      expect(find.text('Marking done...'), findsOneWidget);
      expect(find.text('Mark appointment done'), findsNothing);

      await tester.tap(
        find.byKey(AppointmentDetailsPage.markDoneButtonKey),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(appointments.markCompletedCalls, 1);

      final completedAt = DateTime.utc(2026, 1, 2, 10, 15);
      pending.complete();
      await tester.pumpAndSettle();

      expect(find.text('Appointment marked done.'), findsOneWidget);
      expect(
        find.byKey(AppointmentDetailsPage.markDoneButtonKey),
        findsNothing,
      );
      expect(
        tester.widget<StatusChip>(find.byType(StatusChip)).status,
        AppStatus.scheduled,
      );

      appointments.emitAppointment(
        AppointmentLoaded(
          scheduled.copyWith(
            status: AppointmentStatus.completed,
            completedByUid: 'test-user',
            completedAt: completedAt,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<StatusChip>(find.byType(StatusChip)).status,
        AppStatus.completed,
      );
      final l10n = AppLocalizations.of(
        tester.element(find.byKey(AppointmentDetailsPage.pageKey)),
      );
      expect(
        find.text(
          l10n.appointmentCompletedBy(
            'Sara',
            l10n.appointmentDateTime(
              _mediumDate(tester, completedAt),
              _time24(tester, completedAt),
            ),
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(AppointmentDetailsPage.markDoneButtonKey),
        findsNothing,
      );
    },
  );

  testWidgets('mark done failure is shown and can be retried', (tester) async {
    final scheduled = _appointment(id: 'appt-fail', title: 'Fictional visit');
    final appointments = FakeAppointmentRepository()
      ..appointmentsResult = AppointmentsLoaded([scheduled])
      ..appointmentResult = AppointmentLoaded(scheduled)
      ..markCompletedFailureCode = AppointmentFailureCode.unavailable;

    await pumpFamilyCareApp(
      tester,
      size: const Size(400, 1800),
      careSpaceRepository: _careRepo(),
      appointmentRepository: appointments,
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await _openAppointments(tester);
    await tester.tap(find.byKey(AppointmentCard.cardKey('appt-fail')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppointmentDetailsPage.markDoneButtonKey));
    await tester.pumpAndSettle();

    expect(appointments.markCompletedCalls, 1);
    expect(find.byKey(OfflineBanner.bannerKey), findsOneWidget);
    expect(find.text('Check your connection and try again.'), findsOneWidget);
    expect(
      tester.widget<StatusChip>(find.byType(StatusChip)).status,
      AppStatus.scheduled,
    );
    expect(
      find.byKey(AppointmentDetailsPage.markDoneButtonKey),
      findsOneWidget,
    );

    appointments.markCompletedFailureCode = null;
    await tester.tap(find.byKey(AppointmentDetailsPage.markDoneButtonKey));
    await tester.pumpAndSettle();

    expect(appointments.markCompletedCalls, 2);
    expect(find.text('Appointment marked done.'), findsOneWidget);
  });

  testWidgets('appointment details show not found and load error states', (
    tester,
  ) async {
    final appointments = FakeAppointmentRepository()
      ..appointmentsResult = AppointmentsLoaded([
        _appointment(id: 'missing', title: 'Fictional visit'),
      ]);

    await pumpFamilyCareApp(
      tester,
      careSpaceRepository: _careRepo(),
      appointmentRepository: appointments,
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    router.go(AppRoutes.appointmentDetailsPath('missing'));
    await tester.pumpAndSettle();

    expect(
      find.text('This appointment is no longer available.'),
      findsOneWidget,
    );
    expect(find.byKey(AppointmentDetailsPage.markDoneButtonKey), findsNothing);

    appointments.appointmentResult = const AppointmentFailed(
      AppointmentFailureCode.permissionDenied,
    );
    router.go(AppRoutes.appointmentDetailsPath('denied'));
    await tester.pumpAndSettle();

    expect(
      find.text("Couldn't load this appointment. Try again."),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('care recipient cannot open appointment routes', (tester) async {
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
      appointmentRepository: FakeAppointmentRepository(),
      memberRepository: _memberRepo(),
      now: () => _now,
    );

    final context = tester.element(find.byType(Scaffold).first);
    final router = GoRouter.of(context);
    for (final location in [
      '/appointments',
      AppRoutes.appointmentNew,
      AppRoutes.appointmentDetailsPath('appt-1'),
    ]) {
      router.go(location);
      await tester.pumpAndSettle();
      expect(find.byKey(AppointmentsPage.pageKey), findsNothing);
      expect(find.byKey(AppointmentFormPage.pageKey), findsNothing);
      expect(find.byKey(AppointmentDetailsPage.pageKey), findsNothing);
      expect(find.text("Dad's view"), findsWidgets);
    }
  });

  testWidgets('appointments screen renders Arabic labels right-to-left', (
    tester,
  ) async {
    await pumpFamilyCareApp(
      tester,
      locale: const Locale('ar'),
      careSpaceRepository: _careRepo(),
      appointmentRepository: FakeAppointmentRepository(),
      memberRepository: _memberRepo(),
      now: () => _now,
    );
    await tester.tap(find.byIcon(Icons.calendar_month_outlined));
    await tester.pumpAndSettle();

    expect(
      Directionality.of(tester.element(find.byKey(AppointmentsPage.pageKey))),
      TextDirection.rtl,
    );
    expect(find.text('القادمة'), findsOneWidget);
    expect(find.text('الزيارات السابقة'), findsOneWidget);
    expect(find.text('إضافة موعد'), findsWidgets);
    expect(find.text('Times shown in UTC'), findsNothing);
    final l10n = AppLocalizations.of(
      tester.element(find.byKey(AppointmentsPage.pageKey)),
    );
    expect(find.text(l10n.appointmentsTimeZoneNote('UTC')), findsOneWidget);
    expect(find.text('لا توجد مواعيد قادمة'), findsOneWidget);

    await _tapTab(tester, AppointmentsPage.pastTabKey);
    expect(find.text('لا توجد زيارات سابقة بعد'), findsOneWidget);
  });
}
