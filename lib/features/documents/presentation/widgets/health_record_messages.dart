import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/features/documents/domain/entities/health_record.dart';
import 'package:app_medicament/features/documents/domain/repositories/health_record_repository.dart';
import 'package:app_medicament/features/documents/domain/value_objects/health_record_draft.dart';
import 'package:material_ui/material_ui.dart';

String healthRecordCategoryLabel(
  AppLocalizations l10n,
  HealthRecordCategory category,
) {
  return switch (category) {
    HealthRecordCategory.prescription => l10n.healthRecordsCategoryPrescription,
    HealthRecordCategory.doctorNote => l10n.healthRecordsCategoryDoctorNote,
    HealthRecordCategory.medicalHistory =>
      l10n.healthRecordsCategoryMedicalHistory,
    HealthRecordCategory.other => l10n.healthRecordsCategoryOther,
  };
}

IconData healthRecordCategoryIcon(HealthRecordCategory category) {
  return switch (category) {
    HealthRecordCategory.prescription => Icons.medication_outlined,
    HealthRecordCategory.doctorNote => Icons.description_outlined,
    HealthRecordCategory.medicalHistory => Icons.history_outlined,
    HealthRecordCategory.other => Icons.folder_outlined,
  };
}

String healthRecordFailureMessage(
  AppLocalizations l10n,
  HealthRecordFailureCode code,
) {
  return switch (code) {
    HealthRecordFailureCode.invalidInput => l10n.healthRecordErrorInvalidInput,
    HealthRecordFailureCode.invalidFile => l10n.healthRecordErrorInvalidFile,
    HealthRecordFailureCode.invalidData => l10n.healthRecordErrorInvalidData,
    HealthRecordFailureCode.permissionDenied =>
      l10n.healthRecordErrorPermissionDenied,
    HealthRecordFailureCode.unauthenticated =>
      l10n.healthRecordErrorUnauthenticated,
    HealthRecordFailureCode.notFound => l10n.healthRecordErrorNotFound,
    HealthRecordFailureCode.unavailable => l10n.healthRecordErrorUnavailable,
    HealthRecordFailureCode.unknown => l10n.healthRecordErrorUnknown,
  };
}

String healthRecordTitleErrorMessage(
  AppLocalizations l10n,
  HealthRecordTextError error,
) {
  return switch (error) {
    HealthRecordTextError.required => l10n.healthDocumentTitleRequired,
    HealthRecordTextError.tooLong => l10n.healthDocumentTitleTooLong,
  };
}

/// Friendly inline document error message announced to screen readers.
class HealthRecordErrorBanner extends StatelessWidget {
  const HealthRecordErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final error = theme.colorScheme.error;

    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: error.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(tokens.inputRadius),
          border: Border.all(color: error.withValues(alpha: 0.35)),
        ),
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(child: Icon(Icons.error_outline, color: error)),
              SizedBox(width: tokens.spacing.sm),
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(color: error),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

