import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Small banner shown on data screens when a network request fails.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  static const Key bannerKey = Key('offline_banner');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final color = tokens.statusColors.needsAttention;

    return Semantics(
      key: bannerKey,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(tokens.inputRadius),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.md,
            vertical: tokens.spacing.sm,
          ),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Icon(Icons.cloud_off_outlined, color: color, size: 20),
              ),
              SizedBox(width: tokens.spacing.sm),
              Expanded(
                child: Text(
                  l10n.offlineBannerMessage,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
