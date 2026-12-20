import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/placeholder_page.dart';
import 'package:material_ui/material_ui.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, this.footer});

  /// Optional action composed by the router so features stay decoupled.
  final Widget? footer;

  static const Key pageKey = Key('profile_page');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);

    return Column(
      children: [
        Expanded(
          child: PlaceholderPage(
            key: pageKey,
            title: l10n.navProfile,
            message: l10n.placeholderMessage,
          ),
        ),
        if (footer case final footer?)
          Padding(
            padding: EdgeInsets.all(tokens.spacing.lg),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: tokens.formMaxWidth),
                child: footer,
              ),
            ),
          ),
      ],
    );
  }
}
