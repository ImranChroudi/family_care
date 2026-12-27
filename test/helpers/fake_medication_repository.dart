import 'dart:async';

import 'package:app_medicament/features/medications/domain/entities/dose.dart';
import 'package:app_medicament/features/medications/domain/entities/medication.dart';
import 'package:app_medicament/features/medications/domain/repositories/medication_repository.dart';
import 'package:app_medicament/features/medications/domain/value_objects/medication_draft.dart';

class FakeDosePageToken implements DosePageToken {
  const FakeDosePageToken(this.value);

  final String value;
}

class FakeMedicationRepository implements MedicationRepository {
  final StreamController<MedicationsResult> _medicationsController =
      StreamController<MedicationsResult>.broadcast();
  final StreamController<DosesResult> _todayController =
      StreamController<DosesResult>.broadcast();

  MedicationsResult? medicationsResult;
  Completer<void>? medicationsStreamGate;
  int medicationsWatchCalls = 0;
  String? lastMedicationsSpaceId;

  DosesResult todayResult = const DosesLoaded(<Dose>[]);
  Completer<void>? todayStreamGate;
  int todayWatchCalls = 0;
  String? lastWatchSpaceId;
  String? lastWatchLocalDate;

  DosePageResult historyResult = const DosePageLoaded(
    doses: <Dose>[],
    hasMore: false,
  );
  final Map<int, DosePageResult> historyResultsByCall = {};
  Completer<void>? historyPending;
  int historyCalls = 0;
  final List<DosePageToken?> historyTokens = [];
  int? lastHistoryPageSize;
  String? lastHistoryTodayLocalDate;

  final Map<String, Medication> medications = {};
  MedicationFailureCode? medicationFailureCode;
  Completer<void>? medicationPending;
  int medicationFetchCalls = 0;
  final List<String> medicationFetchedIds = [];

  final Map<String, List<Dose>> medicationDoses = {};
  DosesResult? medicationDosesResult;
  MedicationFailureCode? medicationDosesFailureCode;
  Completer<void>? medicationDosesPending;
  int medicationDosesCalls = 0;
  String? lastMedicationDosesMedicationId;
  int? lastMedicationDosesLimit;

  int createCalls = 0;
  String? lastCreateSpaceId;
  String? lastCreateCreatedByUid;
  MedicationDraft? lastCreateDraft;
  MedicationFailureCode? createFailureCode;
  Completer<void>? createPending;
  String createdMedicationId = 'created-medication';

  int updateCalls = 0;
  String? lastUpdateSpaceId;
  Medication? lastUpdateExisting;
  MedicationDraft? lastUpdateDraft;
  MedicationFailureCode? updateFailureCode;
  Completer<void>? updatePending;

  int confirmCalls = 0;
  String? lastConfirmSpaceId;
  String? lastConfirmDoseId;
  final List<String> confirmedDoseIds = [];
  MedicationFailureCode? confirmFailureCode;
  final Map<String, MedicationFailureCode> confirmFailures = {};
  Completer<void>? confirmPending;
  String confirmerUid = 'test-user';
  DateTime confirmedAt = DateTime.utc(2026, 1, 1, 8, 5);
  bool emitTodayOnConfirm = true;

  void emitMedications(MedicationsResult result) {
    medicationsResult = result;
    _medicationsController.add(result);
  }

  void emitToday(DosesResult result) {
    todayResult = result;
    _todayController.add(result);
  }

  Future<void> dispose() async {
    await _medicationsController.close();
    await _todayController.close();
  }

  @override
  Stream<MedicationsResult> watchMedications({required String spaceId}) {
    medicationsWatchCalls++;
    lastMedicationsSpaceId = spaceId;
    return _medicationsStream();
  }

  Stream<MedicationsResult> _medicationsStream() async* {
    final gate = medicationsStreamGate;
    if (gate != null) {
      await gate.future;
    }
    yield medicationsResult ?? MedicationsLoaded(medications.values.toList());
    yield* _medicationsController.stream;
  }

  @override
  Stream<DosesResult> watchTodayDoses({
    required String spaceId,
    required String localDate,
  }) {
    todayWatchCalls++;
    lastWatchSpaceId = spaceId;
    lastWatchLocalDate = localDate;
    return _todayStream();
  }

  Stream<DosesResult> _todayStream() async* {
    final gate = todayStreamGate;
    if (gate != null) {
      await gate.future;
    }
    yield todayResult;
    yield* _todayController.stream;
  }

  @override
  Future<DosePageResult> fetchHistoryDoses({
    required String spaceId,
    required String todayLocalDate,
    int pageSize = 20,
    DosePageToken? pageToken,
  }) async {
    historyCalls++;
    final call = historyCalls;
    historyTokens.add(pageToken);
    lastHistoryPageSize = pageSize;
    lastHistoryTodayLocalDate = todayLocalDate;
    final pending = historyPending;
    if (pending != null) {
      await pending.future;
    }
    return historyResultsByCall[call] ?? historyResult;
  }

