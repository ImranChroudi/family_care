import 'package:app_medicament/features/medications/data/firebase_medication_repository.dart';
import 'package:app_medicament/features/medications/domain/entities/dose.dart';
import 'package:app_medicament/features/medications/domain/entities/medication.dart';
import 'package:app_medicament/features/medications/domain/repositories/medication_repository.dart';
import 'package:app_medicament/features/medications/domain/value_objects/medication_draft.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeFunctionsException extends FirebaseFunctionsException {
  _FakeFunctionsException(String code)
    : super(message: 'Fictional callable failure', code: code);
}

class _TestToken implements DosePageToken {
  const _TestToken(this.value);

  final String value;
}

FirebaseMedicationRepository _repository({
  WatchMedicationsHandler? watchMedications,
  WatchTodayDosesHandler? watchTodayDoses,
  ReadHistoryHandler? readHistory,
  ReadMedicationHandler? readMedication,
  ReadMedicationDosesHandler? readMedicationDoses,
  CreateMedicationHandler? createMedication,
  UpdateMedicationHandler? updateMedication,
  ConfirmDoseHandler? confirmDose,
}) {
  return FirebaseMedicationRepository.withHandlers(
    watchMedications:
        watchMedications ??
        (spaceId) => const Stream<List<MedicationDocument>>.empty(),
    watchTodayDoses:
        watchTodayDoses ??
        (spaceId, localDate) => const Stream<List<MedicationDocument>>.empty(),
    readHistory:
        readHistory ??
        (spaceId, todayLocalDate, pageSize, pageToken) async =>
            const DosePageData(
              documents: <MedicationDocument>[],
              hasMore: false,
            ),
    readMedication: readMedication ?? (spaceId, medicationId) async => null,
    readMedicationDoses:
        readMedicationDoses ??
        (spaceId, medicationId, limit) async => <MedicationDocument>[],
    createMedication: createMedication ?? (spaceId, payload) async => 'med-1',
    updateMedication:
        updateMedication ?? (spaceId, medicationId, payload) async {},
    confirmDose:
        confirmDose ??
        (payload) async => {'doseId': payload['doseId'], 'status': 'taken'},
  );
}

MedicationDocument _doseDocument({
  String id = 'dose-1',
  Map<String, Object?>? overrides,
}) {
  final data = <String, Object?>{
    'medicationId': 'med-1',
    'scheduleId': 'sched-1',
    'recipientId': 'recipient-1',
    'medicationName': 'Paracetamol',
    'prescribedDosage': '500 mg',
    'caregiverUids': ['caregiver-1'],
    'scheduledAt': Timestamp.fromDate(DateTime.utc(2026, 1, 1, 8)),
    'localDate': '2026-01-01',
    'status': 'pending',
  };
  data.addAll(overrides ?? const <String, Object?>{});
  data.removeWhere((key, value) => value == null);
  return (id: id, data: data);
}

MedicationDocument _medicationDocument({
  String id = 'med-1',
  Map<String, Object?>? overrides,
}) {
  final data = <String, Object?>{
    'recipientId': 'recipient-1',
    'name': 'Paracetamol',
    'prescribedDosage': '500 mg',
    'instructions': '  1 tablet  ',
    'status': 'active',
    'caregiverUids': ['caregiver-1'],
    'schedules': [
      {
        'id': 'sched-1',
        'localTime': '08:00',
        'recurrenceType': 'daily',
        'startDate': Timestamp.fromDate(DateTime.utc(2025, 12, 31, 23)),
        'active': true,
      },
      {
        'id': 'sched-2',
        'localTime': '20:00',
        'recurrenceType': 'weekdays',
        'weekdays': [1, 3, 5],
        'startDate': Timestamp.fromDate(DateTime.utc(2025, 12, 31, 23)),
        'endDate': Timestamp.fromDate(DateTime.utc(2026, 3, 1)),
        'active': false,
      },
    ],
    'createdByUid': 'admin-1',
    'createdAt': Timestamp.fromDate(DateTime.utc(2026, 1, 1, 7)),
    'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 1, 2, 7)),
  };
  data.addAll(overrides ?? const <String, Object?>{});
  data.removeWhere((key, value) => value == null);
  return (id: id, data: data);
}

