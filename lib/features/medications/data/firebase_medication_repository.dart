import 'package:app_medicament/features/medications/domain/entities/dose.dart';
import 'package:app_medicament/features/medications/domain/entities/medication.dart';
import 'package:app_medicament/features/medications/domain/repositories/medication_repository.dart';
import 'package:app_medicament/features/medications/domain/value_objects/medication_draft.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

typedef MedicationDocument = ({String id, Map<String, Object?> data});

typedef WatchMedicationsHandler = Stream<List<MedicationDocument>> Function(
  String spaceId,
);
typedef WatchTodayDosesHandler = Stream<List<MedicationDocument>> Function(
  String spaceId,
  String localDate,
);
typedef ReadHistoryHandler = Future<DosePageData> Function(
  String spaceId,
  String todayLocalDate,
  int pageSize,
  DosePageToken? pageToken,
);
typedef ReadMedicationHandler = Future<MedicationDocument?> Function(
  String spaceId,
  String medicationId,
);
typedef ReadMedicationDosesHandler = Future<List<MedicationDocument>> Function(
  String spaceId,
  String medicationId,
  int limit,
);
typedef CreateMedicationHandler = Future<String> Function(
  String spaceId,
  Map<String, Object?> payload,
);
typedef UpdateMedicationHandler = Future<void> Function(
  String spaceId,
  String medicationId,
  Map<String, Object?> payload,
);
typedef ConfirmDoseHandler = Future<Object?> Function(
  Map<String, Object?> payload,
);

/// Raw page returned by the data layer's History query.
class DosePageData {
  const DosePageData({
    required this.documents,
    required this.hasMore,
    this.nextPageToken,
  });

  final List<MedicationDocument> documents;
  final bool hasMore;
  final DosePageToken? nextPageToken;
}

class _FirestoreDosePageToken implements DosePageToken {
  const _FirestoreDosePageToken(this.snapshot);

  final DocumentSnapshot<Map<String, dynamic>> snapshot;
}

/// Reads and writes medications through Firestore and confirms doses through
/// the `confirmDose` callable. Screens only see typed repository results.
class FirebaseMedicationRepository implements MedicationRepository {
  FirebaseMedicationRepository(
    FirebaseFirestore firestore,
    FirebaseFunctions functions,
  ) : _watchMedications = ((spaceId) {
        return firestore
            .collection('spaces')
            .doc(spaceId)
            .collection('medications')
            .orderBy('name')
            .limit(100)
            .snapshots()
            .map(
              (snapshot) => [
                for (final document in snapshot.docs)
                  (id: document.id, data: document.data()),
              ],
            );
      }),
      _watchTodayDoses = ((spaceId, localDate) {
        return firestore
            .collection('spaces')
            .doc(spaceId)
            .collection('doses')
            .where('localDate', isEqualTo: localDate)
            .orderBy('scheduledAt')
            .limit(100)
            .snapshots()
            .map(
              (snapshot) => [
                for (final document in snapshot.docs)
                  (id: document.id, data: document.data()),
              ],
            );
      }),
      _readHistory = ((spaceId, todayLocalDate, pageSize, pageToken) async {
        var query = firestore
            .collection('spaces')
            .doc(spaceId)
            .collection('doses')
            .where('localDate', isLessThan: todayLocalDate)
            .orderBy('localDate', descending: true)
            .orderBy('scheduledAt', descending: true)
            .limit(pageSize + 1);
        final token = pageToken;
        if (token is _FirestoreDosePageToken) {
          query = query.startAfterDocument(token.snapshot);
        }
        final snapshot = await query.get();
        final hasMore = snapshot.docs.length > pageSize;
        final pageDocs = snapshot.docs.take(pageSize).toList();
        final documents = [
          for (final document in pageDocs)
            (id: document.id, data: document.data()),
        ];
        return DosePageData(
          documents: documents,
          hasMore: hasMore,
          nextPageToken: hasMore
              ? _FirestoreDosePageToken(pageDocs.last)
              : null,
        );
      }),
      _readMedication = ((spaceId, medicationId) async {
        final snapshot = await firestore
            .collection('spaces')
            .doc(spaceId)
            .collection('medications')
            .doc(medicationId)
            .get();
        if (!snapshot.exists) {
          return null;
        }
        return (id: snapshot.id, data: snapshot.data() ?? const {});
      }),
      _readMedicationDoses = ((spaceId, medicationId, limit) async {
        final snapshot = await firestore
            .collection('spaces')
            .doc(spaceId)
            .collection('doses')
            .where('medicationId', isEqualTo: medicationId)
            .orderBy('scheduledAt', descending: true)
            .limit(limit)
            .get();
        return [
          for (final document in snapshot.docs)
            (id: document.id, data: document.data()),
        ];
      }),
      _createMedication = ((spaceId, payload) async {
        final reference = firestore
            .collection('spaces')
            .doc(spaceId)
            .collection('medications')
            .doc();
        await reference.set(payload);
        return reference.id;
      }),
      _updateMedication = ((spaceId, medicationId, payload) async {
        await firestore
            .collection('spaces')
            .doc(spaceId)
            .collection('medications')
            .doc(medicationId)
            .update(payload);
      }),
      _confirmDose = ((payload) async {
        final result = await functions
            .httpsCallable('confirmDose')
            .call<Object?>(payload);
        return result.data;
      });

