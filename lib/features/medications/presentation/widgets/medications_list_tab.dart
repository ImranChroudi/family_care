import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/empty_state.dart';
import 'package:app_medicament/core/widgets/error_state.dart';
import 'package:app_medicament/core/widgets/initials_avatar.dart';
import 'package:app_medicament/core/widgets/offline_banner.dart';
import 'package:app_medicament/core/widgets/status_chip.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:app_medicament/features/medications/domain/entities/medication.dart';
import 'package:app_medicament/features/medications/domain/repositories/medication_repository.dart';
import 'package:app_medicament/features/medications/presentation/providers/medication_messages.dart';
import 'package:app_medicament/features/medications/presentation/providers/medication_providers.dart';
import 'package:app_medicament/features/medications/presentation/widgets/dose_list_states.dart';
import 'package:app_medicament/features/medications/presentation/widgets/status_mapping.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Lists every medication document in the space, independent of generated
/// doses, so newly added medications are visible immediately.
class MedicationsListTab extends ConsumerStatefulWidget {
  const MedicationsListTab({super.key, required this.spaceId});

  final String spaceId;

  static Key medicationCardKey(String medicationId) =>
      ValueKey('medications_list_card_$medicationId');

  @override
  ConsumerState<MedicationsListTab> createState() => _MedicationsListTabState();
}

class _MedicationsListTabState extends ConsumerState<MedicationsListTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(medicationsListProvider(widget.spaceId));
    final membersResult = ref.watch(spaceMembersProvider(widget.spaceId)).value;
    final memberNames = memberNamesFrom(membersResult);
    final membersUnavailable =
        membersResult is MembersFailed &&
        membersResult.code == MemberFailureCode.unavailable;
    void retry() => ref.invalidate(medicationsListProvider(widget.spaceId));

    return async.when(
      loading: () => const DoseListLoading(),
      error: (_, _) =>
          ErrorState(message: l10n.medicationsListLoadError, onRetry: retry),
      data: (result) => switch (result) {
        MedicationsFailed(:final code) => _MedicationsLoadFailure(
          code: code,
          onRetry: retry,
        ),
        MedicationsLoaded(:final medications) when medications.isEmpty =>
          EmptyState(
            icon: Icons.medication_outlined,
            title: l10n.medicationsListEmptyTitle,
            message: l10n.medicationsListEmptyMessage,
            actionLabel: l10n.medicationsAddMedication,
            onAction: () => context.push(AppRoutes.medicationNew),
          ),
        MedicationsLoaded(:final medications) => _MedicationList(
          medications: medications,
          memberNames: memberNames,
          isOffline: membersUnavailable,
        ),
      },
    );
  }
}

class _MedicationsLoadFailure extends StatelessWidget {
  const _MedicationsLoadFailure({required this.code, required this.onRetry});

  final MedicationFailureCode code;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    return Column(
      children: [
        if (code == MedicationFailureCode.unavailable)
          Padding(
            padding: EdgeInsets.all(tokens.spacing.lg),
            child: const OfflineBanner(),
          ),
        Expanded(
          child: ErrorState(
            message: l10n.medicationsListLoadError,
            onRetry: onRetry,
          ),
        ),
      ],
    );
  }
}

class _MedicationList extends StatelessWidget {
  const _MedicationList({
    required this.medications,
    required this.memberNames,
    required this.isOffline,
  });

  final List<Medication> medications;
  final Map<String, String> memberNames;
  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    final leadingCount = isOffline ? 1 : 0;
    return ListView.separated(
      padding: EdgeInsets.all(tokens.spacing.lg),
      itemCount: medications.length + leadingCount,
      separatorBuilder: (_, _) => SizedBox(height: tokens.spacing.md),
      itemBuilder: (context, index) {
        if (isOffline && index == 0) {
          return const OfflineBanner();
        }
        final medication = medications[index - leadingCount];
        return _MedicationCard(
          key: MedicationsListTab.medicationCardKey(medication.id),
          medication: medication,
          memberNames: memberNames,
          onTap: () =>
              context.push(AppRoutes.medicationDetailsPath(medication.id)),
        );
      },
    );
  }
}

class _MedicationCard extends StatelessWidget {
  const _MedicationCard({
    super.key,
    required this.medication,
    required this.memberNames,
    required this.onTap,
  });

  final Medication medication;
  final Map<String, String> memberNames;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final instructions = medication.instructions;
    final activeSchedules = medication.activeSchedules;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          medication.name,
                          style: theme.textTheme.titleMedium,
                        ),
                        SizedBox(height: tokens.spacing.xs),
                        Text(
                          medication.prescribedDosage,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: tokens.spacing.sm),
                  StatusChip(status: medicationAppStatus(medication.status)),
                ],
              ),
              if (instructions != null && instructions.trim().isNotEmpty) ...[
                SizedBox(height: tokens.spacing.sm),
                Text(instructions, style: theme.textTheme.bodyMedium),
              ],
              SizedBox(height: tokens.spacing.sm),
              _ScheduleTimesLine(schedules: activeSchedules),
              if (medication.caregiverUids.isNotEmpty) ...[
                SizedBox(height: tokens.spacing.sm),
                _CaregiverAvatars(
                  caregiverUids: medication.caregiverUids,
                  memberNames: memberNames,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ScheduleTimesLine extends StatelessWidget {
  const _ScheduleTimesLine({required this.schedules});

  final List<MedicationSchedule> schedules;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Icon(
            Icons.schedule,
            size: 20,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        SizedBox(width: tokens.spacing.xs),
        Expanded(
          child: schedules.isEmpty
              ? Text(
                  l10n.medicationNoActiveSchedules,
                  style: theme.textTheme.bodyMedium,
                )
              : Wrap(
                  spacing: tokens.spacing.sm,
                  runSpacing: tokens.spacing.xs,
                  children: [
                    for (final schedule in schedules)
                      Text(
                        _formatScheduleTime(context, schedule.localTime),
                        style: theme.textTheme.bodyMedium,
                      ),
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

String _formatScheduleTime(BuildContext context, String localTime) {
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
    alwaysUse24HourFormat: true,
  );
}