Medication _existingMedication() {
  return Medication(
    id: 'med-1',
    recipientId: 'recipient-1',
    name: 'Paracetamol',
    prescribedDosage: '500 mg',
    status: MedicationStatus.active,
    caregiverUids: const ['caregiver-1'],
    schedules: [
      MedicationSchedule(
        id: 'sched-1',
        localTime: '08:00',
        recurrenceType: ScheduleRecurrence.daily,
        startDate: DateTime.utc(2025, 12, 31, 23),
        active: true,
      ),
    ],
    createdByUid: 'admin-1',
  );
}

MedicationDraft _draft({
  String? instructions,
  List<MedicationSchedule>? schedules,
}) {
  return MedicationDraft(
    recipientId: 'recipient-1',
    name: 'Paracetamol',
    prescribedDosage: '500 mg',
    instructions: instructions,
    status: MedicationStatus.active,
    caregiverUids: const ['caregiver-1'],
    schedules:
        schedules ??
        [
          MedicationSchedule(
            id: 'sched-1',
            localTime: '08:00',
            recurrenceType: ScheduleRecurrence.daily,
            startDate: DateTime.utc(2025, 12, 31, 23),
            active: true,
          ),
        ],
  );
}

void main() {
  group('medications list', () {
    test('maps every medication document through the stream', () async {
      String? requestedSpace;
      final repository = _repository(
        watchMedications: (spaceId) {
          requestedSpace = spaceId;
          return Stream.value([
            _medicationDocument(),
            _medicationDocument(
              id: 'med-2',
              overrides: {
                'name': 'Vitamin D',
                'status': 'paused',
                'instructions': null,
              },
            ),
          ]);
        },
      );

      final results = await repository
          .watchMedications(spaceId: 'space-1')
          .toList();

      expect(requestedSpace, 'space-1');
      final loaded = results.single as MedicationsLoaded;
      expect(loaded.medications, hasLength(2));
      expect(loaded.medications.first.id, 'med-1');
      expect(loaded.medications.first.name, 'Paracetamol');
      expect(loaded.medications.last.id, 'med-2');
      expect(loaded.medications.last.name, 'Vitamin D');
      expect(loaded.medications.last.status, MedicationStatus.paused);
    });

    test('invalid data and stream errors become typed failures', () async {
      final invalid = _repository(
        watchMedications: (spaceId) => Stream.value([
          _medicationDocument(),
          _medicationDocument(id: 'broken', overrides: {'name': null}),
        ]),
      );
      final denied = _repository(
        watchMedications: (spaceId) => Stream.error(
          FirebaseException(
            plugin: 'cloud_firestore',
            code: 'permission-denied',
          ),
        ),
      );
      final unexpected = _repository(
        watchMedications: (spaceId) => Stream.error(StateError('boom')),
      );

      expect(
        (await invalid.watchMedications(spaceId: 's').toList()).single,
        isA<MedicationsFailed>().having(
          (f) => f.code,
          'code',
          MedicationFailureCode.invalidData,
        ),
      );
      expect(
        (await denied.watchMedications(spaceId: 's').toList()).single,
        isA<MedicationsFailed>().having(
          (f) => f.code,
          'code',
          MedicationFailureCode.permissionDenied,
        ),
      );
      expect(
        (await unexpected.watchMedications(spaceId: 's').toList()).single,
        isA<MedicationsFailed>().having(
          (f) => f.code,
          'code',
          MedicationFailureCode.unknown,
        ),
      );
    });
  });

  group('today doses', () {
    test('maps today dose documents through the stream', () async {
      String? requestedSpace;
      String? requestedDate;
      final repository = _repository(
        watchTodayDoses: (spaceId, localDate) {
          requestedSpace = spaceId;
          requestedDate = localDate;
          return Stream.value([
            _doseDocument(
              overrides: {
                'status': 'taken',
                'confirmedByUid': 'caregiver-1',
                'confirmedAt': Timestamp.fromDate(
                  DateTime.utc(2026, 1, 1, 8, 5),
                ),
              },
            ),
          ]);
        },
      );

      final results = await repository
          .watchTodayDoses(spaceId: 'space-1', localDate: '2026-01-01')
          .toList();

      expect(requestedSpace, 'space-1');
      expect(requestedDate, '2026-01-01');
      expect(results, hasLength(1));
      final loaded = results.single as DosesLoaded;
      final dose = loaded.doses.single;
      expect(dose.id, 'dose-1');
      expect(dose.status, DoseStatus.taken);
      expect(dose.confirmedByUid, 'caregiver-1');
      expect(dose.confirmedAt, DateTime.utc(2026, 1, 1, 8, 5));
      expect(dose.scheduledAt, DateTime.utc(2026, 1, 1, 8));
    });

    test('invalid data and stream errors become typed failures', () async {
      final invalid = _repository(
        watchTodayDoses: (spaceId, localDate) => Stream.value([
          _doseDocument(overrides: {'status': 'bogus'}),
        ]),
      );
      final denied = _repository(
        watchTodayDoses: (spaceId, localDate) => Stream.error(
          FirebaseException(
            plugin: 'cloud_firestore',
            code: 'permission-denied',
          ),
        ),
      );
      final unexpected = _repository(
        watchTodayDoses: (spaceId, localDate) =>
            Stream.error(StateError('boom')),
      );

      expect(
        (await invalid.watchTodayDoses(spaceId: 's', localDate: 'd').toList())
            .single,
        isA<DosesFailed>().having(
          (f) => f.code,
          'code',
          MedicationFailureCode.invalidData,
        ),
      );
      expect(
        (await denied.watchTodayDoses(spaceId: 's', localDate: 'd').toList())
            .single,
        isA<DosesFailed>().having(
          (f) => f.code,
          'code',
          MedicationFailureCode.permissionDenied,
        ),
      );
      expect(
        (await unexpected
                .watchTodayDoses(spaceId: 's', localDate: 'd')
                .toList())
            .single,
        isA<DosesFailed>().having(
          (f) => f.code,
          'code',
          MedicationFailureCode.unknown,
        ),
      );
    });
  });

  group('history doses', () {
    test('passes pagination arguments and returns the next token', () async {
      final token = const _TestToken('cursor-1');
      final calls = <({String? token, int pageSize, String? today})>[];
      final repository = _repository(
        readHistory: (spaceId, todayLocalDate, pageSize, pageToken) async {
          calls.add((
            token: pageToken is _TestToken ? pageToken.value : null,
            pageSize: pageSize,
            today: todayLocalDate,
          ));
          if (pageToken == null) {
            return DosePageData(
              documents: [_doseDocument(id: 'dose-1')],
              hasMore: true,
              nextPageToken: token,
            );
          }
          return DosePageData(
            documents: [_doseDocument(id: 'dose-2')],
            hasMore: false,
          );
        },
      );

      final first = await repository.fetchHistoryDoses(
        spaceId: 'space-1',
        todayLocalDate: '2026-01-02',
        pageSize: 1,
      );
      final firstPage = first as DosePageLoaded;
      expect(firstPage.doses.single.id, 'dose-1');
      expect(firstPage.hasMore, isTrue);
      expect(firstPage.nextPageToken, same(token));

      final second = await repository.fetchHistoryDoses(
        spaceId: 'space-1',
        todayLocalDate: '2026-01-02',
        pageSize: 1,
        pageToken: token,
      ) as DosePageLoaded;
      expect(second.doses.single.id, 'dose-2');
      expect(second.hasMore, isFalse);
      expect(second.nextPageToken, isNull);
      expect(calls.map((c) => c.token), [null, 'cursor-1']);
      expect(calls.every((c) => c.pageSize == 1), isTrue);
      expect(calls.every((c) => c.today == '2026-01-02'), isTrue);
    });

    test('maps failures to typed failures', () async {
      final invalid = _repository(
        readHistory: (s, t, p, k) async => DosePageData(
          documents: [
            _doseDocument(overrides: {'localDate': null}),
          ],
          hasMore: false,
        ),
      );
      final unavailable = _repository(
        readHistory: (s, t, p, k) async => throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'unavailable',
        ),
      );
      final unexpected = _repository(
        readHistory: (s, t, p, k) async => throw StateError('boom'),
      );

      expect(
        await invalid.fetchHistoryDoses(spaceId: 's', todayLocalDate: 'd'),
        isA<DosePageFailed>().having(
          (f) => f.code,
          'code',
          MedicationFailureCode.invalidData,
        ),
      );
      expect(
        await unavailable.fetchHistoryDoses(spaceId: 's', todayLocalDate: 'd'),
        isA<DosePageFailed>().having(
          (f) => f.code,
          'code',
          MedicationFailureCode.unavailable,
        ),
      );
      expect(
        await unexpected.fetchHistoryDoses(spaceId: 's', todayLocalDate: 'd'),
        isA<DosePageFailed>().having(
          (f) => f.code,
          'code',
          MedicationFailureCode.unknown,
        ),
      );
    });
  });

  group('medications', () {
    test('maps a medication with active and inactive schedules', () async {
      final repository = _repository(
        readMedication: (spaceId, medicationId) async => _medicationDocument(),
      );

      final result = await repository.fetchMedication(
        spaceId: 'space-1',
        medicationId: 'med-1',
      );

      final medication = (result as MedicationLoaded).medication;
      expect(medication, isNotNull);
      expect(medication?.name, 'Paracetamol');
      expect(medication?.prescribedDosage, '500 mg');
      expect(medication?.instructions, '  1 tablet  ');
      expect(medication?.status, MedicationStatus.active);
      expect(medication?.schedules, hasLength(2));
      expect(medication?.schedules.first.active, isTrue);
      expect(
        medication?.schedules.first.startDate,
        DateTime.utc(2025, 12, 31, 23),
      );
      expect(medication?.schedules.last.active, isFalse);
      expect(
        medication?.schedules.last.recurrenceType,
        ScheduleRecurrence.weekdays,
      );
      expect(medication?.schedules.last.weekdays, [1, 3, 5]);
      expect(medication?.schedules.last.endDate, DateTime.utc(2026, 3, 1));
      expect(medication?.createdByUid, 'admin-1');
    });

    test(
      'returns null for a missing medication and invalidData otherwise',
      () async {
        final missing = _repository(
          readMedication: (spaceId, medicationId) async => null,
        );
        expect(
          await missing.fetchMedication(spaceId: 's', medicationId: 'gone'),
          isA<MedicationLoaded>().having(
            (r) => r.medication,
            'medication',
            isNull,
          ),
        );

        final invalidDocs = [
          _medicationDocument(overrides: {'recipientId': null}),
          _medicationDocument(overrides: {'status': 'unknown'}),
          _medicationDocument(overrides: {'caregiverUids': 'nope'}),
          _medicationDocument(overrides: {'createdByUid': null}),
          _medicationDocument(overrides: {'photoPath': 5}),
          _medicationDocument(overrides: {'startDate': 'not-a-timestamp'}),
          _medicationDocument(
            overrides: {
              'schedules': [
                {
                  'id': 'sched-1',
                  'localTime': '08:00',
                  'recurrenceType': 'daily',
                  'startDate': Timestamp.fromDate(DateTime.utc(2025)),
                  // active is missing
                },
              ],
            },
          ),
          _medicationDocument(
            overrides: {
              'schedules': [
                {
                  'id': 'sched-1',
                  'localTime': '08:00',
                  'recurrenceType': 'weekdays',
                  'startDate': Timestamp.fromDate(DateTime.utc(2025)),
                  'active': true,
                },
              ],
            },
          ),
        ];
        for (final document in invalidDocs) {
          final repository = _repository(
            readMedication: (spaceId, medicationId) async => document,
          );
          expect(
            await repository.fetchMedication(spaceId: 's', medicationId: 'm'),
            isA<MedicationFailed>().having(
              (f) => f.code,
              'code',
              MedicationFailureCode.invalidData,
            ),
          );
        }
      },
    );

    test('maps medication read errors and recent doses', () async {
      final denied = _repository(
        readMedication: (spaceId, medicationId) async =>
            throw FirebaseException(
              plugin: 'cloud_firestore',
              code: 'permission-denied',
            ),
      );
      expect(
        await denied.fetchMedication(spaceId: 's', medicationId: 'm'),
        isA<MedicationFailed>().having(
          (f) => f.code,
          'code',
          MedicationFailureCode.permissionDenied,
        ),
      );

      int? requestedLimit;
      final doses = _repository(
        readMedicationDoses: (spaceId, medicationId, limit) async {
          requestedLimit = limit;
          return [_doseDocument()];
        },
      );
      final result = await doses.fetchMedicationDoses(
        spaceId: 's',
        medicationId: 'med-1',
        limit: 10,
      );
      expect(requestedLimit, 10);
      expect((result as DosesLoaded).doses.single.id, 'dose-1');

      final failedDoses = _repository(
        readMedicationDoses: (spaceId, medicationId, limit) async =>
            throw FirebaseException(
              plugin: 'cloud_firestore',
              code: 'not-found',
            ),
      );
      expect(
        await failedDoses.fetchMedicationDoses(spaceId: 's', medicationId: 'm'),
        isA<DosesFailed>().having(
          (f) => f.code,
          'code',
          MedicationFailureCode.notFound,
        ),
      );
    });
  });

  group('createMedication', () {
    test(
      'writes strict payload with exact text and schedule wire shape',
      () async {
        String? spaceId;
        Map<String, Object?>? payload;
        final repository = _repository(
          createMedication: (space, data) async {
            spaceId = space;
            payload = data;
            return 'new-med';
          },
        );
        final weekdaysSchedule = MedicationSchedule(
          id: 'sched-2',
          localTime: '20:00',
          recurrenceType: ScheduleRecurrence.weekdays,
          weekdays: const [1, 3, 5],
          startDate: DateTime.utc(2026, 1, 2, 8),
          active: true,
        );

        final result = await repository.createMedication(
          spaceId: 'space-1',
          createdByUid: 'admin-1',
          draft: _draft(
            instructions: '  2 tablets  ',
            schedules: [_draft().schedules.first, weekdaysSchedule],
          ),
        );

        expect(spaceId, 'space-1');
        expect(
          result,
          isA<MedicationSaved>().having((s) => s.medicationId, 'id', 'new-med'),
        );
        expect(payload!.keys.toSet(), {
          'recipientId',
          'name',
          'prescribedDosage',
          'instructions',
          'status',
          'caregiverUids',
          'schedules',
          'createdByUid',
          'createdAt',
          'updatedAt',
        });
        expect(payload!['instructions'], '  2 tablets  ');
        expect(payload!['createdByUid'], 'admin-1');
        expect(payload!['createdAt'], isA<FieldValue>());
        expect(payload!['updatedAt'], isA<FieldValue>());
        final wireSchedules = payload!['schedules'] as List<Object?>;
        expect(wireSchedules, hasLength(2));
        final daily = wireSchedules[0] as Map<String, Object?>;
        expect(daily.keys.toSet(), {
          'id',
          'localTime',
          'recurrenceType',
          'startDate',
          'active',
        });
        expect(
          daily['startDate'],
          Timestamp.fromDate(DateTime.utc(2025, 12, 31, 23)),
        );
        final weekdays = wireSchedules[1] as Map<String, Object?>;
        expect(weekdays['recurrenceType'], 'weekdays');
        expect(weekdays['weekdays'], [1, 3, 5]);
        expect(weekdays.containsKey('endDate'), isFalse);
      },
    );

    test('omits blank instructions and maps failures', () async {
      Map<String, Object?>? payload;
      final repository = _repository(
        createMedication: (space, data) async {
          payload = data;
          return 'new-med';
        },
      );
      await repository.createMedication(
        spaceId: 's',
        createdByUid: 'u',
        draft: _draft(),
      );
      expect(payload!.containsKey('instructions'), isFalse);

      final emptyId = _repository(createMedication: (space, data) async => '');
      expect(
        await emptyId.createMedication(
          spaceId: 's',
          createdByUid: 'u',
          draft: _draft(),
        ),
        isA<MedicationSaveFailed>().having(
          (f) => f.code,
          'code',
          MedicationFailureCode.invalidData,
        ),
      );

      final failed = _repository(
        createMedication: (space, data) async => throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
        ),
      );
      expect(
        await failed.createMedication(
          spaceId: 's',
          createdByUid: 'u',
          draft: _draft(),
        ),
        isA<MedicationSaveFailed>().having(
          (f) => f.code,
          'code',
          MedicationFailureCode.permissionDenied,
        ),
      );
    });
  });

  group('updateMedication', () {
    test(
      'preserves immutable fields and deletes cleared instructions',
      () async {
        String? requestedId;
        Map<String, Object?>? payload;
        final repository = _repository(
          updateMedication: (space, medicationId, data) async {
            requestedId = medicationId;
            payload = data;
          },
        );

        final result = await repository.updateMedication(
          spaceId: 'space-1',
          existing: _existingMedication(),
          draft: _draft(),
        );

        expect(
          result,
          isA<MedicationSaved>().having((s) => s.medicationId, 'id', 'med-1'),
        );
        expect(requestedId, 'med-1');
        expect(payload!.keys.toSet(), {
          'recipientId',
          'name',
          'prescribedDosage',
          'instructions',
          'status',
          'caregiverUids',
          'schedules',
          'updatedAt',
        });
        expect(payload!['instructions'], isA<FieldValue>());
        expect(payload!.containsKey('createdByUid'), isFalse);
        expect(payload!.containsKey('createdAt'), isFalse);
      },
    );

    test('maps update failures', () async {
      final failed = _repository(
        updateMedication: (space, medicationId, data) async =>
            throw FirebaseException(
              plugin: 'cloud_firestore',
              code: 'not-found',
            ),
      );
      expect(
        await failed.updateMedication(
          spaceId: 's',
          existing: _existingMedication(),
          draft: _draft(),
        ),
        isA<MedicationSaveFailed>().having(
          (f) => f.code,
          'code',
          MedicationFailureCode.notFound,
        ),
      );
    });
  });

  group('confirmDose', () {
    test('calls the callable and validates its response', () async {
      Map<String, Object?>? payload;
      final repository = _repository(
        confirmDose: (data) async {
          payload = data;
          return {'doseId': data['doseId'], 'status': 'taken'};
        },
      );

      final result = await repository.confirmDose(
        spaceId: 'space-1',
        doseId: 'dose-1',
      );

      expect(payload, {'spaceId': 'space-1', 'doseId': 'dose-1'});
      expect(
        result,
        isA<ConfirmDoseSuccess>().having((s) => s.doseId, 'doseId', 'dose-1'),
      );

      for (final response in [
        null,
        'ok',
        {'doseId': 'other', 'status': 'taken'},
        {'doseId': 'dose-1', 'status': 'pending'},
      ]) {
        final malformed = _repository(confirmDose: (data) async => response);
        expect(
          await malformed.confirmDose(spaceId: 's', doseId: 'dose-1'),
          isA<ConfirmDoseFailed>().having(
            (f) => f.code,
            'code',
            MedicationFailureCode.invalidData,
          ),
        );
      }
    });

    test('maps callable errors to friendly codes', () async {
      const expected = {
        'failed-precondition': MedicationFailureCode.doseNotPending,
        'not-found': MedicationFailureCode.notFound,
        'permission-denied': MedicationFailureCode.permissionDenied,
        'unauthenticated': MedicationFailureCode.unauthenticated,
        'invalid-argument': MedicationFailureCode.invalidInput,
        'unavailable': MedicationFailureCode.unavailable,
        'deadline-exceeded': MedicationFailureCode.unavailable,
        'internal': MedicationFailureCode.unknown,
      };
      for (final entry in expected.entries) {
        final repository = _repository(
          confirmDose: (payload) async =>
              throw _FakeFunctionsException(entry.key),
        );
        expect(
          await repository.confirmDose(spaceId: 's', doseId: 'dose-1'),
          isA<ConfirmDoseFailed>().having((f) => f.code, 'code', entry.value),
          reason: entry.key,
        );
      }

      final unexpected = _repository(
        confirmDose: (payload) async => throw StateError('boom'),
      );
      expect(
        await unexpected.confirmDose(spaceId: 's', doseId: 'd'),
        isA<ConfirmDoseFailed>().having(
          (f) => f.code,
          'code',
          MedicationFailureCode.unknown,
        ),
      );
    });
  });
}
