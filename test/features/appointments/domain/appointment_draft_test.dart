import 'package:app_medicament/core/time/recipient_time.dart';
import 'package:app_medicament/features/appointments/domain/entities/appointment.dart';
import 'package:app_medicament/features/appointments/domain/value_objects/appointment_draft.dart';
import 'package:flutter_test/flutter_test.dart';

Appointment _appointment({
  AppointmentStatus status = AppointmentStatus.scheduled,
  DateTime? startsAt,
}) {
  return Appointment(
    id: 'appt-1',
    recipientId: 'rec-1',
    title: 'Fictional visit',
    startsAt: startsAt ?? DateTime.utc(2026, 1, 3, 9, 30),
    timeZone: 'UTC',
    caregiverUids: const ['u-1'],
    status: status,
    createdByUid: 'u-1',
  );
}

void main() {
  group('AppointmentRules', () {
    test('validates title presence and length', () {
      expect(
        AppointmentRules.validateTitle(null),
        AppointmentTextError.required,
      );
      expect(
        AppointmentRules.validateTitle('   '),
        AppointmentTextError.required,
      );
      expect(AppointmentRules.validateTitle('a' * 120), isNull);
      expect(
        AppointmentRules.validateTitle('a' * 121),
        AppointmentTextError.tooLong,
      );
    });

    test('validates optional lengths and normalizes blanks to null', () {
      expect(
        AppointmentRules.validateOptional(
          'a' * 200,
          maxLength: AppointmentRules.maxLocationLength,
        ),
        isNull,
      );
      expect(
        AppointmentRules.validateOptional(
          'a' * 201,
          maxLength: AppointmentRules.maxLocationLength,
        ),
        AppointmentTextError.tooLong,
      );
      expect(AppointmentRules.normalizeOptional('  note  '), 'note');
      expect(AppointmentRules.normalizeOptional('   '), isNull);
      expect(AppointmentRules.normalizeOptional(null), isNull);
    });

    test('requires one to five unique caregivers', () {
      expect(
        AppointmentRules.validateCaregivers(const []),
        AppointmentCaregiverError.required,
      );
      expect(AppointmentRules.validateCaregivers(const ['u-1']), isNull);
      expect(
        AppointmentRules.validateCaregivers(const [
          'u-1',
          'u-2',
          'u-3',
          'u-4',
          'u-5',
        ]),
        isNull,
      );
      expect(
        AppointmentRules.validateCaregivers(const [
          'u-1',
          'u-2',
          'u-3',
          'u-4',
          'u-5',
          'u-6',
        ]),
        AppointmentCaregiverError.limit,
      );
    });
  });

  group('Appointment.isUpcomingAt', () {
    final now = DateTime.utc(2026, 1, 3, 10);

    test('only scheduled future appointments are upcoming', () {
      expect(
        _appointment(startsAt: DateTime.utc(2026, 1, 3, 10)).isUpcomingAt(now),
        isTrue,
      );
      expect(
        _appointment(startsAt: DateTime.utc(2026, 1, 3, 9)).isUpcomingAt(now),
        isFalse,
      );
      expect(
        _appointment(
          status: AppointmentStatus.completed,
          startsAt: DateTime.utc(2026, 1, 4),
        ).isUpcomingAt(now),
        isFalse,
      );
      expect(
        _appointment(
          status: AppointmentStatus.cancelled,
          startsAt: DateTime.utc(2026, 1, 4),
        ).isUpcomingAt(now),
        isFalse,
      );
    });

    test('a past scheduled appointment stays scheduled, not completed', () {
      final past = _appointment(startsAt: DateTime.utc(2026, 1, 2, 9));
      expect(past.isUpcomingAt(now), isFalse);
      expect(past.status, AppointmentStatus.scheduled);
      expect(past.isCompleted, isFalse);
    });
  });

  group('recipientLocalDateTimeToUtc', () {
    test('converts a local wall clock time in the recipient time zone', () {
      final utc = recipientLocalDateTimeToUtc(
        localDate: DateTime(2026, 1, 3),
        hour: 9,
        minute: 30,
        timeZone: 'UTC',
      );
      expect(utc, DateTime.utc(2026, 1, 3, 9, 30));

      final casablanca = recipientLocalDateTimeToUtc(
        localDate: DateTime(2026, 1, 3),
        hour: 9,
        minute: 30,
        timeZone: 'Africa/Casablanca',
      );
      final local = recipientLocalTime(casablanca, 'Africa/Casablanca');
      expect(local.year, 2026);
      expect(local.month, 1);
      expect(local.day, 3);
      expect(local.hour, 9);
      expect(local.minute, 30);
    });
  });
}
