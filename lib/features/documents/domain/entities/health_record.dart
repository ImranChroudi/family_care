import 'package:app_medicament/features/documents/domain/entities/health_record_file.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'health_record.freezed.dart';

/// Document categories stored on a health record.
enum HealthRecordCategory {
  prescription('prescription'),
  doctorNote('doctor_note'),
  medicalHistory('medical_history'),
  other('other');

  const HealthRecordCategory(this.wireValue);

  final String wireValue;

  static HealthRecordCategory? fromWireValue(Object? value) => switch (value) {
    'prescription' => HealthRecordCategory.prescription,
    'doctor_note' => HealthRecordCategory.doctorNote,
    'medical_history' => HealthRecordCategory.medicalHistory,
    'other' => HealthRecordCategory.other,
    _ => null,
  };
}

/// A health record stored under `spaces/{spaceId}/healthRecords`.
@freezed
abstract class HealthRecord with _$HealthRecord {
  const factory HealthRecord({
    required String id,
    required String recipientId,
    required String title,
    required HealthRecordCategory category,
    required List<HealthRecordFile> files,
    required String createdByUid,
    String? appointmentId,
    DateTime? recordDate,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _HealthRecord;

  const HealthRecord._();

  HealthRecordFile? get primaryFile => files.isEmpty ? null : files.first;
}
