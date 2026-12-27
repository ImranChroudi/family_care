import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/time/recipient_time.dart';
import 'package:app_medicament/core/widgets/initials_avatar.dart';
import 'package:app_medicament/core/widgets/status_chip.dart';
import 'package:app_medicament/features/medications/domain/entities/dose.dart';
import 'package:app_medicament/features/medications/domain/repositories/medication_repository.dart';
import 'package:app_medicament/features/medications/presentation/providers/medication_messages.dart';
import 'package:app_medicament/features/medications/presentation/widgets/medication_error_banner.dart';
import 'package:app_medicament/features/medications/presentation/widgets/status_mapping.dart';
import 'package:material_ui/material_ui.dart';

/// One dose row: name, exact dosage, time, status chip, caregivers, and an
/// optional Confirm action for pending doses. Never treats a dose as taken
/// before the server confirms it.
class DoseCard extends StatelessWidget {
  const DoseCard({
    super.key,
    required this.dose,
    required this.timeZone,
    required this.memberNames,
    this.instructions,
    this.onTap,
    this.onConfirm,
    this.isConfirming = false,
    this.confirmFailureCode,
    this.showMedicationName = true,
    this.showDate = false,
  });

  final Dose dose;
  final String timeZone;
  final Map<String, String> memberNames;
  final String? instructions;
  final VoidCallback? onTap;
  final VoidCallback? onConfirm;
  final bool isConfirming;
  final MedicationFailureCode? confirmFailureCode;
  final bool showMedicationName;
  final bool showDate;

  static Key cardKey(String doseId) => ValueKey('dose_card_$doseId');
  static Key confirmButtonKey(String doseId) =>
      ValueKey('confirm_dose_$doseId');
  static Key confirmErrorKey(String doseId) =>
      ValueKey('confirm_dose_error_$doseId');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final failureCode = confirmFailureCode;
    final instructionText = instructions;
    final showConfirmAction =
        onConfirm != null && dose.status == DoseStatus.pending;

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showMedicationName) ...[
                    Text(
                      dose.medicationName,
                      style: theme.textTheme.titleMedium,
                    ),
                    SizedBox(height: tokens.spacing.xs),
                  ],
                  Text(
                    dose.prescribedDosage,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: tokens.spacing.sm),
            StatusChip(status: doseAppStatus(dose.status)),
          ],
        ),
        if (instructionText != null && instructionText.trim().isNotEmpty) ...[
          SizedBox(height: tokens.spacing.sm),
          Text(
            instructionText,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
        SizedBox(height: tokens.spacing.sm),
        _DoseTimeLine(dose: dose, timeZone: timeZone, showDate: showDate),
        if (dose.caregiverUids.isNotEmpty) ...[
          SizedBox(height: tokens.spacing.sm),
          _CaregiverAvatars(
            caregiverUids: dose.caregiverUids,
            memberNames: memberNames,
          ),
        ],
        _ConfirmedByLine(
          dose: dose,
          timeZone: timeZone,
          memberNames: memberNames,
        ),
      ],
    );

    return Card(
      key: DoseCard.cardKey(dose.id),
      // Keep the confirm action outside the InkWell so repeated taps on a
      // disabled button cannot fall through and open the details page.
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (onTap == null)
              details
            else
              InkWell(
                borderRadius: BorderRadius.circular(tokens.cardRadius),
                onTap: onTap,
                child: details,
              ),
            if (showConfirmAction) ...[
              SizedBox(height: tokens.spacing.md),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton.tonalIcon(
                  key: DoseCard.confirmButtonKey(dose.id),
                  onPressed: isConfirming ? null : onConfirm,
                  icon: isConfirming
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: Text(
                    isConfirming
                        ? l10n.medicationsConfirming
                        : l10n.medicationsConfirm,
                  ),
                ),
              ),
            ],
            if (failureCode != null) ...[
              SizedBox(height: tokens.spacing.sm),
              MedicationErrorBanner(
                key: DoseCard.confirmErrorKey(dose.id),
                message: medicationFailureMessage(l10n, failureCode),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DoseTimeLine extends StatelessWidget {
  const _DoseTimeLine({
    required this.dose,
    required this.timeZone,
    required this.showDate,
  });

  final Dose dose;
  final String timeZone;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = AppThemeExtension.of(context);
    final materialL10n = MaterialLocalizations.of(context);
    final local = recipientLocalTime(dose.scheduledAt, timeZone);
    final timeLabel = materialL10n.formatTimeOfDay(
      TimeOfDay(hour: local.hour, minute: local.minute),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final date = _parseLocalDate(dose.localDate);
    final dateLabel = date == null ? null : materialL10n.formatMediumDate(date);

    return Row(
      children: [
        ExcludeSemantics(
          child: Icon(
            Icons.schedule,
            size: 20,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        SizedBox(width: tokens.spacing.xs),
        Flexible(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: tokens.spacing.xs,
            runSpacing: tokens.spacing.xs,
            children: [
              if (showDate && dateLabel != null)
                Text(dateLabel, style: theme.textTheme.bodyMedium),
              Text(timeLabel, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class _CaregiverAvatars extends StatelessWidget {
  const _CaregiverAvatars({
    required this.caregiverUids,
    required this.memberNames,
  });

  final List<String> caregiverUids;
  final Map<String, String> memberNames;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);

    return Wrap(
      spacing: tokens.spacing.xs,
      runSpacing: tokens.spacing.xs,
      children: [
        for (final uid in caregiverUids)
          Tooltip(
            message: memberNames[uid] ?? l10n.medicationsUnknownMember,
            child: InitialsAvatar(
              name: memberNames[uid] ?? '',
              semanticLabel: memberNames[uid] ?? l10n.medicationsUnknownMember,
              size: 32,
            ),
          ),
      ],
    );
  }
}

class _ConfirmedByLine extends StatelessWidget {
  const _ConfirmedByLine({
    required this.dose,
    required this.timeZone,
    required this.memberNames,
  });

  final Dose dose;
  final String timeZone;
  final Map<String, String> memberNames;

  @override
  Widget build(BuildContext context) {
    if (dose.status != DoseStatus.taken) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final confirmedByUid = dose.confirmedByUid;
    final name = confirmedByUid == null ? null : memberNames[confirmedByUid];
    final confirmedAt = dose.confirmedAt;
    final time = confirmedAt == null
        ? null
        : _formatConfirmedTime(context, confirmedAt);

    final String message;
    if (name == null) {
      message = time == null
          ? l10n.medicationsConfirmedByUnknownNoTime
          : l10n.medicationsConfirmedByUnknown(time);
    } else {
      message = time == null
          ? l10n.medicationsConfirmedByNoTime(name)
          : l10n.medicationsConfirmedBy(name, time);
    }

    return Padding(
      padding: EdgeInsets.only(top: tokens.spacing.sm),
      child: Text(message, style: theme.textTheme.bodyMedium),
    );
  }

  String _formatConfirmedTime(BuildContext context, DateTime instant) {
    final local = recipientLocalTime(instant, timeZone);
    return MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: local.hour, minute: local.minute),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
  }
}

DateTime? _parseLocalDate(String value) {
  final parts = value.split('-');
  if (parts.length != 3) {
    return null;
  }
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) {
    return null;
  }
  return DateTime(year, month, day);
}
