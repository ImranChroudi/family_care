import 'package:app_medicament/core/theme/app_spacing.dart';
import 'package:app_medicament/core/theme/app_theme.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppTheme', () {
    test('builds a light Material 3 theme with UI guide tokens', () {
      final theme = AppTheme.light;

      expect(theme.brightness, Brightness.light);
      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.primary, const Color(0xFF1F7A8C));
      expect(theme.colorScheme.onPrimary, const Color(0xFFFFFFFF));
      expect(theme.colorScheme.primaryContainer, const Color(0xFFD6EEF2));
      expect(theme.colorScheme.secondary, const Color(0xFF4A6572));
      expect(theme.colorScheme.surface, const Color(0xFFFFFFFF));
      expect(theme.colorScheme.onSurface, const Color(0xFF1B2B30));
      expect(theme.colorScheme.onSurfaceVariant, const Color(0xFF55666C));
      expect(theme.colorScheme.outline, const Color(0xFFC9D6DA));
      expect(theme.colorScheme.error, const Color(0xFFB3261E));
      expect(theme.scaffoldBackgroundColor, const Color(0xFFF7FAFB));
    });

    test('exposes text roles from the UI guide', () {
      final textTheme = AppTheme.light.textTheme;

      expect(textTheme.headlineMedium?.fontSize, 28);
      expect(textTheme.headlineMedium?.fontWeight, FontWeight.w600);
      expect(textTheme.titleLarge?.fontSize, 22);
      expect(textTheme.titleMedium?.fontSize, 16);
      expect(textTheme.bodyLarge?.fontSize, 16);
      expect(textTheme.bodyMedium?.fontSize, 14);
      expect(textTheme.labelLarge?.fontSize, 14);
    });

    test('exposes spacing and status colors through ThemeExtension', () {
      final theme = AppTheme.light;
      final extension = theme.extension<AppThemeExtension>();

      expect(extension, isNotNull);
      expect(extension!.spacing.xs, 4);
      expect(extension.spacing.xxl, 32);
      expect(extension.spacing.xxxl, 48);
      expect(extension.cardRadius, 16);
      expect(extension.buttonRadius, 12);
      expect(extension.bottomSheetRadius, 24);
      expect(extension.minTapTarget, 48);
      expect(extension.statusColors.taken, const Color(0xFF2E7D32));
      expect(extension.statusColors.pending, const Color(0xFF1F7A8C));
      expect(extension.statusColors.needsAttention, const Color(0xFFB26A00));
      expect(extension.statusColors.unconfirmed, const Color(0xFFC2410C));
      expect(extension.statusColors.inactive, const Color(0xFF6B7A80));
    });

    test('AppSpacing defaults match the UI guide scale', () {
      const spacing = AppSpacing.standard;

      expect(
        [
          spacing.xs,
          spacing.sm,
          spacing.md,
          spacing.lg,
          spacing.xl,
          spacing.xxl,
          spacing.xxxl,
        ],
        [4, 8, 12, 16, 24, 32, 48],
      );
    });

    test('AppThemeExtension handles copyWith and lerp', () {
      const extension = AppThemeExtension.light;
      final copied = extension.copyWith(cardRadius: 20);

      expect(copied.cardRadius, 20);
      expect(copied.spacing.xs, extension.spacing.xs);
      expect(extension.lerp(copied, 0.5).cardRadius, 18);
      expect(extension.lerp(null, 0.5), extension);
    });
  });
}
