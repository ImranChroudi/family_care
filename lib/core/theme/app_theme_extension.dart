import 'package:app_medicament/core/theme/app_spacing.dart';
import 'package:app_medicament/core/theme/app_status_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Custom design tokens exposed through [Theme.of].
@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.spacing,
    required this.statusColors,
    this.cardRadius = 16,
    this.buttonRadius = 12,
    this.inputRadius = 12,
    this.bottomSheetRadius = 24,
    this.formMaxWidth = 480,
    this.iconStandard = 24,
    this.iconLarge = 32,
    this.minTapTarget = 48,
  });

  final AppSpacing spacing;
  final AppStatusColors statusColors;
  final double cardRadius;
  final double buttonRadius;
  final double inputRadius;
  final double bottomSheetRadius;
  final double formMaxWidth;
  final double iconStandard;
  final double iconLarge;
  final double minTapTarget;

  static const AppThemeExtension light = AppThemeExtension(
    spacing: AppSpacing.standard,
    statusColors: AppStatusColors.light,
  );

  static AppThemeExtension of(BuildContext context) {
    return Theme.of(context).extension<AppThemeExtension>() ?? light;
  }

  @override
  AppThemeExtension copyWith({
    AppSpacing? spacing,
    AppStatusColors? statusColors,
    double? cardRadius,
    double? buttonRadius,
    double? inputRadius,
    double? bottomSheetRadius,
    double? formMaxWidth,
    double? iconStandard,
    double? iconLarge,
    double? minTapTarget,
  }) {
    return AppThemeExtension(
      spacing: spacing ?? this.spacing,
      statusColors: statusColors ?? this.statusColors,
      cardRadius: cardRadius ?? this.cardRadius,
      buttonRadius: buttonRadius ?? this.buttonRadius,
      inputRadius: inputRadius ?? this.inputRadius,
      bottomSheetRadius: bottomSheetRadius ?? this.bottomSheetRadius,
      formMaxWidth: formMaxWidth ?? this.formMaxWidth,
      iconStandard: iconStandard ?? this.iconStandard,
      iconLarge: iconLarge ?? this.iconLarge,
      minTapTarget: minTapTarget ?? this.minTapTarget,
    );
  }

  @override
  AppThemeExtension lerp(covariant AppThemeExtension? other, double t) {
    if (other == null) {
      return this;
    }
    return AppThemeExtension(
      spacing: AppSpacing(
        xs: _lerp(spacing.xs, other.spacing.xs, t),
        sm: _lerp(spacing.sm, other.spacing.sm, t),
        md: _lerp(spacing.md, other.spacing.md, t),
        lg: _lerp(spacing.lg, other.spacing.lg, t),
        xl: _lerp(spacing.xl, other.spacing.xl, t),
        xxl: _lerp(spacing.xxl, other.spacing.xxl, t),
        xxxl: _lerp(spacing.xxxl, other.spacing.xxxl, t),
      ),
      statusColors: AppStatusColors(
        taken:
            Color.lerp(statusColors.taken, other.statusColors.taken, t) ??
            statusColors.taken,
        pending:
            Color.lerp(statusColors.pending, other.statusColors.pending, t) ??
            statusColors.pending,
        needsAttention:
            Color.lerp(
              statusColors.needsAttention,
              other.statusColors.needsAttention,
              t,
            ) ??
            statusColors.needsAttention,
        unconfirmed:
            Color.lerp(
              statusColors.unconfirmed,
              other.statusColors.unconfirmed,
              t,
            ) ??
            statusColors.unconfirmed,
        inactive:
            Color.lerp(statusColors.inactive, other.statusColors.inactive, t) ??
            statusColors.inactive,
      ),
      cardRadius: _lerp(cardRadius, other.cardRadius, t),
      buttonRadius: _lerp(buttonRadius, other.buttonRadius, t),
      inputRadius: _lerp(inputRadius, other.inputRadius, t),
      bottomSheetRadius: _lerp(bottomSheetRadius, other.bottomSheetRadius, t),
      formMaxWidth: _lerp(formMaxWidth, other.formMaxWidth, t),
      iconStandard: _lerp(iconStandard, other.iconStandard, t),
      iconLarge: _lerp(iconLarge, other.iconLarge, t),
      minTapTarget: _lerp(minTapTarget, other.minTapTarget, t),
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}
