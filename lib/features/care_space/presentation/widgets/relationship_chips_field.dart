import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/features/care_space/presentation/providers/recipient_setup_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Selectable relationship chips with an inline error under the group.
class RelationshipChipsField extends StatelessWidget {
  const RelationshipChipsField({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.enabled,
  });

  static const Key fieldKey = Key('relationship_chips_field');

  final RelationshipChoice? selected;
  final ValueChanged<RelationshipChoice> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);

    return FormField<RelationshipChoice>(
      key: fieldKey,
      initialValue: selected,
      enabled: enabled,
      validator: (value) => value == null ? l10n.relationshipRequired : null,
      builder: (field) {
        final current = selected;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.relationshipLabel, style: theme.textTheme.titleMedium),
            SizedBox(height: tokens.spacing.sm),
            Wrap(
              spacing: tokens.spacing.sm,
              runSpacing: tokens.spacing.sm,
              children: [
                for (final choice in RelationshipChoice.values)
                  ChoiceChip(
                    label: Text(choice.chipLabel(l10n)),
                    selected: current == choice,
                    onSelected: enabled
                        ? (_) {
                            onChanged(choice);
                            field.didChange(choice);
                          }
                        : null,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    selectedColor: theme.colorScheme.primaryContainer,
                    showCheckmark: true,
                  ),
              ],
            ),
            if (field.hasError) ...[
              SizedBox(height: tokens.spacing.xs),
              Semantics(
                liveRegion: true,
                child: Text(
                  field.errorText ?? '',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
