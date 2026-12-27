import 'package:app_medicament/features/medications/domain/entities/dose.dart';
import 'package:app_medicament/features/medications/domain/entities/medication.dart';
import 'package:app_medicament/features/medications/domain/value_objects/medication_draft.dart';

/// Friendly failure categories mapped from Firestore and callable errors.
enum MedicationFailureCode {
  invalidInput,
  invalidData,
  permissionDenied,
  unauthenticated,
  notFound,
  doseNotPending,
  unavailable,
  unknown,
}

/// Opaque pagination cursor for History; only the data layer inspects it.
abstract interface class DosePageToken {}

sealed class DosesResult {
  const DosesResult();
}

final class DosesLoaded extends DosesResult {
  const DosesLoaded(this.doses);

  final List<Dose> doses;
}

final class DosesFailed extends DosesResult {
  const DosesFailed(this.code);

  final MedicationFailureCode code;
}

sealed class MedicationsResult {
  const MedicationsResult();
}

final class MedicationsLoaded extends MedicationsResult {
  const MedicationsLoaded(this.medications);

  final List<Medication> medications;
}

final class MedicationsFailed extends MedicationsResult {
  const MedicationsFailed(this.code);

  final MedicationFailureCode code;
}

sealed class DosePageResult {
  const DosePageResult();
}

final class DosePageLoaded extends DosePageResult {
  const DosePageLoaded({
    required this.doses,
    required this.hasMore,
    this.nextPageToken,
  });

  final List<Dose> doses;
  final bool hasMore;
  final DosePageToken? nextPageToken;
}

final class DosePageFailed extends DosePageResult {
  const DosePageFailed(this.code);

  final MedicationFailureCode code;
}

sealed class MedicationResult {
  const MedicationResult();
}

final class MedicationLoaded extends MedicationResult {
  const MedicationLoaded(this.medication);

  /// Null when the medication does not exist or was not found.
  final Medication? medication;
}

final class MedicationFailed extends MedicationResult {
  const MedicationFailed(this.code);

  final MedicationFailureCode code;
}

sealed class SaveMedicationResult {
  const SaveMedicationResult();
}

final class MedicationSaved extends SaveMedicationResult {
  const MedicationSaved({required this.medicationId});

  final String medicationId;
}

final class MedicationSaveFailed extends SaveMedicationResult {
  const MedicationSaveFailed(this.code);

  final MedicationFailureCode code;
}

sealed class ConfirmDoseResult {
  const ConfirmDoseResult();
}

final class ConfirmDoseSuccess extends ConfirmDoseResult {
  const ConfirmDoseSuccess({required this.doseId});

  final String doseId;
}

final class ConfirmDoseFailed extends ConfirmDoseResult {
  const ConfirmDoseFailed(this.code);

  final MedicationFailureCode code;
}

abstract interface class MedicationRepository {
  /// Live medication documents for the space, so added medications appear
  /// immediately even before any dose exists.
  Stream<MedicationsResult> watchMedications({required String spaceId});

  /// Live today doses for the recipient's local date, bounded by a limit.
  Stream<DosesResult> watchTodayDoses({
    required String spaceId,
    required String localDate,
  });

  /// Cursor-paginated doses before [todayLocalDate], newest first.
  Future<DosePageResult> fetchHistoryDoses({
    required String spaceId,
    required String todayLocalDate,
    int pageSize,
    DosePageToken? pageToken,
  });

  Future<MedicationResult> fetchMedication({
    required String spaceId,
    required String medicationId,
  });

  /// Most recent doses for one medication, bounded by [limit].
  Future<DosesResult> fetchMedicationDoses({
    required String spaceId,
    required String medicationId,
    int limit,
  });

  Future<SaveMedicationResult> createMedication({
    required String spaceId,
    required String createdByUid,
    required MedicationDraft draft,
  });

  Future<SaveMedicationResult> updateMedication({
    required String spaceId,
    required Medication existing,
    required MedicationDraft draft,
  });

  Future<ConfirmDoseResult> confirmDose({
    required String spaceId,
    required String doseId,
  });
}
