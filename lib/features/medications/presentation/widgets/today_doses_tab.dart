import 'dart:async';

import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/time/clock_providers.dart';
import 'package:app_medicament/core/time/recipient_time.dart';
import 'package:app_medicament/core/widgets/empty_state.dart';
import 'package:app_medicament/core/widgets/error_state.dart';
import 'package:app_medicament/core/widgets/offline_banner.dart';
import 'package:app_medicament/features/care_space/domain/entities/care_recipient.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:app_medicament/features/medications/domain/entities/dose.dart';
import 'package:app_medicament/features/medications/domain/repositories/medication_repository.dart';
import 'package:app_medicament/features/medications/domain/value_objects/dose_grouping.dart';
import 'package:app_medicament/features/medications/presentation/providers/medication_messages.dart';
import 'package:app_medicament/features/medications/presentation/providers/medication_providers.dart';
import 'package:app_medicament/features/medications/presentation/widgets/dose_card.dart';
import 'package:app_medicament/features/medications/presentation/widgets/dose_list_states.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class TodayDosesTab extends ConsumerStatefulWidget {
  const TodayDosesTab({
    super.key,
    required this.spaceId,
    required this.recipient,
  });

  final String spaceId;
  final CareRecipient recipient;

  @override
  ConsumerState<TodayDosesTab> createState() => _TodayDosesTabState();
}

class _TodayDosesTabState extends ConsumerState<TodayDosesTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(currentInstantProvider)();
    final localDate = recipientLocalDate(now, widget.recipient.timeZone);
    final query = (spaceId: widget.spaceId, localDate: localDate);
    final async = ref.watch(todayDosesProvider(query));
    final membersResult = ref.watch(spaceMembersProvider(widget.spaceId)).value;
    final memberNames = memberNamesFrom(membersResult);
    final confirmState = ref.watch(confirmDoseControllerProvider);
    final membersUnavailable =
        membersResult is MembersFailed &&
        membersResult.code == MemberFailureCode.unavailable;

    return async.when(
      loading: () => const DoseListLoading(),
      error: (_, _) => ErrorState(
        message: l10n.medicationsDosesLoadError,
        onRetry: () => ref.invalidate(todayDosesProvider(query)),
      ),
      data: (result) => switch (result) {
        DosesFailed(:final code) => DoseLoadFailure(
          code: code,
          onRetry: () => ref.invalidate(todayDosesProvider(query)),
        ),
        DosesLoaded(:final doses) when doses.isEmpty => EmptyState(
          icon: Icons.medication_outlined,
          title: l10n.medicationsTodayEmptyTitle,
          message: l10n.medicationsTodayEmptyMessage,
          actionLabel: l10n.medicationsAddMedication,
          onAction: () => context.push(AppRoutes.medicationNew),
        ),
        DosesLoaded(:final doses) => _buildLoaded(
          context,
          doses: doses,
          memberNames: memberNames,
          confirmState: confirmState,
          isOffline: confirmState.hasUnavailableFailure || membersUnavailable,
        ),
      },
    );
  }

  Widget _buildLoaded(
    BuildContext context, {
    required List<Dose> doses,
    required Map<String, String> memberNames,
    required ConfirmDoseState confirmState,
    required bool isOffline,
  }) {
    final instructionsByMedicationId = <String, String?>{};
    for (final dose in doses) {
      if (!instructionsByMedicationId.containsKey(dose.medicationId)) {
        instructionsByMedicationId[dose.medicationId] = ref.watch(
          medicationInstructionsProvider((
            spaceId: widget.spaceId,
            medicationId: dose.medicationId,
          )),
        );
      }
    }
    return _TodayDoseList(
      recipient: widget.recipient,
      doses: doses,
      memberNames: memberNames,
      confirmState: confirmState,
      isOffline: isOffline,
      instructionsByMedicationId: instructionsByMedicationId,
      onConfirm: (doseId) {
        unawaited(
          ref
              .read(confirmDoseControllerProvider.notifier)
              .confirm(spaceId: widget.spaceId, doseId: doseId),
        );
      },
    );
  }
}

class _TodayDoseList extends StatelessWidget {
  const _TodayDoseList({
    required this.recipient,
    required this.doses,
    required this.memberNames,
    required this.confirmState,
    required this.isOffline,
    required this.instructionsByMedicationId,
    required this.onConfirm,
  });

  final CareRecipient recipient;
  final List<Dose> doses;
  final Map<String, String> memberNames;
  final ConfirmDoseState confirmState;
  final bool isOffline;
  final Map<String, String?> instructionsByMedicationId;
  final ValueChanged<String> onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final groups = groupTodayDoses(doses, timeZone: recipient.timeZone);

    return ListView(
      padding: EdgeInsets.all(tokens.spacing.lg),
      children: [
        if (isOffline) ...[
          const OfflineBanner(),
          SizedBox(height: tokens.spacing.md),
        ],
        for (final group in groups) ...[
          Padding(
            padding: EdgeInsets.only(
              top: tokens.spacing.md,
              bottom: tokens.spacing.sm,
            ),
            child: Text(
              _groupLabel(l10n, group.timeGroup),
              style: theme.textTheme.titleMedium,
            ),
          ),
          for (final dose in group.doses)
            Padding(
              padding: EdgeInsets.only(bottom: tokens.spacing.md),
              child: DoseCard(
                dose: dose,
                timeZone: recipient.timeZone,
                memberNames: memberNames,
                instructions: instructionsByMedicationId[dose.medicationId],
                onTap: () => context.push(
                  AppRoutes.medicationDetailsPath(dose.medicationId),
                ),
                onConfirm: () => onConfirm(dose.id),
                isConfirming: confirmState.isConfirming(dose.id),
                confirmFailureCode: confirmState.failureFor(dose.id),
              ),
            ),
        ],
      ],
    );
  }

  String _groupLabel(AppLocalizations l10n, DoseTimeGroup group) {
    return switch (group) {
      DoseTimeGroup.morning => l10n.medicationsGroupMorning,
      DoseTimeGroup.afternoon => l10n.medicationsGroupAfternoon,
      DoseTimeGroup.evening => l10n.medicationsGroupEvening,
      DoseTimeGroup.night => l10n.medicationsGroupNight,
    };
  }
}
