import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/placeholder_page.dart';
import 'package:app_medicament/core/widgets/sign_out_button.dart';
import 'package:material_ui/material_ui.dart';

/// Temporary Task 14 placeholder so the care_recipient redirect has a target.
class DadsViewPage extends StatelessWidget {
  const DadsViewPage({super.key});

  static const Key pageKey = Key('dads_view_page');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);

    return Scaffold(
      key: pageKey,
      appBar: AppBar(title: Text(l10n.dadsViewTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PlaceholderPage(
                title: l10n.dadsViewTitle,
                message: l10n.dadsViewPlaceholderMessage,
              ),
            ),
            Padding(
              padding: EdgeInsets.all(tokens.spacing.lg),
              child: const SignOutButton(),
            ),
          ],
        ),
      ),
    );
  }
}
