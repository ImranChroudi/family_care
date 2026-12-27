import 'dart:async';

import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/time/recipient_time.dart';
import 'package:app_medicament/core/widgets/empty_state.dart';
import 'package:app_medicament/core/widgets/error_state.dart';
import 'package:app_medicament/core/widgets/initials_avatar.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/core/widgets/offline_banner.dart';
import 'package:app_medicament/core/widgets/status_chip.dart';
import 'package:app_medicament/features/appointments/domain/entities/appointment.dart';
import 'package:app_medicament/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:app_medicament/features/appointments/presentation/providers/appointment_providers.dart';
import 'package:app_medicament/features/appointments/presentation/widgets/appointment_error_banner.dart';
import 'package:app_medicament/features/appointments/presentation/widgets/appointment_format.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

typedef CompletedAppointmentDocumentsBuilder = Widget Function(
  BuildContext context, {
  required String spaceId,
  required String recipientId,
  required String appointmentId,
  required String currentUid,
  required DateTime recordDate,
});

class AppointmentDetailsPage extends ConsumerWidget {
  const AppointmentDetailsPage({
    super.key,
    required this.appointmentId,
    this.completedDocumentsBuilder,
  });

  final String appointmentId;
  final CompletedAppointmentDocumentsBuilder? completedDocumentsBuilder;

  static const Key pageKey = Key('appointment_details_page');
  static const Key markDoneButtonKey = Key('appointment_mark_done_button');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final membership = session is SessionSignedIn ? session.membership : null;
    if (session is! SessionSignedIn || membership == null) {
      return const SizedBox.shrink();
    }
    final spaceId = membership.spaceId;
    final query = (spaceId: spaceId, appointmentId: appointmentId);
    final appointmentAsync = ref.watch(appointmentDetailsProvider(query));
    final membersResult = ref.watch(spaceMembersProvider(spaceId)).value;
    final memberNames = appointmentMemberNames(membersResult);
    final membersOffline =
        membersResult is MembersFailed &&
        membersResult.code == MemberFailureCode.unavailable;

    return Scaffold(
      key: pageKey,
      appBar: AppBar(title: Text(l10n.appointmentDetailsTitle)),
      body: SafeArea(
        child: appointmentAsync.when(
          loading: () => const _DetailsLoading(),
          error: (_, _) => ErrorState(
            message: l10n.appointmentLoadError,
            onRetry: () => ref.invalidate(appointmentDetailsProvider(query)),
          ),
          data: (result) => switch (result) {
            AppointmentFailed(:final code) => _DetailsLoadFailure(
              code: code,
              onRetry: () => ref.invalidate(appointmentDetailsProvider(query)),
            ),
            AppointmentLoaded(:final appointment) =>
              appointment == null
                  ? EmptyState(
                      icon: Icons.event_busy_outlined,
                      title: l10n.appointmentDetailsTitle,
                      message: l10n.appointmentNotFound,
                    )
                  : _DetailsBody(
                      spaceId: spaceId,
                      currentUid: session.user.uid,
                      appointment: appointment,
                      memberNames: memberNames,
                      membersOffline: membersOffline,
                      completedDocumentsBuilder: completedDocumentsBuilder,
                    ),
          },
        ),
      ),
    );
  }
}

class _DetailsBody extends ConsumerWidget {
  const _DetailsBody({
    required this.spaceId,
    required this.currentUid,
    required this.appointment,
    required this.memberNames,
    required this.membersOffline,
    required this.completedDocumentsBuilder,
  });

