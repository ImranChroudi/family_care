import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/time/clock_providers.dart';
import 'package:app_medicament/core/widgets/empty_state.dart';
import 'package:app_medicament/core/widgets/error_state.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/core/widgets/offline_banner.dart';
import 'package:app_medicament/features/appointments/domain/entities/appointment.dart';
import 'package:app_medicament/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:app_medicament/features/appointments/presentation/providers/appointment_providers.dart';
import 'package:app_medicament/features/appointments/presentation/widgets/appointment_card.dart';
import 'package:app_medicament/features/appointments/presentation/widgets/appointment_navigation.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Upcoming or Past visits list for one care space.
class AppointmentListTab extends ConsumerStatefulWidget {
  const AppointmentListTab({
    super.key,
    required this.spaceId,
    required this.isUpcoming,
  });

  final String spaceId;
  final bool isUpcoming;

  static const Key upcomingRetryKey = Key('appointments_upcoming_retry');
  static const Key pastRetryKey = Key('appointments_past_retry');

  @override
  ConsumerState<AppointmentListTab> createState() => _AppointmentListTabState();
}

class _AppointmentListTabState extends ConsumerState<AppointmentListTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(appointmentsProvider(widget.spaceId));
    final membersResult = ref.watch(spaceMembersProvider(widget.spaceId)).value;
    final memberNames = appointmentMemberNames(membersResult);
    final membersOffline =
        membersResult is MembersFailed &&
        membersResult.code == MemberFailureCode.unavailable;
    final now = ref.watch(currentInstantProvider)();
    void retry() => ref.invalidate(appointmentsProvider(widget.spaceId));
    final retryKey = widget.isUpcoming
        ? AppointmentListTab.upcomingRetryKey
        : AppointmentListTab.pastRetryKey;

    return async.when(
      loading: () => const _AppointmentsLoading(),
      error: (_, _) =>
          ErrorState(message: l10n.appointmentsListLoadError, onRetry: retry),
      data: (result) => switch (result) {
        AppointmentsFailed(:final code) => _AppointmentsLoadFailure(
          code: code,
          message: l10n.appointmentsListLoadError,
          onRetry: retry,
        ),
        AppointmentsLoaded(:final appointments) => _buildList(
          context,
          appointments: appointments,
          memberNames: memberNames,
          membersOffline: membersOffline,
          now: now,
          onRetry: retry,
          retryKey: retryKey,
        ),
      },
    );
  }

  Widget _buildList(
    BuildContext context, {
    required List<Appointment> appointments,
    required Map<String, String> memberNames,
    required bool membersOffline,
    required DateTime now,
    required VoidCallback onRetry,
    required Key retryKey,
  }) {
    final l10n = AppLocalizations.of(context);
    final filtered = widget.isUpcoming
        ? [
            for (final appointment in appointments)
              if (appointment.isUpcomingAt(now)) appointment,
          ]
        : [
            for (final appointment in appointments.reversed)
              if (!appointment.isUpcomingAt(now)) appointment,
          ];

    if (filtered.isEmpty) {
      return _EmptyAppointments(
        isUpcoming: widget.isUpcoming,
        isOffline: membersOffline,
      );
    }

    final tokens = AppThemeExtension.of(context);
    final leading = membersOffline ? 1 : 0;
    return ListView.separated(
      padding: EdgeInsets.all(tokens.spacing.lg),
      itemCount: filtered.length + leading,
      separatorBuilder: (_, _) => SizedBox(height: tokens.spacing.md),
      itemBuilder: (context, index) {
        if (membersOffline && index == 0) {
          return const OfflineBanner();
        }
        final appointment = filtered[index - leading];
        return AppointmentCard(
          appointment: appointment,
          accompanyingNames: appointmentAccompanyingNames(
            l10n: l10n,
            caregiverUids: appointment.caregiverUids,
            memberNames: memberNames,
          ),
          onTap: () =>
              context.push(AppRoutes.appointmentDetailsPath(appointment.id)),
        );
      },
    );
  }
}

class _EmptyAppointments extends StatelessWidget {
  const _EmptyAppointments({required this.isUpcoming, required this.isOffline});

  final bool isUpcoming;
  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final empty = EmptyState(
      icon: isUpcoming
          ? Icons.event_available_outlined
          : Icons.event_note_outlined,
      title: isUpcoming
          ? l10n.appointmentsUpcomingEmptyTitle
          : l10n.appointmentsPastEmptyTitle,
      message: isUpcoming
          ? l10n.appointmentsUpcomingEmptyMessage
          : l10n.appointmentsPastEmptyMessage,
      actionLabel: isUpcoming ? l10n.appointmentsAddAppointment : null,
      onAction: isUpcoming ? () => openAddAppointmentPage(context) : null,
    );
    if (!isOffline) {
      return empty;
    }
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(tokens.spacing.lg),
          child: const OfflineBanner(),
        ),
        Expanded(child: empty),
      ],
    );
  }
}

class _AppointmentsLoadFailure extends StatelessWidget {
  const _AppointmentsLoadFailure({
    required this.code,
    required this.message,
    required this.onRetry,
  });

  final AppointmentFailureCode code;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    return Column(
      children: [
        if (code == AppointmentFailureCode.unavailable)
          Padding(
            padding: EdgeInsets.all(tokens.spacing.lg),
            child: const OfflineBanner(),
          ),
        Expanded(
          child: ErrorState(message: message, onRetry: onRetry),
        ),
      ],
    );
  }
}

class _AppointmentsLoading extends StatelessWidget {
  const _AppointmentsLoading();

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.all(tokens.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < 3; index++) ...[
            LoadingSkeleton(height: 184, borderRadius: tokens.cardRadius),
            SizedBox(height: tokens.spacing.md),
          ],
        ],
      ),
    );
  }
}