  @override
  Future<MedicationResult> fetchMedication({
    required String spaceId,
    required String medicationId,
  }) async {
    medicationFetchCalls++;
    medicationFetchedIds.add(medicationId);
    final pending = medicationPending;
    if (pending != null) {
      await pending.future;
    }
    final failure = medicationFailureCode;
    if (failure != null) {
      return MedicationFailed(failure);
    }
    return MedicationLoaded(medications[medicationId]);
  }

  @override
  Future<DosesResult> fetchMedicationDoses({
    required String spaceId,
    required String medicationId,
    int limit = 10,
  }) async {
    medicationDosesCalls++;
    lastMedicationDosesMedicationId = medicationId;
    lastMedicationDosesLimit = limit;
    final pending = medicationDosesPending;
    if (pending != null) {
      await pending.future;
    }
    final override = medicationDosesResult;
    if (override != null) {
      return override;
    }
    final failure = medicationDosesFailureCode;
    if (failure != null) {
      return DosesFailed(failure);
    }
    return DosesLoaded(medicationDoses[medicationId] ?? const <Dose>[]);
  }

  @override
  Future<SaveMedicationResult> createMedication({
    required String spaceId,
    required String createdByUid,
    required MedicationDraft draft,
  }) async {
    createCalls++;
    lastCreateSpaceId = spaceId;
    lastCreateCreatedByUid = createdByUid;
    lastCreateDraft = draft;
    final pending = createPending;
    if (pending != null) {
      await pending.future;
    }
    final failure = createFailureCode;
    if (failure != null) {
      return MedicationSaveFailed(failure);
    }
    final id = createdMedicationId;
    medications[id] = Medication(
      id: id,
      recipientId: draft.recipientId,
      name: draft.name,
      prescribedDosage: draft.prescribedDosage,
      instructions: draft.instructions,
      status: draft.status,
      caregiverUids: draft.caregiverUids,
      schedules: draft.schedules,
      createdByUid: createdByUid,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    );
    emitMedications(MedicationsLoaded(medications.values.toList()));
    return MedicationSaved(medicationId: id);
  }

  @override
  Future<SaveMedicationResult> updateMedication({
    required String spaceId,
    required Medication existing,
    required MedicationDraft draft,
  }) async {
    updateCalls++;
    lastUpdateSpaceId = spaceId;
    lastUpdateExisting = existing;
    lastUpdateDraft = draft;
    final pending = updatePending;
    if (pending != null) {
      await pending.future;
    }
    final failure = updateFailureCode;
    if (failure != null) {
      return MedicationSaveFailed(failure);
    }
    medications[existing.id] = Medication(
      id: existing.id,
      recipientId: draft.recipientId,
      name: draft.name,
      prescribedDosage: draft.prescribedDosage,
      instructions: draft.instructions,
      startDate: existing.startDate,
      endDate: existing.endDate,
      photoPath: existing.photoPath,
      status: draft.status,
      caregiverUids: draft.caregiverUids,
      schedules: draft.schedules,
      createdByUid: existing.createdByUid,
      createdAt: existing.createdAt,
      updatedAt: DateTime.utc(2026, 1, 2),
    );
    emitMedications(MedicationsLoaded(medications.values.toList()));
    return MedicationSaved(medicationId: existing.id);
  }

  @override
  Future<ConfirmDoseResult> confirmDose({
    required String spaceId,
    required String doseId,
  }) async {
    confirmCalls++;
    lastConfirmSpaceId = spaceId;
    lastConfirmDoseId = doseId;
    confirmedDoseIds.add(doseId);
    final pending = confirmPending;
    if (pending != null) {
      await pending.future;
    }
    final failure = confirmFailures[doseId] ?? confirmFailureCode;
    if (failure != null) {
      return ConfirmDoseFailed(failure);
    }
    final updatedToday = _markTaken(todayResult, doseId);
    if (updatedToday != null) {
      if (emitTodayOnConfirm) {
        emitToday(updatedToday);
      } else {
        todayResult = updatedToday;
      }
    }
    for (final entry in medicationDoses.entries) {
      final updated = _markTaken(DosesLoaded(entry.value), doseId);
      if (updated is DosesLoaded) {
        medicationDoses[entry.key] = updated.doses;
      }
    }
    return ConfirmDoseSuccess(doseId: doseId);
  }

  DosesResult? _markTaken(DosesResult result, String doseId) {
    if (result is! DosesLoaded) {
      return null;
    }
    var changed = false;
    final updated = <Dose>[];
    for (final dose in result.doses) {
      if (dose.id == doseId && dose.status == DoseStatus.pending) {
        changed = true;
        updated.add(
          dose.copyWith(
            status: DoseStatus.taken,
            confirmedByUid: confirmerUid,
            confirmedAt: confirmedAt,
          ),
        );
      } else {
        updated.add(dose);
      }
    }
    if (!changed) {
      return null;
    }
    return DosesLoaded(updated);
  }
}
