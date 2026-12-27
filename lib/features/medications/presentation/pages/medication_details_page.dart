import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/time/recipient_time.dart';
import 'package:app_medicament/core/widgets/empty_state.dart';
import 'package:app_medicament/core/widgets/error_state.dart';
import 'package:app_medicament/core/widgets/initials_avatar.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/core/widgets/offline_banner.dart';
import 'package:app_medicament/core/widgets/status_chip.dart';
import 'package:app_medicament/features/care_space/domain/repositories/care_space_repository.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:app_medicament/features/medications/domain/entities/medication.dart';
import 'package:app_medicament/features/medications/domain/repositories/medication_repository.dart';
import 'package:app_medicament/features/medications/presentation/providers/medication_messages.dart';
import 'package:app_medicament/features/medications/presentation/providers/medication_providers.dart';
import 'package:app_medicament/features/medications/presentation/widgets/dose_card.dart';
import 'package:app_medicament/features/medications/presentation/widgets/medication_error_banner.dart';
import 'package:app_medicament/features/medications/presentation/widgets/status_mapping.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class MedicationDetailsPage extends ConsumerWidget {
  const MedicationDetailsPage({super.key, required this.medicationId});

  final String medicationId;

  static const Key pageKey = Key('medication_details_page');
  static const Key editButtonKey = Key('medication_details_edit');
  static const Key recentDosesRetryKey = Key('medication_recent_doses_retry');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final membership = session is SessionSignedIn ? session.membership : null;
    if (session is! SessionSignedIn || membership == null) {
      return const SizedBox.shrink();
    }
    final spaceId = membership.spaceId;
    final query = (spaceId: spaceId, medicationId: medicationId);
    final medicationAsync = ref.watch(medicationDetailsProvider(query));
    final recipientResult = ref
        .watch(careRecipientProvider((spaceId: spaceId, uid: session.user.uid)))
        .value;
    final recipient = switch (recipientResult) {
      RecipientLoaded(:final recipient) => recipient,
      _ => null,
    };
    final timeZone = recipient?.timeZone ?? defaultRecipientTimeZone;

    return Scaffold(
      key: pageKey,
      appBar: AppBar(title: Text(l10n.medicationDetailsTitle)),
      body: SafeArea(
        child: medicationAsync.when(
          loading: () => _DetailsLoading(),
          error: (_, _) => ErrorState(
            message: l10n.medicationLoadError,
            onRetry: () => ref.invalidate(medicationDetailsProvider(query)),
          ),
          data: (result) => switch (result) {
            MedicationFailed(:final code) => _DetailsLoadFailure(
              code: code,
              onRetry: () => ref.invalidate(medicationDetailsProvider(query)),
            ),
            MedicationLoaded(:final medication) =>
              medication == null
                  ? EmptyState(
                      icon: Icons.medication_outlined,
                      message: l10n.medicationNotFound,
                    )
                  : _MedicationDetailsBody(
                      spaceId: spaceId,
                      medication: medication,
                      timeZone: timeZone,
                      onEdit: () => _openEdit(
                        context,
                        ref,
                        spaceId: spaceId,
                        medication: medication,
                      ),
                    ),
          },
        ),
      ),
    );
  }

  Future<void> _openEdit(
    BuildContext context,
    WidgetRef ref, {
    required String spaceId,
    required Medication medication,
  }) async {
    final saved = await context.push<bool>(
      AppRoutes.medicationEditPath(medication.id),
    );
    if (saved == true && context.mounted) {
      ref.invalidate(
        medicationDetailsProvider((
          spaceId: spaceId,
          medicationId: medication.id,
        )),
      );
    }
  }
}

class _MedicationDetailsBody extends ConsumerWidget {
  const _MedicationDetailsBody({
    required this.spaceId,
    required this.medication,
    required this.timeZone,
    required this.onEdit,
  });

  final String spaceId;
  final Medication medication;
  final String timeZone;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final query = (spaceId: spaceId, medicationId: medication.id);
    final dosesAsync = ref.watch(medicationDosesProvider(query));
    final membersResult = ref.watch(spaceMembersProvider(spaceId)).value;
    final memberNames = memberNamesFrom(membersResult);
    final membersUnavailable =
        membersResult is MembersFailed &&
        membersResult.code == MemberFailureCode.unavailable;
    final dosesResult = dosesAsync.value;
    final dosesUnavailable =
        dosesResult is DosesFailed &&
        dosesResult.code == MedicationFailureCode.unavailable;
    final isOffline = membersUnavailable || dosesUnavailable;

