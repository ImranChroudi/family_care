import 'package:freezed_annotation/freezed_annotation.dart';

part 'medication.freezed.dart';

/// Medication status from docs/DATABASE.md.
enum MedicationStatus {
  active,
  paused,
  ended,
  unknown;

  static MedicationStatus fromWireValue(Object? value) => switch (value) {
    'active' => MedicationStatus.active,
    'paused' => MedicationStatus.paused,
    'ended' => MedicationStatus.ended,
    _ => MedicationStatus.unknown,
  };

  String toWireValue() => switch (this) {
    MedicationStatus.active => 'active',
    MedicationStatus.paused => 'paused',
    MedicationStatus.ended => 'ended',
    MedicationStatus.unknown => 'active',
  };
}

/// Recurrence of an embedded medication schedule.
enum ScheduleRecurrence {
  daily,
  weekdays;

  static ScheduleRecurrence? fromWireValue(Object? value) => switch (value) {
    'daily' => ScheduleRecurrence.daily,
    'weekdays' => ScheduleRecurrence.weekdays,
    _ => null,
  };

  String toWireValue() => switch (this) {
    ScheduleRecurrence.daily => 'daily',
    ScheduleRecurrence.weekdays => 'weekdays',
  };
}

/// One embedded schedule inside a medication document.
@freezed
abstract class MedicationSchedule with _$MedicationSchedule {
  const factory MedicationSchedule({
    required String id,
    required String localTime,
    required ScheduleRecurrence recurrenceType,
    @Default(<int>[]) List<int> weekdays,
    required DateTime startDate,
    DateTime? endDate,
    required bool active,
  }) = _MedicationSchedule;
}

/// A medication document with embedded schedules.
@freezed
abstract class Medication with _$Medication {
  const Medication._();

  const factory Medication({
    required String id,
    required String recipientId,
    required String name,
    required String prescribedDosage,
    String? instructions,
    DateTime? startDate,
    DateTime? endDate,
    String? photoPath,
    required MedicationStatus status,
    required List<String> caregiverUids,
    required List<MedicationSchedule> schedules,
    required String createdByUid,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Medication;

  bool get isActive => status == MedicationStatus.active;

  List<MedicationSchedule> get activeSchedules =>
      schedules.where((schedule) => schedule.active).toList();
}
