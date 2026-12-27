import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/app_status.dart';
import 'package:app_medicament/core/widgets/initials_avatar.dart';
import 'package:app_medicament/core/widgets/status_chip.dart';
import 'package:app_medicament/features/care_space/domain/entities/family_task.dart';
import 'package:material_ui/material_ui.dart';

/// Task row with a 48x48 checkbox, title, assignee, due text, and Done label.
class FamilyTaskTile extends StatelessWidget {
  const FamilyTaskTile({
    super.key,
    required this.task,
    required this.assigneeName,
    required this.onToggle,
    this.dueText,
    this.isUpdating = false,
  });

  final FamilyTask task;
  final String assigneeName;
  final VoidCallback onToggle;
  final String? dueText;
  final bool isUpdating;

  static Key tileKey(String id) => ValueKey('family_task_$id');
  static Key checkboxKey(String id) => ValueKey('family_task_checkbox_$id');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final done = task.isDone;
    final semanticsLabel = done
        ? l10n.taskReopenSemantics(task.title)
        : l10n.taskMarkDoneSemantics(task.title);
    final canToggle = task.status != FamilyTaskStatus.cancelled && !isUpdating;
    final due = dueText;

    return Card(
      key: tileKey(task.id),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          tokens.spacing.xs,
          tokens.spacing.sm,
          tokens.spacing.md,
          tokens.spacing.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: tokens.minTapTarget,
              height: tokens.minTapTarget,
              child: Checkbox(
                key: checkboxKey(task.id),
                value: done,
                onChanged: canToggle ? (_) => onToggle() : null,
                semanticLabel: semanticsLabel,
              ),
            ),
            SizedBox(width: tokens.spacing.xs),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: tokens.spacing.xs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        decoration: done ? TextDecoration.lineThrough : null,
                        color: done ? theme.colorScheme.onSurfaceVariant : null,
                      ),
                    ),
                    SizedBox(height: tokens.spacing.xs),
                    Wrap(
                      spacing: tokens.spacing.sm,
                      runSpacing: tokens.spacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InitialsAvatar(name: assigneeName, size: 32),
                            SizedBox(width: tokens.spacing.xs),
                            Text(
                              assigneeName,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        if (due != null)
                          Text(
                            due,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        if (done) const StatusChip(status: AppStatus.done),
                        if (isUpdating)
                          SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              semanticsLabel: l10n.loading,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