    return SingleChildScrollView(
      padding: EdgeInsets.all(tokens.spacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isOffline) ...[
                const OfflineBanner(),
                SizedBox(height: tokens.spacing.md),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      medication.name,
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                  SizedBox(width: tokens.spacing.sm),
                  StatusChip(status: medicationAppStatus(medication.status)),
                ],
              ),
              SizedBox(height: tokens.spacing.md),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  key: MedicationDetailsPage.editButtonKey,
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l10n.medicationEdit),
                ),
              ),
              SizedBox(height: tokens.spacing.xl),
              _SectionTitle(l10n.medicationSectionPrescription),
              _PrescriptionCard(medication: medication, timeZone: timeZone),
              SizedBox(height: tokens.spacing.xl),
              _SectionTitle(l10n.medicationSectionSchedules),
              _SchedulesSection(schedules: medication.schedules),
              SizedBox(height: tokens.spacing.xl),
              _SectionTitle(l10n.medicationSectionCaregivers),
              _CaregiversSection(
                caregiverUids: medication.caregiverUids,
                memberNames: memberNames,
              ),
              SizedBox(height: tokens.spacing.xl),
              _SectionTitle(l10n.medicationSectionRecentDoses),
              _RecentDosesSection(
                query: query,
                dosesAsync: dosesAsync,
                timeZone: timeZone,
                memberNames: memberNames,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        bottom: AppThemeExtension.of(context).spacing.sm,
      ),
      child: Text(label, style: theme.textTheme.titleMedium),
    );
  }
}

class _PrescriptionCard extends StatelessWidget {
  const _PrescriptionCard({required this.medication, required this.timeZone});

  final Medication medication;
  final String timeZone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final instructions = medication.instructions;
    final startDate = medication.startDate;
    final endDate = medication.endDate;
    final materialL10n = MaterialLocalizations.of(context);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DetailRow(label: l10n.medicationNameLabel, value: medication.name),
            SizedBox(height: tokens.spacing.md),
            _DetailRow(
              label: l10n.medicationDosageLabel,
              value: medication.prescribedDosage,
            ),
            if (instructions != null && instructions.trim().isNotEmpty) ...[
              SizedBox(height: tokens.spacing.md),
              _DetailRow(
                label: l10n.medicationInstructionsLabel,
                value: instructions,
              ),
            ],
            if (startDate != null) ...[
              SizedBox(height: tokens.spacing.md),
              Text(
                l10n.medicationStartsOn(
                  materialL10n.formatMediumDate(
                    recipientLocalTime(startDate, timeZone),
                  ),
                ),
                style: theme.textTheme.bodyMedium,
              ),
            ],
            if (endDate != null) ...[
              SizedBox(height: tokens.spacing.xs),
              Text(
                l10n.medicationEndsOn(
                  materialL10n.formatMediumDate(
                    recipientLocalTime(endDate, timeZone),
                  ),
                ),
                style: theme.textTheme.bodyMedium,
              ),
            ],
            SizedBox(height: tokens.spacing.md),
            Text(l10n.medicationStatusLabel, style: theme.textTheme.bodyMedium),
            SizedBox(height: tokens.spacing.xs),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusChip(status: medicationAppStatus(medication.status)),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.bodyMedium),
        SizedBox(height: tokens.spacing.xs),
        Text(value, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}

class _SchedulesSection extends StatelessWidget {
  const _SchedulesSection({required this.schedules});

