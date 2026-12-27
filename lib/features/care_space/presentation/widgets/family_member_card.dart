import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/initials_avatar.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_member.dart';
import 'package:app_medicament/features/care_space/presentation/providers/family_task_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Member card: initials avatar, display name, and role label.
class FamilyMemberCard extends StatelessWidget {
  const FamilyMemberCard({super.key, required this.member});

  final SpaceMember member;

  static Key cardKey(String uid) => ValueKey('family_member_$uid');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final roleLabel = memberRoleLabel(l10n, member.role);

    return Semantics(
      container: true,
      label: '${member.displayName}, $roleLabel',
      child: ExcludeSemantics(
        child: Card(
          key: cardKey(member.uid),
          child: Padding(
            padding: EdgeInsets.all(tokens.spacing.md),
            child: Row(
              children: [
                InitialsAvatar(name: member.displayName, size: 40),
                SizedBox(width: tokens.spacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.displayName,
                        style: theme.textTheme.bodyLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: tokens.spacing.xs),
                      Text(
                        roleLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
