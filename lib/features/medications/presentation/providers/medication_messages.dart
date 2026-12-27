import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:app_medicament/features/medications/domain/repositories/medication_repository.dart';
import 'package:app_medicament/features/medications/domain/value_objects/medication_draft.dart';

/// Maps member uids to display names for dose attribution and avatars.
Map<String, String> memberNamesFrom(MembersResult? result) {
  if (result is! MembersLoaded) {
    return const <String, String>{};
  }
  return <String, String>{
    for (final member in result.members) member.uid: member.displayName,
  };
}

String medicationFailureMessage(
  AppLocalizations l10n,
  MedicationFailureCode code,
) {
  return switch (code) {
    MedicationFailureCode.invalidInput => l10n.medicationErrorInvalidInput,
    MedicationFailureCode.invalidData => l10n.medicationErrorInvalidData,
    MedicationFailureCode.permissionDenied =>
      l10n.medicationErrorPermissionDenied,
    MedicationFailureCode.unauthenticated =>
      l10n.medicationErrorUnauthenticated,
    MedicationFailureCode.notFound => l10n.medicationErrorNotFound,
    MedicationFailureCode.doseNotPending => l10n.medicationErrorDoseNotPending,
    MedicationFailureCode.unavailable => l10n.medicationErrorUnavailable,
    MedicationFailureCode.unknown => l10n.medicationErrorUnknown,
  };
}

String medicationTextErrorMessage(
  AppLocalizations l10n,
  MedicationTextError error, {
  required bool isName,
  required bool isDosage,
}) {
  return switch (error) {
    MedicationTextError.required =>
      isName
          ? l10n.medicationNameRequired
          : isDosage
          ? l10n.medicationDosageRequired
          : l10n.medicationErrorInvalidInput,
    MedicationTextError.tooLong =>
      isName
          ? l10n.medicationNameTooLong
          : isDosage
          ? l10n.medicationDosageTooLong
          : l10n.medicationInstructionsTooLong,
  };
}

String medicationCaregiverErrorMessage(
  AppLocalizations l10n,
  MedicationCaregiverError error,
) {
  return switch (error) {
    MedicationCaregiverError.required => l10n.medicationCaregiversRequired,
    MedicationCaregiverError.limit => l10n.medicationCaregiversLimit,
  };
}

String medicationSchedulePlanErrorMessage(
  AppLocalizations l10n,
  MedicationSchedulePlanError error,
) {
  return switch (error) {
    MedicationSchedulePlanError.required => l10n.medicationScheduleRequired,
    MedicationSchedulePlanError.timeInvalid => l10n.medicationTimeRequired,
    MedicationSchedulePlanError.weekdaysRequired =>
      l10n.medicationWeekdaysRequired,
    MedicationSchedulePlanError.duplicate => l10n.medicationScheduleDuplicate,
    MedicationSchedulePlanError.limit => l10n.medicationScheduleLimit,
  };
}

String weekdayLabel(AppLocalizations l10n, int day) {
  return switch (day) {
    DateTime.monday => l10n.weekdayMon,
    DateTime.tuesday => l10n.weekdayTue,
    DateTime.wednesday => l10n.weekdayWed,
    DateTime.thursday => l10n.weekdayThu,
    DateTime.friday => l10n.weekdayFri,
    DateTime.saturday => l10n.weekdaySat,
    DateTime.sunday => l10n.weekdaySun,
    _ => l10n.medicationErrorInvalidData,
  };
}
