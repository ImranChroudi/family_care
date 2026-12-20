import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Full-width primary action that shows progress and is disabled on submit.
class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.loadingLabel,
    required this.isLoading,
    required this.onPressed,
  });

  final String label;
  final String loadingLabel;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = AppThemeExtension.of(context);

    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? Semantics(
                liveRegion: true,
                label: loadingLabel,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: tokens.iconStandard,
                      child: CircularProgressIndicator(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    SizedBox(width: tokens.spacing.sm),
                    Flexible(
                      child: ExcludeSemantics(
                        child: Text(
                          loadingLabel,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Text(label),
      ),
    );
  }
}
