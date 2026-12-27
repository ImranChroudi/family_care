import 'package:app_medicament/features/appointments/data/firebase_appointment_repository.dart';
import 'package:app_medicament/features/appointments/domain/entities/appointment.dart';
import 'package:app_medicament/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:app_medicament/features/appointments/domain/value_objects/appointment_draft.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

Stream<List<AppointmentDocument>> _emptyWatch(String spaceId) =>
    Stream.value(const <AppointmentDocument>[]);
Stream<AppointmentDocument?> _emptyWatchDetail(
  String spaceId,
  String appointmentId,
) => Stream.value(null);
Future<String> _unusedCreate(
  String spaceId,
  Map<String, Object?> payload,
) async => 'appt-1';
Future<void> _unusedUpdate(
  String spaceId,
  String appointmentId,
  Map<String, Object?> payload,
) async {}

FirebaseAppointmentRepository _repository({
  WatchAppointmentsHandler? watch,
  WatchAppointmentHandler? watchDetail,
  CreateAppointmentHandler? create,
  UpdateAppointmentHandler? update,
}) {
  return FirebaseAppointmentRepository.withHandlers(
    watch ?? _emptyWatch,
    watchDetail ?? _emptyWatchDetail,
    create ?? _unusedCreate,
    update ?? _unusedUpdate,
  );
}

AppointmentDocument _appointmentDocument({
  String id = 'appt-1',
  Map<String, Object?> overrides = const {},
}) {
  return (
    id: id,
    data: {
      'recipientId': 'rec-1',
      'title': 'Fictional visit',
      'startsAt': Timestamp.fromDate(DateTime.utc(2026, 1, 3, 9, 30)),
      'timeZone': 'Africa/Casablanca',
      'caregiverUids': ['u-admin', 'u-caregiver'],
      'status': 'scheduled',
      'createdByUid': 'u-admin',
      'createdAt': Timestamp.fromDate(DateTime.utc(2026, 1, 1, 10)),
      'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 1, 2, 10)),
      ...overrides,
    },
  );
}

