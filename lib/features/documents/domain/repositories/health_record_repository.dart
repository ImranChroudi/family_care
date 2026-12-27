import 'dart:typed_data';

import 'package:app_medicament/features/documents/domain/entities/health_record.dart';
import 'package:app_medicament/features/documents/domain/value_objects/health_record_draft.dart';

/// Friendly failure categories mapped from Firestore and Storage errors.
enum HealthRecordFailureCode {
  invalidInput,
  invalidFile,
  invalidData,
  permissionDenied,
  unauthenticated,
  notFound,
  unavailable,
  unknown,
}

sealed class HealthRecordsResult {
  const HealthRecordsResult();
}

final class HealthRecordsLoaded extends HealthRecordsResult {
  const HealthRecordsLoaded(this.records);

  final List<HealthRecord> records;
}

final class HealthRecordsFailed extends HealthRecordsResult {
  const HealthRecordsFailed(this.code);

  final HealthRecordFailureCode code;
}

sealed class HealthRecordMutationResult {
  const HealthRecordMutationResult();
}

final class HealthRecordMutationSuccess extends HealthRecordMutationResult {
  const HealthRecordMutationSuccess();
}

final class HealthRecordMutationFailed extends HealthRecordMutationResult {
  const HealthRecordMutationFailed(this.code);

  final HealthRecordFailureCode code;
}

sealed class HealthFileReadResult {
  const HealthFileReadResult();
}

final class HealthFileReadLoaded extends HealthFileReadResult {
  const HealthFileReadLoaded(this.bytes);

  final Uint8List bytes;
}

final class HealthFileReadFailed extends HealthFileReadResult {
  const HealthFileReadFailed(this.code);

  final HealthRecordFailureCode code;
}

/// Health records and their private Storage files. Screens never call Firebase.
abstract interface class HealthRecordRepository {
  Stream<HealthRecordsResult> watchHealthRecords({required String spaceId});

  /// Uploads the Storage file first, then creates the health record. If the
  /// record write fails, the uploaded file is deleted.
  Future<HealthRecordMutationResult> createDocument({
    required String spaceId,
    required String createdByUid,
    required HealthRecordDraft draft,
    required PickedHealthDocument document,
  });

  /// Deletes the health record first, then its Storage file(s).
  Future<HealthRecordMutationResult> deleteRecord({
    required String spaceId,
    required HealthRecord record,
  });

  /// Reads file bytes through the authenticated SDK (never a download URL).
  Future<HealthFileReadResult> readFile({required String storagePath});
}
