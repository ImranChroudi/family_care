import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/error_state.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/core/widgets/offline_banner.dart';
import 'package:app_medicament/features/medications/domain/repositories/medication_repository.dart';
import 'package:material_ui/material_ui.dart';

class DoseListLoading extends StatelessWidget {
  const DoseListLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.all(tokens.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LoadingSkeleton(height: 20, width: 180),
          SizedBox(height: tokens.spacing.lg),
          for (var index = 0; index < 3; index++) ...[
            LoadingSkeleton(height: 180, borderRadius: tokens.cardRadius),
            SizedBox(height: tokens.spacing.md),
          ],
        ],
      ),
    );
  }
}

class DoseLoadFailure extends StatelessWidget {
  const DoseLoadFailure({super.key, required this.code, required this.onRetry});

  final MedicationFailureCode code;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final offline = code == MedicationFailureCode.unavailable;
    return Column(
      children: [
        if (offline)
          Padding(
            padding: EdgeInsets.all(tokens.spacing.lg),
            child: const OfflineBanner(),
          ),
        Expanded(
          child: ErrorState(
            message: l10n.medicationsDosesLoadError,
            onRetry: onRetry,
          ),
        ),
      ],
    );
  }
}
