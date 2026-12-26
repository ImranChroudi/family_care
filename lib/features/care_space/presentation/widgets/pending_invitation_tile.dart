import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/app_status.dart';
import 'package:app_medicament/core/widgets/status_chip.dart';
import 'package:app_medicament/features/care_space/domain/entities/family_invitation.dart';
import 'package:material_ui/material_ui.dart';

class PendingInvitationTile extends StatelessWidget {
  const PendingInvitationTile({
    super.key,
    required this.invitation,
    required this.onRevoke,
    this.isRevoking = false,
  });

  final FamilyInvitation invitation;
  final VoidCallback onRevoke;
  final bool isRevoking;

  static Key tileKey(String id) => ValueKey('invitation_$id');
  static Key revokeButtonKey(String id) => ValueKey('revoke_invitation_$id');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);

    return Card(
      key: tileKey(invitation.id),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.md),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    invitation.email,
                    style: theme.textTheme.bodyLarge,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: tokens.spacing.xs),
                  const StatusChip(status: AppStatus.pending),
                ],
              ),
            ),
            SizedBox(width: tokens.spacing.sm),
            TextButton(
              key: revokeButtonKey(invitation.id),
              onPressed: isRevoking ? null : onRevoke,
              child: Text(isRevoking ? l10n.familyRevoking : l10n.familyRevoke),
            ),
          ],
        ),
      ),
    );
  }
}