  FirebaseMedicationRepository.withHandlers({
    required WatchMedicationsHandler watchMedications,
    required WatchTodayDosesHandler watchTodayDoses,
    required ReadHistoryHandler readHistory,
    required ReadMedicationHandler readMedication,
    required ReadMedicationDosesHandler readMedicationDoses,
    required CreateMedicationHandler createMedication,
    required UpdateMedicationHandler updateMedication,
    required ConfirmDoseHandler confirmDose,
  }) : this._(
         watchMedications,
         watchTodayDoses,
         readHistory,
         readMedication,
         readMedicationDoses,
         createMedication,
         updateMedication,
         confirmDose,
       );

  FirebaseMedicationRepository._(
    this._watchMedications,
    this._watchTodayDoses,
    this._readHistory,
    this._readMedication,
    this._readMedicationDoses,
    this._createMedication,
    this._updateMedication,
    this._confirmDose,
  );

  final WatchMedicationsHandler _watchMedications;
  final WatchTodayDosesHandler _watchTodayDoses;
  final ReadHistoryHandler _readHistory;
  final ReadMedicationHandler _readMedication;
  final ReadMedicationDosesHandler _readMedicationDoses;
  final CreateMedicationHandler _createMedication;
  final UpdateMedicationHandler _updateMedication;
  final ConfirmDoseHandler _confirmDose;

  @override
  Stream<MedicationsResult> watchMedications({required String spaceId}) async* {
    try {
      await for (final documents in _watchMedications(spaceId)) {
        final medications = _medicationsFrom(documents);
        yield medications == null
            ? const MedicationsFailed(MedicationFailureCode.invalidData)
            : MedicationsLoaded(medications);
      }
    } on FirebaseException catch (error) {
      yield MedicationsFailed(_firestoreFailureCode(error.code));
    } on Object {
      yield const MedicationsFailed(MedicationFailureCode.unknown);
    }
  }

  @override
  Stream<DosesResult> watchTodayDoses({
    required String spaceId,
    required String localDate,
  }) async* {
    try {
      await for (final documents in _watchTodayDoses(spaceId, localDate)) {
        final doses = _dosesFrom(documents);
        yield doses == null
            ? const DosesFailed(MedicationFailureCode.invalidData)
            : DosesLoaded(doses);
      }
    } on FirebaseException catch (error) {
      yield DosesFailed(_firestoreFailureCode(error.code));
    } on Object {
      yield const DosesFailed(MedicationFailureCode.unknown);
    }
  }

