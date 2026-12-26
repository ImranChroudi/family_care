import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/email_verification_banner.dart';
import 'package:app_medicament/core/widgets/placeholder_page.dart';
import 'package:app_medicament/core/widgets/sign_out_button.dart';
import 'package:material_ui/material_ui.dart';

/// Temporary placeholder for Task 5; it also hosts the verification banner so
/// new accounts can see their email status right after sign-up.
class RecipientSetupPage extends StatelessWidget {
  const RecipientSetupPage({super.key});

  static const Key pageKey = Key('recipient_setup_page');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);

    return Scaffold(
      key: pageKey,
      appBar: AppBar(title: Text(l10n.recipientSetupTitle)),
      body: SafeArea(
        child: Column(
          children: [
            const EmailVerificationBanner(),
            Expanded(
              child: PlaceholderPage(
                title: l10n.recipientSetupTitle,
                message: l10n.placeholderMessage,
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
