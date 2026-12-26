import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/placeholder_page.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const Key pageKey = Key('home_page');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);

    return Column(
      children: [
        Expanded(
          child: PlaceholderPage(
            key: pageKey,
            title: l10n.navHome,
            message: l10n.placeholderMessage,
          ),
        ),
        if (kDebugMode)
          Padding(
            padding: EdgeInsets.all(tokens.spacing.lg),
            child: OutlinedButton.icon(
              onPressed: () => context.push(AppRoutes.emulatorCheck),
              icon: const Icon(Icons.fact_check_outlined),
              label: Text(l10n.emulatorCheckEntry),
            ),
          ),
      ],
    );
  }
}
