import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/empty_state.dart';
import 'package:app_medicament/core/widgets/error_state.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/core/widgets/placeholder_page.dart';
import 'package:app_medicament/features/appointments/presentation/widgets/appointment_list_tab.dart';
import 'package:app_medicament/features/appointments/presentation/widgets/appointment_navigation.dart';
import 'package:app_medicament/features/care_space/domain/entities/care_recipient.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/care_space_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AppointmentsPage extends ConsumerWidget {
  const AppointmentsPage({super.key});

  static const Key pageKey = Key('appointments_page');
  static const Key addAppointmentButtonKey = Key('appointments_add_button');
  static const Key upcomingTabKey = Key('appointments_tab_upcoming');
  static const Key pastTabKey = Key('appointments_tab_past');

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
        title: l10n.navAppointments,
        message: l10n.placeholderMessage,
      );
    } else {
      final query = (spaceId: membership.spaceId, uid: session.user.uid);
      final recipientAsync = ref.watch(careRecipientProvider(query));
      content = recipientAsync.when(
        loading: () => const _AppointmentsPageLoading(),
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
                    title: l10n.navAppointments,
                    message: l10n.homeNoCareRecipient,
                  )
                : _AppointmentsContent(
                    spaceId: membership.spaceId,
                    recipient: recipient,
                  ),
        },
      );
    }

    return KeyedSubtree(key: pageKey, child: content);
  }
}

class _AppointmentsContent extends StatelessWidget {
  const _AppointmentsContent({required this.spaceId, required this.recipient});

  final String spaceId;
  final CareRecipient recipient;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 2,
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
                  l10n.appointmentsTimeZoneNote(recipient.timeZone),
                  style: theme.textTheme.bodyMedium,
                ),
                SizedBox(height: tokens.spacing.sm),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.icon(
                    key: AppointmentsPage.addAppointmentButtonKey,
                    onPressed: () => openAddAppointmentPage(context),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.appointmentsAddAppointment),
                  ),
                ),
              ],
            ),
          ),
          TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(
                key: AppointmentsPage.upcomingTabKey,
                text: l10n.appointmentsTabUpcoming,
              ),
              Tab(
                key: AppointmentsPage.pastTabKey,
                text: l10n.appointmentsTabPast,
              ),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                AppointmentListTab(spaceId: spaceId, isUpcoming: true),
                AppointmentListTab(spaceId: spaceId, isUpcoming: false),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AppointmentsPageLoading extends StatelessWidget {
  const _AppointmentsPageLoading();

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.all(tokens.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LoadingSkeleton(height: 20, width: 180),
          SizedBox(height: tokens.spacing.lg),
          for (var index = 0; index < 3; index++) ...[
            LoadingSkeleton(height: 184, borderRadius: tokens.cardRadius),
            SizedBox(height: tokens.spacing.md),
          ],
        ],
      ),
    );
  }
}
