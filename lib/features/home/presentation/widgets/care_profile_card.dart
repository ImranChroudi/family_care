import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/features/care_space/domain/entities/care_recipient.dart';
import 'package:material_ui/material_ui.dart';

/// Care-recipient profile card shown at the top of Home.
class CareProfileCard extends StatelessWidget {
  const CareProfileCard({super.key, required this.recipient});

  static const Key cardKey = Key('home_care_profile_card');

  final CareRecipient recipient;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final avatarSize = tokens.iconLarge * 2;

    return Card(
      key: cardKey,
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ExcludeSemantics(
              child: SizedBox.square(
                dimension: avatarSize,
                child: CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: theme.colorScheme.onPrimaryContainer,
                  child: Text(
                    _initials(recipient.fullName),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: tokens.spacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(recipient.fullName, style: theme.textTheme.titleLarge),
                  if (recipient.relationshipLabel.isNotEmpty) ...[
                    SizedBox(height: tokens.spacing.xs),
                    Text(
                      l10n.homeRelationship(recipient.relationshipLabel),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}
