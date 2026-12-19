import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/widgets/placeholder_page.dart';
import 'package:material_ui/material_ui.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const Key pageKey = Key('profile_page');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PlaceholderPage(
      key: pageKey,
      title: l10n.navProfile,
      message: l10n.placeholderMessage,
    );
  }
}