  @override
  Future<DosePageResult> fetchHistoryDoses({
    required String spaceId,
    required String todayLocalDate,
    int pageSize = 20,
    DosePageToken? pageToken,
  }) async {
    try {
      final page = await _readHistory(
        spaceId,
        todayLocalDate,
        pageSize,
        pageToken,
      );
      final doses = _dosesFrom(page.documents);
      if (doses == null) {
        return const DosePageFailed(MedicationFailureCode.invalidData);
      }
      return DosePageLoaded(
        doses: doses,
        hasMore: page.hasMore,
        nextPageToken: page.nextPageToken,
      );
    } on FirebaseException catch (error) {
      return DosePageFailed(_firestoreFailureCode(error.code));
    } on Object {
      return const DosePageFailed(MedicationFailureCode.unknown);
    }
  }

  @override
  Future<MedicationResult> fetchMedication({
    required String spaceId,
    required String medicationId,
  }) async {
    try {
      final document = await _readMedication(spaceId, medicationId);
      if (document == null) {
        return const MedicationLoaded(null);
      }
      final medication = _medicationFrom(document);
      if (medication == null) {
        return const MedicationFailed(MedicationFailureCode.invalidData);
      }
      return MedicationLoaded(medication);
    } on FirebaseException catch (error) {
      return MedicationFailed(_firestoreFailureCode(error.code));
    } on Object {
      return const MedicationFailed(MedicationFailureCode.unknown);
    }
  }

  @override
  Future<DosesResult> fetchMedicationDoses({
    required String spaceId,
    required String medicationId,
    int limit = 10,
  }) async {
    try {
      final documents = await _readMedicationDoses(
        spaceId,
        medicationId,
        limit,
      );
      final doses = _dosesFrom(documents);
      if (doses == null) {
        return const DosesFailed(MedicationFailureCode.invalidData);
      }
      return DosesLoaded(doses);
    } on FirebaseException catch (error) {
      return DosesFailed(_firestoreFailureCode(error.code));
    } on Object {
      return const DosesFailed(MedicationFailureCode.unknown);
    }
  }

