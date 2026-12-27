import 'dart:async';

import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/time/clock_providers.dart';
import 'package:app_medicament/core/time/recipient_time.dart';
import 'package:app_medicament/core/widgets/empty_state.dart';
import 'package:app_medicament/core/widgets/offline_banner.dart';
import 'package:app_medicament/features/care_space/domain/entities/care_recipient.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:app_medicament/features/medications/domain/value_objects/dose_grouping.dart';
import 'package:app_medicament/features/medications/presentation/providers/medication_messages.dart';
import 'package:app_medicament/features/medications/presentation/providers/medication_providers.dart';
import 'package:app_medicament/features/medications/presentation/widgets/dose_card.dart';
import 'package:app_medicament/features/medications/presentation/widgets/dose_list_states.dart';
import 'package:app_medicament/features/medications/presentation/widgets/medication_error_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class HistoryDosesTab extends ConsumerStatefulWidget {
  const HistoryDosesTab({
    super.key,
    required this.spaceId,
    required this.recipient,
  });

  final String spaceId;
  final CareRecipient recipient;

  static const Key loadMoreButtonKey = Key('history_load_more_button');

  @override
  ConsumerState<HistoryDosesTab> createState() => _HistoryDosesTabState();
}

class _HistoryDosesTabState extends ConsumerState<HistoryDosesTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final now = ref.watch(currentInstantProvider)();
    final todayLocalDate = recipientLocalDate(now, widget.recipient.timeZone);
    final query = (spaceId: widget.spaceId, todayLocalDate: todayLocalDate);
    final state = ref.watch(historyDosesControllerProvider(query));
    final membersResult = ref.watch(spaceMembersProvider(widget.spaceId)).value;
    final memberNames = memberNamesFrom(membersResult);
    final confirmState = ref.watch(confirmDoseControllerProvider);
    final membersUnavailable =
        membersResult is MembersFailed &&
        membersResult.code == MemberFailureCode.unavailable;

    if (state.isLoadingInitial) {
      return const DoseListLoading();
    }
    final initialFailureCode = state.initialFailureCode;
    if (initialFailureCode != null) {
      return DoseLoadFailure(
        code: initialFailureCode,
        onRetry: () => ref.invalidate(historyDosesControllerProvider(query)),
      );
    }
    if (state.doses.isEmpty) {
      return EmptyState(
        icon: Icons.history,
        title: l10n.medicationsHistoryEmptyTitle,
        message: l10n.medicationsHistoryEmptyMessage,
      );
    }

    final instructionsByMedicationId = <String, String?>{};
    for (final dose in state.doses) {
      if (!instructionsByMedicationId.containsKey(dose.medicationId)) {
        instructionsByMedicationId[dose.medicationId] = ref.watch(
          medicationInstructionsProvider((
            spaceId: widget.spaceId,
            medicationId: dose.medicationId,
          )),
        );
      }
    }

    final groups = groupHistoryDoses(state.doses);
    final isOffline =
        state.isOffline ||
        confirmState.hasUnavailableFailure ||
        membersUnavailable;
    final loadMoreFailureCode = state.loadMoreFailureCode;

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
              _formatDateHeader(context, group.localDate),
              style: theme.textTheme.titleMedium,
            ),
          ),
          for (final dose in group.doses)
            Padding(
              padding: EdgeInsets.only(bottom: tokens.spacing.md),
              child: DoseCard(
                dose: dose,
                timeZone: widget.recipient.timeZone,
                memberNames: memberNames,
                instructions: instructionsByMedicationId[dose.medicationId],
                onTap: () => context.push(
                  AppRoutes.medicationDetailsPath(dose.medicationId),
                ),
                onConfirm: () => _confirm(dose.id),
                isConfirming: confirmState.isConfirming(dose.id),
                confirmFailureCode: confirmState.failureFor(dose.id),
              ),
            ),
        ],
        if (loadMoreFailureCode != null) ...[
          MedicationErrorBanner(
            message: medicationFailureMessage(l10n, loadMoreFailureCode),
          ),
          SizedBox(height: tokens.spacing.sm),
        ],
        if (state.hasMore)
          OutlinedButton(
            key: HistoryDosesTab.loadMoreButtonKey,
            onPressed: state.isLoadingMore
                ? null
                : () => unawaited(
                    ref
                        .read(historyDosesControllerProvider(query).notifier)
                        .loadMore(),
                  ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (state.isLoadingMore) ...[
                  const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: tokens.spacing.sm),
                ],
                Text(
                  state.isLoadingMore
                      ? l10n.medicationsLoadingMore
                      : l10n.medicationsLoadMore,
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _confirm(String doseId) {
    unawaited(
      ref
          .read(confirmDoseControllerProvider.notifier)
          .confirm(spaceId: widget.spaceId, doseId: doseId),
    );
  }

  String _formatDateHeader(BuildContext context, String localDate) {
    final parsed = DateTime.tryParse(localDate);
    if (parsed == null) {
      return localDate;
    }
    return MaterialLocalizations.of(context).formatMediumDate(parsed);
  }
}