void main() {
  group('watchAppointments', () {
    test(
      'parses documents, trims text, and sorts by startsAt then id',
      () async {
        final repository = _repository(
          watch: (spaceId) => Stream.value([
            _appointmentDocument(
              id: 'late',
              overrides: {
                'title': '  Late visit  ',
                'startsAt': Timestamp.fromDate(DateTime.utc(2026, 1, 4, 9)),
              },
            ),
            _appointmentDocument(
              id: 'b-same-time',
              overrides: {
                'startsAt': Timestamp.fromDate(DateTime.utc(2026, 1, 3, 9)),
              },
            ),
            _appointmentDocument(
              id: 'a-same-time',
              overrides: {
                'title': '  Full visit  ',
                'startsAt': Timestamp.fromDate(DateTime.utc(2026, 1, 3, 9)),
                'clinicianName': '  Dr. Fictional  ',
                'location': '  Fictional Clinic  ',
                'notes': '  Fictional note  ',
                'status': 'completed',
                'completedByUid': 'u-caregiver',
                'completedAt': Timestamp.fromDate(DateTime.utc(2026, 1, 3, 11)),
              },
            ),
          ]),
        );

        final result = await repository
            .watchAppointments(spaceId: 'space-1')
            .first;

        expect(result, isA<AppointmentsLoaded>());
        final appointments = (result as AppointmentsLoaded).appointments;
        expect(appointments.map((appointment) => appointment.id), [
          'a-same-time',
          'b-same-time',
          'late',
        ]);
        final full = appointments.first;
        expect(full.title, 'Full visit');
        expect(full.clinicianName, 'Dr. Fictional');
        expect(full.location, 'Fictional Clinic');
        expect(full.notes, 'Fictional note');
        expect(full.status, AppointmentStatus.completed);
        expect(full.isCompleted, isTrue);
        expect(full.completedByUid, 'u-caregiver');
        expect(full.completedAt, DateTime.utc(2026, 1, 3, 11));
        expect(full.startsAt, DateTime.utc(2026, 1, 3, 9));
        expect(full.timeZone, 'Africa/Casablanca');
        expect(full.caregiverUids, ['u-admin', 'u-caregiver']);
        expect(full.createdByUid, 'u-admin');
        expect(full.createdAt, DateTime.utc(2026, 1, 1, 10));
        expect(full.updatedAt, DateTime.utc(2026, 1, 2, 10));
        final minimal = appointments[1];
        expect(minimal.title, 'Fictional visit');
        expect(minimal.clinicianName, isNull);
        expect(minimal.location, isNull);
        expect(minimal.notes, isNull);
      },
    );

    test('rejects malformed appointment documents as invalid data', () async {
      final invalidOverrides = <Map<String, Object?>>[
        {'title': ''},
        {'title': '   '},
        {'title': 'a' * 121},
        {'title': 42},
        {'recipientId': ''},
        {'recipientId': 5},
        {'startsAt': null},
        {'startsAt': '2026-01-03'},
        {'timeZone': ''},
        {'timeZone': 'a' * 65},
        {'timeZone': 7},
        {'caregiverUids': null},
        {'caregiverUids': 'u-admin'},
        {'caregiverUids': <Object?>[]},
        {
          'caregiverUids': [''],
        },
        {
          'caregiverUids': [7],
        },
        {
          'caregiverUids': ['u-1', 'u-2', 'u-3', 'u-4', 'u-5', 'u-6'],
        },
        {
          'caregiverUids': ['u-admin', 'u-admin'],
        },
        {'status': 'pending'},
        {'status': null},
        {'createdByUid': ''},
        {'clinicianName': 12},
        {'clinicianName': ' '},
        {'clinicianName': 'a' * 121},
        {'location': 12},
        {'location': 'a' * 201},
        {'notes': true},
        {'notes': 'a' * 1001},
        {'completedByUid': 7},
        {'completedByUid': ''},
        {'completedAt': 'yesterday'},
        {'createdAt': 'yesterday'},
        {'updatedAt': 42},
      ];
      for (final overrides in invalidOverrides) {
        final repository = _repository(
          watch: (spaceId) =>
              Stream.value([_appointmentDocument(overrides: overrides)]),
        );
        final result = await repository
            .watchAppointments(spaceId: 'space-1')
            .first;
        expect(
          result,
          isA<AppointmentsFailed>().having(
            (failed) => failed.code,
            'code',
            AppointmentFailureCode.invalidData,
          ),
          reason: overrides.toString(),
        );
      }
    });

    test('maps stream Firestore errors to friendly codes', () async {
      final cases = {
        'permission-denied': AppointmentFailureCode.permissionDenied,
        'unauthenticated': AppointmentFailureCode.unauthenticated,
        'invalid-argument': AppointmentFailureCode.invalidInput,
        'not-found': AppointmentFailureCode.notFound,
        'unavailable': AppointmentFailureCode.unavailable,
        'deadline-exceeded': AppointmentFailureCode.unavailable,
        'internal': AppointmentFailureCode.unknown,
      };
      for (final entry in cases.entries) {
        final repository = _repository(
          watch: (spaceId) => Stream.error(
            FirebaseException(plugin: 'cloud_firestore', code: entry.key),
          ),
        );
        final result = await repository
            .watchAppointments(spaceId: 'space-1')
            .first;
        expect(
          result,
          isA<AppointmentsFailed>().having(
            (failed) => failed.code,
            'code',
            entry.value,
          ),
          reason: entry.key,
        );
      }
    });
  });

  group('watchAppointment', () {
    test('yields loaded appointment for an existing document', () async {
      final repository = _repository(
        watchDetail: (spaceId, appointmentId) =>
            Stream.value(_appointmentDocument(id: appointmentId)),
      );

      final result = await repository
          .watchAppointment(spaceId: 'space-1', appointmentId: 'appt-1')
          .first;

      expect(result, isA<AppointmentLoaded>());
      final appointment = (result as AppointmentLoaded).appointment;
      expect(appointment, isNotNull);
      expect(appointment?.id, 'appt-1');
    });

    test('yields null when the appointment does not exist', () async {
      final repository = _repository();
      final result = await repository
          .watchAppointment(spaceId: 'space-1', appointmentId: 'missing')
          .first;
      expect(result, isA<AppointmentLoaded>());
      expect((result as AppointmentLoaded).appointment, isNull);
    });

    test('yields invalid data and maps Firestore errors', () async {
      final invalid = _repository(
        watchDetail: (spaceId, appointmentId) => Stream.value(
          _appointmentDocument(overrides: {'status': 'unknown'}),
        ),
      );
      expect(
        await invalid.watchAppointment(spaceId: 's', appointmentId: 'a').first,
        isA<AppointmentFailed>().having(
          (failed) => failed.code,
          'code',
          AppointmentFailureCode.invalidData,
        ),
      );

      final denied = _repository(
        watchDetail: (spaceId, appointmentId) => Stream.error(
          FirebaseException(
            plugin: 'cloud_firestore',
            code: 'permission-denied',
          ),
        ),
      );
      expect(
        await denied.watchAppointment(spaceId: 's', appointmentId: 'a').first,
        isA<AppointmentFailed>().having(
          (failed) => failed.code,
          'code',
          AppointmentFailureCode.permissionDenied,
        ),
      );
    });
  });

  group('createAppointment', () {
    test('writes strict scheduled payload with server timestamps', () async {
      String? requestedSpace;
      Map<String, Object?>? payload;
      final repository = _repository(
        create: (spaceId, data) async {
          requestedSpace = spaceId;
          payload = data;
          return 'new-appointment';
        },
      );
      final startsAt = DateTime.utc(2026, 1, 3, 8, 30);

      final result = await repository.createAppointment(
        spaceId: 'space-1',
        createdByUid: 'u-admin',
        draft: AppointmentDraft(
          recipientId: 'rec-1',
          title: '  Fictional cardiology visit  ',
          clinicianName: '  Dr. Fictional  ',
          location: '  Fictional Clinic  ',
          notes: '  Bring prescription list  ',
          startsAt: startsAt,
          timeZone: 'Africa/Casablanca',
          caregiverUids: const ['u-admin', 'u-caregiver'],
        ),
      );

      expect(requestedSpace, 'space-1');
      expect(result, isA<AppointmentMutationSuccess>());
      expect(payload!.keys.toSet(), {
        'recipientId',
        'title',
        'clinicianName',
        'location',
        'notes',
        'startsAt',
        'timeZone',
        'caregiverUids',
        'status',
        'createdByUid',
        'createdAt',
        'updatedAt',
      });
      expect(payload!['recipientId'], 'rec-1');
      expect(payload!['title'], 'Fictional cardiology visit');
      expect(payload!['clinicianName'], 'Dr. Fictional');
      expect(payload!['location'], 'Fictional Clinic');
      expect(payload!['notes'], 'Bring prescription list');
      expect(payload!['startsAt'], Timestamp.fromDate(startsAt));
      expect(payload!['timeZone'], 'Africa/Casablanca');
      expect(payload!['caregiverUids'], ['u-admin', 'u-caregiver']);
      expect(payload!['status'], 'scheduled');
      expect(payload!['createdByUid'], 'u-admin');
      expect(payload!['createdAt'], isA<FieldValue>());
      expect(payload!['updatedAt'], isA<FieldValue>());
    });

    test('omits blank optional fields and maps failures', () async {
      Map<String, Object?>? payload;
      final repository = _repository(
        create: (spaceId, data) async {
          payload = data;
          return 'new-appointment';
        },
      );
      await repository.createAppointment(
        spaceId: 'space-1',
        createdByUid: 'u-caregiver',
        draft: AppointmentDraft(
          recipientId: 'rec-1',
          title: 'Fictional visit',
          clinicianName: '   ',
          location: null,
          notes: '',
          startsAt: DateTime.utc(2026, 1, 3, 9),
          timeZone: 'UTC',
          caregiverUids: const ['u-caregiver'],
        ),
      );
      expect(payload!.containsKey('clinicianName'), isFalse);
      expect(payload!.containsKey('location'), isFalse);
      expect(payload!.containsKey('notes'), isFalse);

      final emptyId = _repository(create: (spaceId, data) async => '');
      expect(
        await emptyId.createAppointment(
          spaceId: 's',
          createdByUid: 'u-admin',
          draft: AppointmentDraft(
            recipientId: 'rec-1',
            title: 'Visit',
            startsAt: DateTime.utc(2026, 1, 3, 9),
            timeZone: 'UTC',
            caregiverUids: const ['u-admin'],
          ),
        ),
        isA<AppointmentMutationFailed>().having(
          (failed) => failed.code,
          'code',
          AppointmentFailureCode.invalidData,
        ),
      );

      final denied = _repository(
        create: (spaceId, data) async => throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
        ),
      );
      expect(
        await denied.createAppointment(
          spaceId: 's',
          createdByUid: 'u-admin',
          draft: AppointmentDraft(
            recipientId: 'rec-1',
            title: 'Visit',
            startsAt: DateTime.utc(2026, 1, 3, 9),
            timeZone: 'UTC',
            caregiverUids: const ['u-admin'],
          ),
        ),
        isA<AppointmentMutationFailed>().having(
          (failed) => failed.code,
          'code',
          AppointmentFailureCode.permissionDenied,
        ),
      );
    });
  });

  group('markCompleted', () {
    test('sets status, caller, and server timestamps', () async {
      String? requestedSpace;
      String? requestedAppointment;
      Map<String, Object?>? payload;
      final repository = _repository(
        update: (spaceId, appointmentId, data) async {
          requestedSpace = spaceId;
          requestedAppointment = appointmentId;
          payload = data;
        },
      );

      final result = await repository.markCompleted(
        spaceId: 'space-1',
        appointmentId: 'appt-1',
        actorUid: 'u-caregiver',
      );

      expect(requestedSpace, 'space-1');
      expect(requestedAppointment, 'appt-1');
      expect(result, isA<AppointmentMutationSuccess>());
      expect(payload!.keys.toSet(), {
        'status',
        'completedByUid',
        'completedAt',
        'updatedAt',
      });
      expect(payload!['status'], 'completed');
      expect(payload!['completedByUid'], 'u-caregiver');
      expect(payload!['completedAt'], isA<FieldValue>());
      expect(payload!['updatedAt'], isA<FieldValue>());
    });

    test('maps failures to friendly codes', () async {
      for (final entry in {
        'permission-denied': AppointmentFailureCode.permissionDenied,
        'unauthenticated': AppointmentFailureCode.unauthenticated,
        'not-found': AppointmentFailureCode.notFound,
        'unavailable': AppointmentFailureCode.unavailable,
        'internal': AppointmentFailureCode.unknown,
      }.entries) {
        final repository = _repository(
          update: (spaceId, appointmentId, data) async =>
              throw FirebaseException(
                plugin: 'cloud_firestore',
                code: entry.key,
              ),
        );
        expect(
          await repository.markCompleted(
            spaceId: 's',
            appointmentId: 'appt-1',
            actorUid: 'u-admin',
          ),
          isA<AppointmentMutationFailed>().having(
            (failed) => failed.code,
            'code',
            entry.value,
          ),
          reason: entry.key,
        );
      }
    });
  });
}
