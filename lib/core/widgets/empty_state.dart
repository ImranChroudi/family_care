import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Friendly empty state: icon, message, and optional action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.message,
    this.title,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? title;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final titleText = title;
    final actionText = actionLabel;
    final action = onAction;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(tokens.spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Icon(icon, size: 48, color: theme.colorScheme.primary),
            ),
            if (titleText != null) ...[
              SizedBox(height: tokens.spacing.lg),
              Text(
                titleText,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ],
            SizedBox(height: tokens.spacing.sm),
            Text(
              message,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionText != null && action != null) ...[
              SizedBox(height: tokens.spacing.lg),
              FilledButton(onPressed: action, child: Text(actionText)),
            ],
          ],
        ),
      ),
    );
  }
}
