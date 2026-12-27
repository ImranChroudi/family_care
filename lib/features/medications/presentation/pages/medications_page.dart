import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/empty_state.dart';
import 'package:app_medicament/core/widgets/error_state.dart';
import 'package:app_medicament/core/widgets/placeholder_page.dart';
import 'package:app_medicament/features/care_space/domain/entities/care_recipient.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/care_space_repository.dart';
import 'package:app_medicament/features/medications/presentation/widgets/dose_list_states.dart';
import 'package:app_medicament/features/medications/presentation/widgets/history_doses_tab.dart';
import 'package:app_medicament/features/medications/presentation/widgets/medications_list_tab.dart';
import 'package:app_medicament/features/medications/presentation/widgets/today_doses_tab.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class MedicationsPage extends ConsumerWidget {
  const MedicationsPage({super.key});

  static const Key pageKey = Key('medications_page');
  static const Key addMedicationButtonKey = Key('medications_add_button');
  static const Key allTabKey = Key('medications_tab_all');
  static const Key todayTabKey = Key('medications_tab_today');
  static const Key historyTabKey = Key('medications_tab_history');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final membership = session is SessionSignedIn ? session.membership : null;
    if (session is! SessionSignedIn || membership == null) {
      return const SizedBox.shrink();
    }

    final Widget content;
    if (membership.role != SpaceRole.admin &&
        membership.role != SpaceRole.caregiver) {
      content = PlaceholderPage(
        title: l10n.navMedications,
        message: l10n.placeholderMessage,
      );
    } else {
      final query = (spaceId: membership.spaceId, uid: session.user.uid);
      final recipientAsync = ref.watch(careRecipientProvider(query));
      content = recipientAsync.when(
        loading: () => const DoseListLoading(),
        error: (_, _) => ErrorState(
          message: l10n.medicationsCareProfileLoadError,
          onRetry: () => ref.invalidate(careRecipientProvider(query)),
        ),
        data: (result) => switch (result) {
          RecipientFailed() => ErrorState(
            message: l10n.medicationsCareProfileLoadError,
            onRetry: () => ref.invalidate(careRecipientProvider(query)),
          ),
          RecipientLoaded(:final recipient) =>
            recipient == null
                ? EmptyState(
                    icon: Icons.person_outline,
                    title: l10n.navMedications,
                    message: l10n.homeNoCareRecipient,
                  )
                : _MedicationsContent(
                    spaceId: membership.spaceId,
                    recipient: recipient,
                  ),
        },
      );
    }

    return KeyedSubtree(key: pageKey, child: content);
  }
}

class _MedicationsContent extends StatelessWidget {
  const _MedicationsContent({required this.spaceId, required this.recipient});

  final String spaceId;
  final CareRecipient recipient;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              tokens.spacing.lg,
              tokens.spacing.md,
              tokens.spacing.lg,
              tokens.spacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.medicationsTimeZoneNote(recipient.timeZone),
                  style: theme.textTheme.bodyMedium,
                ),
                SizedBox(height: tokens.spacing.sm),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.icon(
                    key: MedicationsPage.addMedicationButtonKey,
                    onPressed: () => context.push(AppRoutes.medicationNew),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.medicationsAddMedication),
                  ),
                ),
              ],
            ),
          ),
          TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(key: MedicationsPage.allTabKey, text: l10n.medicationsTabAll),
              Tab(
                key: MedicationsPage.todayTabKey,
                text: l10n.medicationsTabToday,
              ),
              Tab(
                key: MedicationsPage.historyTabKey,
                text: l10n.medicationsTabHistory,
              ),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                MedicationsListTab(spaceId: spaceId),
                TodayDosesTab(spaceId: spaceId, recipient: recipient),
                HistoryDosesTab(spaceId: spaceId, recipient: recipient),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
