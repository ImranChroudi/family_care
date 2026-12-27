import 'package:app_medicament/features/medications/domain/entities/medication.dart';

/// Field-level validation errors for medication text fields.
enum MedicationTextError { required, tooLong }

/// Field-level validation errors for the caregiver selection.
enum MedicationCaregiverError { required, limit }

/// Field-level validation errors for one schedule row.
enum MedicationTimeError { required, weekdaysRequired }

/// Plan-level validation errors for the schedule list.
enum MedicationSchedulePlanError {
  required,
  timeInvalid,
  weekdaysRequired,
  duplicate,
  limit,
}

/// One schedule row edited in the medication form. [existingScheduleId] points
/// to the active schedule it came from, or is null for a newly added row.
class MedicationTimeInput {
  const MedicationTimeInput({
    this.existingScheduleId,
    required this.localTime,
    required this.recurrenceType,
    this.weekdays = const [],
  });

  final String? existingScheduleId;
  final String localTime;
  final ScheduleRecurrence recurrenceType;
  final List<int> weekdays;

  List<int> get normalizedWeekdays {
    if (recurrenceType != ScheduleRecurrence.weekdays) {
      return const [];
    }
    final unique = weekdays.toSet().toList()..sort();
    return unique;
  }
}

/// Values saved for a medication create or update.
class MedicationDraft {
  const MedicationDraft({
    required this.recipientId,
    required this.name,
    required this.prescribedDosage,
    required this.instructions,
    required this.status,
    required this.caregiverUids,
    required this.schedules,
  });

  final String recipientId;
  final String name;
  final String prescribedDosage;
  final String? instructions;
  final MedicationStatus status;
  final List<String> caregiverUids;
  final List<MedicationSchedule> schedules;
}

/// Result of applying schedule edits to the existing embedded schedules.
class MedicationSchedulePlan {
  const MedicationSchedulePlan({
    required this.schedules,
    required this.newScheduleCount,
  });

  final List<MedicationSchedule> schedules;
  final int newScheduleCount;
}

/// Pure validation and schedule-edit rules for the medication form.
abstract final class MedicationRules {
  static const int maxNameLength = 120;
  static const int maxDosageLength = 120;
  static const int maxInstructionsLength = 500;
  static const int maxCaregivers = 5;
  static const int maxSchedules = 4;

  static final RegExp _timePattern = RegExp(r'^([01][0-9]|2[0-3]):[0-5][0-9]$');

  static MedicationTextError? validateName(String? raw) {
    final value = raw ?? '';
    if (value.trim().isEmpty) {
      return MedicationTextError.required;
    }
    if (value.length > maxNameLength) {
      return MedicationTextError.tooLong;
    }
    return null;
  }

  static MedicationTextError? validateDosage(String? raw) {
    final value = raw ?? '';
    if (value.trim().isEmpty) {
      return MedicationTextError.required;
    }
    if (value.length > maxDosageLength) {
      return MedicationTextError.tooLong;
    }
    return null;
  }

  static MedicationTextError? validateInstructions(String? raw) {
    final value = raw ?? '';
    if (value.trim().isEmpty) {
      return null;
    }
    if (value.length > maxInstructionsLength) {
      return MedicationTextError.tooLong;
    }
    return null;
  }

  static MedicationCaregiverError? validateCaregivers(List<String> uids) {
    if (uids.isEmpty) {
      return MedicationCaregiverError.required;
    }
    if (uids.length > maxCaregivers) {
      return MedicationCaregiverError.limit;
    }
    return null;
  }

  static bool isValidLocalTime(String value) => _timePattern.hasMatch(value);

  static bool isValidWeekdays(List<int> weekdays) {
    if (weekdays.isEmpty) {
      return false;
    }
    final unique = weekdays.toSet();
    return unique.length == weekdays.length &&
        unique.every((day) => day >= 1 && day <= 7);
  }

  static MedicationTimeError? validateTimeInput(MedicationTimeInput input) {
    if (input.localTime.trim().isEmpty) {
      return MedicationTimeError.required;
    }
    if (!isValidLocalTime(input.localTime)) {
      return MedicationTimeError.required;
    }
    if (input.recurrenceType == ScheduleRecurrence.weekdays &&
        !isValidWeekdays(input.weekdays)) {
      return MedicationTimeError.weekdaysRequired;
    }
    return null;
  }

