import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Prompt sentence followed by a localized text action, e.g. switch auth form.
class AuthPrompt extends StatelessWidget {
  const AuthPrompt({
    super.key,
    required this.prompt,
    required this.linkLabel,
    required this.onPressed,
    this.linkKey,
  });

  final String prompt;
  final String linkLabel;
  final VoidCallback onPressed;
  final Key? linkKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = AppThemeExtension.of(context);

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: tokens.spacing.xs,
      children: [
        Text(prompt, style: theme.textTheme.bodyMedium),
        TextButton(
          key: linkKey,
          onPressed: onPressed,
          style: TextButton.styleFrom(
            minimumSize: Size(tokens.minTapTarget, tokens.minTapTarget),
            padding: EdgeInsets.symmetric(horizontal: tokens.spacing.sm),
          ),
          child: Text(linkLabel),
        ),
      ],
    );
  }
}
