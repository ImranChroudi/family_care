/// Field-level validation errors for appointment text fields.
enum AppointmentTextError { required, tooLong }

/// Field-level validation errors for the accompanying caregiver selection.
enum AppointmentCaregiverError { required, limit }

/// Values saved when an appointment is created.
class AppointmentDraft {
  const AppointmentDraft({
    required this.recipientId,
    required this.title,
    required this.startsAt,
    required this.timeZone,
    required this.caregiverUids,
    this.clinicianName,
    this.location,
    this.notes,
  });

  final String recipientId;
  final String title;
  final DateTime startsAt;
  final String timeZone;
  final List<String> caregiverUids;
  final String? clinicianName;
  final String? location;
  final String? notes;
}

/// Pure validation rules shared by the appointment form and its tests.
abstract final class AppointmentRules {
  static const int maxTitleLength = 120;
  static const int maxClinicianNameLength = 120;
  static const int maxLocationLength = 200;
  static const int maxNotesLength = 1000;
  static const int maxCaregivers = 5;

  static AppointmentTextError? validateTitle(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) {
      return AppointmentTextError.required;
    }
    if (value.length > maxTitleLength) {
      return AppointmentTextError.tooLong;
    }
    return null;
  }

  static AppointmentTextError? validateOptional(
    String? raw, {
    required int maxLength,
  }) {
    final value = raw?.trim() ?? '';
    if (value.length > maxLength) {
      return AppointmentTextError.tooLong;
    }
    return null;
  }

  static AppointmentCaregiverError? validateCaregivers(Iterable<String> uids) {
    final unique = uids.toSet();
    if (unique.isEmpty) {
      return AppointmentCaregiverError.required;
    }
    if (unique.length > maxCaregivers) {
      return AppointmentCaregiverError.limit;
    }
    return null;
  }

  static String? normalizeOptional(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }
}
