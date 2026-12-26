import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/placeholder_page.dart';
import 'package:app_medicament/core/widgets/sign_out_button.dart';
import 'package:material_ui/material_ui.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const Key pageKey = Key('profile_page');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);

    return Column(
      key: pageKey,
      children: [
        Expanded(
          child: PlaceholderPage(
            title: l10n.navProfile,
            message: l10n.placeholderMessage,
          ),
        ),
        Padding(
          padding: EdgeInsets.all(tokens.spacing.lg),
          child: const SignOutButton(),
        ),
      ],
    );
  }
}