  @override
  Future<SaveMedicationResult> createMedication({
    required String spaceId,
    required String createdByUid,
    required MedicationDraft draft,
  }) async {
    final payload = <String, Object?>{
      'recipientId': draft.recipientId,
      'name': draft.name,
      'prescribedDosage': draft.prescribedDosage,
      if (draft.instructions != null) 'instructions': draft.instructions,
      'status': draft.status.toWireValue(),
      'caregiverUids': draft.caregiverUids,
      'schedules': [
        for (final schedule in draft.schedules) _scheduleToWire(schedule),
      ],
      'createdByUid': createdByUid,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    try {
      final medicationId = await _createMedication(spaceId, payload);
      if (medicationId.isEmpty) {
        return const MedicationSaveFailed(MedicationFailureCode.invalidData);
      }
      return MedicationSaved(medicationId: medicationId);
    } on FirebaseException catch (error) {
      return MedicationSaveFailed(_firestoreFailureCode(error.code));
    } on Object {
      return const MedicationSaveFailed(MedicationFailureCode.unknown);
    }
  }

  @override
  Future<SaveMedicationResult> updateMedication({
    required String spaceId,
    required Medication existing,
    required MedicationDraft draft,
  }) async {
    final payload = <String, Object?>{
      'recipientId': draft.recipientId,
      'name': draft.name,
      'prescribedDosage': draft.prescribedDosage,
      'instructions': draft.instructions ?? FieldValue.delete(),
      'status': draft.status.toWireValue(),
      'caregiverUids': draft.caregiverUids,
      'schedules': [
        for (final schedule in draft.schedules) _scheduleToWire(schedule),
      ],
      'updatedAt': FieldValue.serverTimestamp(),
    };
    try {
      await _updateMedication(spaceId, existing.id, payload);
      return MedicationSaved(medicationId: existing.id);
    } on FirebaseException catch (error) {
      return MedicationSaveFailed(_firestoreFailureCode(error.code));
    } on Object {
      return const MedicationSaveFailed(MedicationFailureCode.unknown);
    }
  }

  @override
  Future<ConfirmDoseResult> confirmDose({
    required String spaceId,
    required String doseId,
  }) async {
    try {
      final data = await _confirmDose({'spaceId': spaceId, 'doseId': doseId});
      if (data is! Map<Object?, Object?>) {
        return const ConfirmDoseFailed(MedicationFailureCode.invalidData);
      }
      if (data['doseId'] != doseId || data['status'] != 'taken') {
        return const ConfirmDoseFailed(MedicationFailureCode.invalidData);
      }
      return ConfirmDoseSuccess(doseId: doseId);
    } on FirebaseFunctionsException catch (error) {
      return ConfirmDoseFailed(_functionFailureCode(error.code));
    } on Object {
      return const ConfirmDoseFailed(MedicationFailureCode.unknown);
    }
  }

  Map<String, Object?> _scheduleToWire(MedicationSchedule schedule) {
    return <String, Object?>{
      'id': schedule.id,
      'localTime': schedule.localTime,
      'recurrenceType': schedule.recurrenceType.toWireValue(),
      if (schedule.recurrenceType == ScheduleRecurrence.weekdays)
        'weekdays': schedule.weekdays,
      'startDate': Timestamp.fromDate(schedule.startDate.toUtc()),
      if (schedule.endDate != null)
        'endDate': Timestamp.fromDate(schedule.endDate!.toUtc()),
      'active': schedule.active,
    };
  }

  List<Medication>? _medicationsFrom(List<MedicationDocument> documents) {
    final medications = <Medication>[];
    for (final document in documents) {
      final medication = _medicationFrom(document);
      if (medication == null) {
        return null;
      }
      medications.add(medication);
    }
    return medications;
  }

  List<Dose>? _dosesFrom(List<MedicationDocument> documents) {
    final doses = <Dose>[];
    for (final document in documents) {
      final dose = _doseFrom(document);
      if (dose == null) {
        return null;
      }
      doses.add(dose);
    }
    return doses;
  }

  Medication? _medicationFrom(MedicationDocument document) {
    final data = document.data;
    final recipientId = data['recipientId'];
    final name = data['name'];
    final prescribedDosage = data['prescribedDosage'];
    final status = MedicationStatus.fromWireValue(data['status']);
    final caregiverUids = _stringListFrom(data['caregiverUids']);
    final schedulesRaw = data['schedules'];
    final createdByUid = data['createdByUid'];
    final instructions = data['instructions'];
    final photoPath = data['photoPath'];

    if (recipientId is! String ||
        recipientId.isEmpty ||
        name is! String ||
        prescribedDosage is! String ||
        status == MedicationStatus.unknown ||
        caregiverUids == null ||
        schedulesRaw is! List ||
        createdByUid is! String ||
        createdByUid.isEmpty ||
        (instructions != null && instructions is! String) ||
        (photoPath != null && photoPath is! String)) {
      return null;
    }

    final schedules = <MedicationSchedule>[];
    for (final item in schedulesRaw) {
      final schedule = _scheduleFrom(item);
      if (schedule == null) {
        return null;
      }
      schedules.add(schedule);
    }

    final startDate = _optionalDateTime(data, 'startDate');
    final endDate = _optionalDateTime(data, 'endDate');
    final createdAt = _optionalDateTime(data, 'createdAt');
    final updatedAt = _optionalDateTime(data, 'updatedAt');
    if ((data['startDate'] != null && startDate == null) ||
        (data['endDate'] != null && endDate == null) ||
        (data['createdAt'] != null && createdAt == null) ||
        (data['updatedAt'] != null && updatedAt == null)) {
      return null;
    }

    return Medication(
      id: document.id,
      recipientId: recipientId,
      name: name,
      prescribedDosage: prescribedDosage,
      instructions: instructions as String?,
      startDate: startDate,
      endDate: endDate,
      photoPath: photoPath as String?,
      status: status,
      caregiverUids: caregiverUids,
      schedules: schedules,
      createdByUid: createdByUid,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  MedicationSchedule? _scheduleFrom(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final id = raw['id'];
    final localTime = raw['localTime'];
    final recurrence = ScheduleRecurrence.fromWireValue(raw['recurrenceType']);
    final startDate = _dateTimeFrom(raw['startDate']);
    final active = raw['active'];
    final endDate = _dateTimeFrom(raw['endDate']);
    if (id is! String ||
        id.isEmpty ||
        localTime is! String ||
        localTime.isEmpty ||
        recurrence == null ||
        startDate == null ||
        active is! bool ||
        (raw['endDate'] != null && endDate == null)) {
      return null;
    }

    var weekdays = <int>[];
    if (recurrence == ScheduleRecurrence.weekdays) {
      final rawWeekdays = raw['weekdays'];
      if (rawWeekdays is! List) {
        return null;
      }
      for (final day in rawWeekdays) {
        if (day is! int) {
          return null;
        }
        weekdays.add(day);
      }
    }

    return MedicationSchedule(
      id: id,
      localTime: localTime,
      recurrenceType: recurrence,
      weekdays: weekdays,
      startDate: startDate,
      endDate: endDate,
      active: active,
    );
  }

  Dose? _doseFrom(MedicationDocument document) {
    final data = document.data;
    final medicationId = data['medicationId'];
    final scheduleId = data['scheduleId'];
    final recipientId = data['recipientId'];
    final medicationName = data['medicationName'];
    final prescribedDosage = data['prescribedDosage'];
    final caregiverUids = _stringListFrom(data['caregiverUids']);
    final scheduledAt = _dateTimeFrom(data['scheduledAt']);
    final localDate = data['localDate'];
    final status = DoseStatus.fromWireValue(data['status']);
    final confirmedByUid = data['confirmedByUid'];
    final confirmedAt = _dateTimeFrom(data['confirmedAt']);

    if (medicationId is! String ||
        medicationId.isEmpty ||
        scheduleId is! String ||
        scheduleId.isEmpty ||
        recipientId is! String ||
        recipientId.isEmpty ||
        medicationName is! String ||
        prescribedDosage is! String ||
        caregiverUids == null ||
        scheduledAt == null ||
        localDate is! String ||
        localDate.isEmpty ||
        status == DoseStatus.unknown ||
        (confirmedByUid != null && confirmedByUid is! String) ||
        (data['confirmedAt'] != null && confirmedAt == null)) {
      return null;
    }

    return Dose(
      id: document.id,
      medicationId: medicationId,
      scheduleId: scheduleId,
      recipientId: recipientId,
      medicationName: medicationName,
      prescribedDosage: prescribedDosage,
      caregiverUids: caregiverUids,
      scheduledAt: scheduledAt,
      localDate: localDate,
      status: status,
      confirmedByUid: confirmedByUid as String?,
      confirmedAt: confirmedAt,
    );
  }

  List<String>? _stringListFrom(Object? value) {
    if (value is! List) {
      return null;
    }
    final values = <String>[];
    for (final item in value) {
      if (item is! String) {
        return null;
      }
      values.add(item);
    }
    return values;
  }

  DateTime? _optionalDateTime(Map<String, Object?> data, String key) {
    if (!data.containsKey(key) || data[key] == null) {
      return null;
    }
    return _dateTimeFrom(data[key]);
  }

  DateTime? _dateTimeFrom(Object? value) {
    if (value is Timestamp) {
      return value.toDate().toUtc();
    }
    if (value is DateTime) {
      return value.toUtc();
    }
    return null;
  }

  MedicationFailureCode _firestoreFailureCode(String code) {
    return switch (code) {
      'permission-denied' => MedicationFailureCode.permissionDenied,
      'unauthenticated' => MedicationFailureCode.unauthenticated,
      'not-found' => MedicationFailureCode.notFound,
      'invalid-argument' => MedicationFailureCode.invalidInput,
      'unavailable' || 'deadline-exceeded' => MedicationFailureCode.unavailable,
      _ => MedicationFailureCode.unknown,
    };
  }

  MedicationFailureCode _functionFailureCode(String code) {
    return switch (code) {
      'failed-precondition' => MedicationFailureCode.doseNotPending,
      'not-found' => MedicationFailureCode.notFound,
      'permission-denied' => MedicationFailureCode.permissionDenied,
      'unauthenticated' => MedicationFailureCode.unauthenticated,
      'invalid-argument' => MedicationFailureCode.invalidInput,
      'unavailable' || 'deadline-exceeded' => MedicationFailureCode.unavailable,
      _ => MedicationFailureCode.unknown,
    };
  }
}