  final List<MedicationSchedule> schedules;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final schedule in schedules)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.spacing.sm),
            child: _ScheduleCard(schedule: schedule),
          ),
      ],
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.schedule});

  final MedicationSchedule schedule;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final statusColor = schedule.active
        ? tokens.statusColors.taken
        : tokens.statusColors.inactive;
    final statusLabel = schedule.active
        ? l10n.medicationScheduleActive
        : l10n.medicationScheduleInactive;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: tokens.spacing.sm,
              runSpacing: tokens.spacing.xs,
              children: [
                Text(
                  _formatTime(context, schedule.localTime),
                  style: theme.textTheme.titleMedium,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExcludeSemantics(
                      child: Icon(
                        schedule.active
                            ? Icons.check_circle
                            : Icons.block_outlined,
                        size: 18,
                        color: statusColor,
                      ),
                    ),
                    SizedBox(width: tokens.spacing.xs),
                    Text(
                      statusLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: tokens.spacing.xs),
            Wrap(
              spacing: tokens.spacing.xs,
              runSpacing: tokens.spacing.xs,
              children: [
                Text(
                  schedule.recurrenceType == ScheduleRecurrence.daily
                      ? l10n.medicationRecurrenceDaily
                      : l10n.medicationRecurrenceWeekdays,
                  style: theme.textTheme.bodyMedium,
                ),
                if (schedule.recurrenceType == ScheduleRecurrence.weekdays)
                  for (final day in schedule.weekdays)
                    Text(
                      weekdayLabel(l10n, day),
                      style: theme.textTheme.bodyMedium,
                    ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(BuildContext context, String localTime) {
    final parts = localTime.split(':');
    if (parts.length != 2) {
      return localTime;
    }
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) {
      return localTime;
    }
    return MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: hour, minute: minute),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
  }
}

class _CaregiversSection extends StatelessWidget {
  const _CaregiversSection({
    required this.caregiverUids,
    required this.memberNames,
  });

  final List<String> caregiverUids;
  final Map<String, String> memberNames;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final uid in caregiverUids)
              Padding(
                padding: EdgeInsets.only(bottom: tokens.spacing.sm),
                child: Row(
                  children: [
                    InitialsAvatar(
                      name: memberNames[uid] ?? '',
                      size: 32,
                      semanticLabel:
                          memberNames[uid] ?? l10n.medicationsUnknownMember,
                    ),
                    SizedBox(width: tokens.spacing.sm),
                    Expanded(
                      child: Text(
                        memberNames[uid] ?? l10n.medicationsUnknownMember,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RecentDosesSection extends ConsumerWidget {
  const _RecentDosesSection({
    required this.query,
    required this.dosesAsync,
    required this.timeZone,
    required this.memberNames,
  });

  final MedicationQuery query;
  final AsyncValue<DosesResult> dosesAsync;
  final String timeZone;
  final Map<String, String> memberNames;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);

    return dosesAsync.when(
      loading: () => Column(
        children: [
          const LoadingSkeleton(height: 96),
          SizedBox(height: tokens.spacing.sm),
          const LoadingSkeleton(height: 96),
        ],
      ),
      error: (_, _) =>
          _recentDosesError(context, ref, l10n.medicationRecentDosesLoadError),
      data: (result) => switch (result) {
        DosesFailed() => _recentDosesError(
          context,
          ref,
          l10n.medicationRecentDosesLoadError,
        ),
        DosesLoaded(:final doses) when doses.isEmpty => Text(
          l10n.medicationNoRecentDoses,
          style: theme.textTheme.bodyMedium,
        ),
        DosesLoaded(:final doses) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final dose in doses)
              Padding(
                padding: EdgeInsets.only(bottom: tokens.spacing.sm),
                child: DoseCard(
                  dose: dose,
                  timeZone: timeZone,
                  memberNames: memberNames,
                  showMedicationName: false,
                  showDate: true,
                ),
              ),
          ],
        ),
      },
    );
  }

  Widget _recentDosesError(
    BuildContext context,
    WidgetRef ref,
    String message,
  ) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MedicationErrorBanner(message: message),
        SizedBox(height: tokens.spacing.sm),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            key: MedicationDetailsPage.recentDosesRetryKey,
            onPressed: () => ref.invalidate(medicationDosesProvider(query)),
            icon: const Icon(Icons.refresh),
            label: Text(l10n.retry),
          ),
        ),
      ],
    );
  }
}

class _DetailsLoadFailure extends StatelessWidget {
  const _DetailsLoadFailure({required this.code, required this.onRetry});

  final MedicationFailureCode code;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final offline = code == MedicationFailureCode.unavailable;
    return Column(
      children: [
        if (offline)
          Padding(
            padding: EdgeInsets.all(tokens.spacing.lg),
            child: const OfflineBanner(),
          ),
        Expanded(
          child: ErrorState(
            message: l10n.medicationLoadError,
            onRetry: onRetry,
          ),
        ),
      ],
    );
  }
}

class _DetailsLoading extends StatelessWidget {
  const _DetailsLoading();

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.all(tokens.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LoadingSkeleton(height: 36, width: 220),
          SizedBox(height: tokens.spacing.md),
          const LoadingSkeleton(height: 48, width: 110),
          SizedBox(height: tokens.spacing.xl),
          LoadingSkeleton(height: 180, borderRadius: tokens.cardRadius),
          SizedBox(height: tokens.spacing.xl),
          LoadingSkeleton(height: 120, borderRadius: tokens.cardRadius),
        ],
      ),
    );
  }
}