  static MedicationSchedulePlanError? validateScheduleInputs({
    required List<MedicationSchedule> existingSchedules,
    required List<MedicationTimeInput> inputs,
  }) {
    if (inputs.isEmpty) {
      return MedicationSchedulePlanError.required;
    }
    final seenKeys = <String>{};
    var newScheduleCount = 0;
    final usedExistingIds = <String>{};

    for (final input in inputs) {
      if (validateTimeInput(input) != null) {
        if (input.localTime.trim().isEmpty ||
            !isValidLocalTime(input.localTime)) {
          return MedicationSchedulePlanError.timeInvalid;
        }
        return MedicationSchedulePlanError.weekdaysRequired;
      }

      final normalizedDays = input.normalizedWeekdays;
      final key =
          '${input.localTime}|${input.recurrenceType.name}|${normalizedDays.join(",")}';
      if (!seenKeys.add(key)) {
        return MedicationSchedulePlanError.duplicate;
      }

      final existingId = input.existingScheduleId;
      final existing = _findSchedule(existingSchedules, existingId);
      final reusesExisting =
          existing != null &&
          existing.active &&
          usedExistingIds.add(existing.id) &&
          _matchesIgnoringActive(existing, input);
      if (!reusesExisting) {
        newScheduleCount++;
      }
    }

    if (existingSchedules.length + newScheduleCount > maxSchedules) {
      return MedicationSchedulePlanError.limit;
    }
    return null;
  }

  /// Applies the schedule edit rules from docs/DATABASE.md: unchanged active
  /// schedules are kept as-is, changed or removed schedules become inactive,
  /// and new/changed times are appended with a new id. History is never
  /// rewritten or deleted.
  static MedicationSchedulePlan planSchedules({
    required List<MedicationSchedule> existingSchedules,
    required List<MedicationTimeInput> inputs,
    required DateTime now,
    required String Function(int index) newId,
  }) {
    final keptIds = <String>{};
    final newSchedules = <MedicationSchedule>[];

    for (var index = 0; index < inputs.length; index++) {
      final input = inputs[index];
      final existingId = input.existingScheduleId;
      final existing = _findSchedule(existingSchedules, existingId);
      if (existing != null &&
          existing.active &&
          !keptIds.contains(existing.id) &&
          _matchesIgnoringActive(existing, input)) {
        keptIds.add(existing.id);
        continue;
      }

      newSchedules.add(
        MedicationSchedule(
          id: newId(index),
          localTime: input.localTime,
          recurrenceType: input.recurrenceType,
          weekdays: input.normalizedWeekdays,
          startDate: now.toUtc(),
          active: true,
        ),
      );
    }

    final schedules = <MedicationSchedule>[
      for (final schedule in existingSchedules)
        if (keptIds.contains(schedule.id))
          schedule
        else if (schedule.active)
          schedule.copyWith(active: false)
        else
          schedule,
      ...newSchedules,
    ];

    return MedicationSchedulePlan(
      schedules: schedules,
      newScheduleCount: newSchedules.length,
    );
  }

  static MedicationSchedule? _findSchedule(
    List<MedicationSchedule> schedules,
    String? id,
  ) {
    if (id == null) {
      return null;
    }
    for (final schedule in schedules) {
      if (schedule.id == id) {
        return schedule;
      }
    }
    return null;
  }

  static bool _matchesIgnoringActive(
    MedicationSchedule schedule,
    MedicationTimeInput input,
  ) {
    if (schedule.localTime != input.localTime ||
        schedule.recurrenceType != input.recurrenceType) {
      return false;
    }
    if (input.recurrenceType == ScheduleRecurrence.daily) {
      return true;
    }
    final existingDays = schedule.weekdays.toSet().toList()..sort();
    final inputDays = input.normalizedWeekdays;
    if (existingDays.length != inputDays.length) {
      return false;
    }
    for (var i = 0; i < existingDays.length; i++) {
      if (existingDays[i] != inputDays[i]) {
        return false;
      }
    }
    return true;
  }

  /// Text values are stored verbatim: trim only to detect an empty optional
  /// field, never to rewrite dosage or instructions.
  static String? normalizedOptionalInstructions(String? raw) {
    final value = raw ?? '';
    return value.trim().isEmpty ? null : value;
  }
}
