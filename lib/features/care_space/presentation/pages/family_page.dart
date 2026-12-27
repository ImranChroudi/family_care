import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/features/care_space/domain/entities/family_invitation.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/invitation_repository.dart';
import 'package:app_medicament/features/care_space/presentation/providers/invitation_composer_controller.dart';
import 'package:app_medicament/features/care_space/presentation/providers/invitation_providers.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/care_space_error_banner.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/family_members_section.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/family_tasks_section.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/invite_family_sheet.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/pending_invitation_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class FamilyPage extends ConsumerWidget {
  const FamilyPage({super.key});

  static const Key pageKey = Key('family_page');
  static const Key inviteFamilyButtonKey = Key('family_invite_button');
  static const Key revokeConfirmButtonKey = Key('revoke_confirm_button');
  static const Key revokeCancelButtonKey = Key('revoke_cancel_button');
  static const Key pendingRetryButtonKey = Key('pending_invitations_retry');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final session = ref.watch(sessionProvider);
    final membership = session is SessionSignedIn ? session.membership : null;
    if (session is! SessionSignedIn || membership == null) {
      return const SizedBox.shrink();
    }

    if (membership.role != SpaceRole.admin &&
        membership.role != SpaceRole.caregiver) {
      return const SizedBox.shrink();
    }

    final isAdmin = membership.role == SpaceRole.admin;
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return SingleChildScrollView(
      key: pageKey,
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? tokens.spacing.xl : tokens.spacing.lg,
        vertical: tokens.spacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isAdmin) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                key: inviteFamilyButtonKey,
                onPressed: () =>
                    showInviteFamilySheet(context, spaceId: membership.spaceId),
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: Text(l10n.inviteFamilyTitle),
              ),
            ),
            SizedBox(height: tokens.spacing.xl),
          ],
          FamilyMembersSection(spaceId: membership.spaceId),
          SizedBox(height: tokens.spacing.xl),
          FamilyTasksSection(
            spaceId: membership.spaceId,
            currentUid: session.user.uid,
          ),
          if (isAdmin) ...[
            SizedBox(height: tokens.spacing.xl),
            Text(
              l10n.familyPendingInvitationsTitle,
              style: theme.textTheme.titleMedium,
            ),
            SizedBox(height: tokens.spacing.sm),
            _PendingInvitationsSection(spaceId: membership.spaceId),
          ],
        ],
      ),
    );
  }
}

class _PendingInvitationsSection extends ConsumerWidget {
  const _PendingInvitationsSection({required this.spaceId});

  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final async = ref.watch(pendingInvitationsProvider(spaceId));
    final revokeState = ref.watch(revokeInvitationControllerProvider);

    final revokeFailure = revokeState.failureCode;
    final failureBanner = revokeFailure == null
        ? null
        : CareSpaceErrorBanner(
            message: invitationFailureMessage(l10n, revokeFailure),
          );

    return async.when(
      loading: () => Column(
        children: [
          const LoadingSkeleton(height: 76),
          SizedBox(height: tokens.spacing.sm),
          const LoadingSkeleton(height: 76),
        ],
      ),
      error: (_, _) => _PendingLoadError(
        message: l10n.familyInvitationsLoadError,
        onRetry: () => ref.invalidate(pendingInvitationsProvider(spaceId)),
      ),
      data: (result) => switch (result) {
        PendingInvitationsFailed() => _PendingLoadError(
          message: l10n.familyInvitationsLoadError,
          onRetry: () => ref.invalidate(pendingInvitationsProvider(spaceId)),
        ),
        PendingInvitationsLoaded(:final invitations) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (invitations.isEmpty)
              Text(
                l10n.familyNoPendingInvitations,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else
              for (final invitation in invitations) ...[
                PendingInvitationTile(
                  invitation: invitation,
                  isRevoking: revokeState.revokingId == invitation.id,
                  onRevoke: () =>
                      _confirmRevoke(context, ref, invitation: invitation),
                ),
                SizedBox(height: tokens.spacing.sm),
              ],
            if (failureBanner != null) ...[
              SizedBox(height: tokens.spacing.xs),
              failureBanner,
            ],
          ],
        ),
      },
    );
  }

  Future<void> _confirmRevoke(
    BuildContext context,
    WidgetRef ref, {
    required FamilyInvitation invitation,
  }) async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.familyRevokeConfirmTitle),
        content: Text(l10n.familyRevokeConfirmMessage(invitation.email)),
        actions: [
          TextButton(
            key: FamilyPage.revokeCancelButtonKey,
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: FamilyPage.revokeConfirmButtonKey,
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.familyRevokeConfirmButton),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await ref
        .read(revokeInvitationControllerProvider.notifier)
        .revoke(spaceId: spaceId, invitationId: invitation.id);
  }
}

class _PendingLoadError extends StatelessWidget {
  const _PendingLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ExcludeSemantics(
              child: Icon(Icons.error_outline, color: theme.colorScheme.error),
            ),
            SizedBox(width: tokens.spacing.sm),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: tokens.spacing.sm),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            key: FamilyPage.pendingRetryButtonKey,
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.retry),
          ),
        ),
      ],
    );
  }
}