  final String spaceId;
  final String currentUid;
  final Appointment appointment;
  final Map<String, String> memberNames;
  final bool membersOffline;
  final CompletedAppointmentDocumentsBuilder? completedDocumentsBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final material = MaterialLocalizations.of(context);
    final completionState = ref.watch(appointmentCompletionControllerProvider);
    final failureCode = completionState.failureCode;
    final isOffline =
        membersOffline || failureCode == AppointmentFailureCode.unavailable;
    final localStart = appointmentLocalTime(appointment);
    final date = formatAppointmentDate(material, localStart);
    final time = formatAppointmentTime(material, localStart);
    final clinicianName = appointment.clinicianName;
    final location = appointment.location;
    final notes = appointment.notes;
    final completedAt = appointment.completedAt;
    final completedByUid = appointment.completedByUid;
    final String? completedText;
    if (appointment.isCompleted && completedAt != null) {
      final completedLocal = recipientLocalTime(
        completedAt,
        appointment.timeZone,
      );
      final completedName = completedByUid == null
          ? l10n.appointmentUnknownMember
          : memberNames[completedByUid] ?? l10n.appointmentUnknownMember;
      completedText = l10n.appointmentCompletedBy(
        completedName,
        l10n.appointmentDateTime(
          formatAppointmentDate(material, completedLocal),
          formatAppointmentTime(material, completedLocal),
        ),
      );
    } else {
      completedText = null;
    }
    final documentsBuilder = completedDocumentsBuilder;
    final canMarkDone =
        appointment.status == AppointmentStatus.scheduled &&
        !completionState.succeeded;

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
                      appointment.title,
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                  SizedBox(width: tokens.spacing.sm),
                  StatusChip(status: appointmentAppStatus(appointment.status)),
                ],
              ),
              SizedBox(height: tokens.spacing.xl),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(tokens.spacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _InfoRow(
                        label: l10n.appointmentDateTimeLabel,
                        value: l10n.appointmentDateTime(date, time),
                      ),
                      _InfoRow(
                        label: l10n.appointmentTimeZoneLabel,
                        value: appointment.timeZone,
                      ),
                      if (clinicianName != null)
                        _InfoRow(
                          label: l10n.appointmentDoctorLabel,
                          value: clinicianName,
                        ),
                      if (location != null)
                        _InfoRow(
                          label: l10n.appointmentLocationLabel,
                          value: location,
                        ),
                      if (notes != null)
                        _InfoRow(
                          label: l10n.appointmentNotesLabel,
                          value: notes,
                        ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: tokens.spacing.xl),
              Text(
                l10n.appointmentAccompanyingLabel,
                style: theme.textTheme.titleMedium,
              ),
              SizedBox(height: tokens.spacing.sm),
              Wrap(
                spacing: tokens.spacing.sm,
                runSpacing: tokens.spacing.sm,
                children: [
                  for (final uid in appointment.caregiverUids)
                    Chip(
                      avatar: ExcludeSemantics(
                        child: InitialsAvatar(
                          name: memberNames[uid] ?? '',
                          size: 24,
                        ),
                      ),
                      label: Text(
                        memberNames[uid] ?? l10n.appointmentUnknownMember,
                      ),
                    ),
                ],
              ),
              if (completedText != null) ...[
                SizedBox(height: tokens.spacing.xl),
                Text(completedText, style: theme.textTheme.bodyLarge),
              ],
              if (canMarkDone) ...[
                SizedBox(height: tokens.spacing.xl),
                FilledButton.icon(
                  key: AppointmentDetailsPage.markDoneButtonKey,
                  onPressed: completionState.isSaving
                      ? null
                      : () => unawaited(_markDone(context, ref)),
                  style: FilledButton.styleFrom(
                    minimumSize: Size.fromHeight(tokens.minTapTarget),
                  ),
                  icon: completionState.isSaving
                      ? SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: theme.colorScheme.onPrimary,
                            semanticsLabel: l10n.appointmentMarkingDone,
                          ),
                        )
                      : const Icon(Icons.check_circle_outline),
                  label: Text(
                    completionState.isSaving
                        ? l10n.appointmentMarkingDone
                        : l10n.appointmentMarkDone,
                  ),
                ),
              ],
              if (failureCode != null) ...[
                SizedBox(height: tokens.spacing.lg),
                AppointmentErrorBanner(
                  message: appointmentFailureMessage(l10n, failureCode),
                ),
              ],
              if (appointment.isCompleted && documentsBuilder != null) ...[
                SizedBox(height: tokens.spacing.xl),
                documentsBuilder(
                  context,
                  spaceId: spaceId,
                  recipientId: appointment.recipientId,
                  appointmentId: appointment.id,
                  currentUid: currentUid,
                  recordDate: appointment.startsAt,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _markDone(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final success = await ref
        .read(appointmentCompletionControllerProvider.notifier)
        .markDone(
          spaceId: spaceId,
          appointmentId: appointment.id,
          actorUid: currentUid,
        );
    if (!context.mounted) {
      return;
    }
    if (success) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.appointmentDoneSnackbar)));
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: tokens.spacing.xs),
          Text(value, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _DetailsLoadFailure extends StatelessWidget {
  const _DetailsLoadFailure({required this.code, required this.onRetry});

  final AppointmentFailureCode code;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    return Column(
      children: [
        if (code == AppointmentFailureCode.unavailable)
          Padding(
            padding: EdgeInsets.all(tokens.spacing.lg),
            child: const OfflineBanner(),
          ),
        Expanded(
          child: ErrorState(
            message: l10n.appointmentLoadError,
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
          SizedBox(height: tokens.spacing.xl),
          LoadingSkeleton(height: 220, borderRadius: tokens.cardRadius),
          SizedBox(height: tokens.spacing.xl),
          const LoadingSkeleton(height: 24, width: 140),
          SizedBox(height: tokens.spacing.sm),
          const LoadingSkeleton(height: 40),
        ],
      ),
    );
  }
}
