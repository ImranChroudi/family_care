import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_destinations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/email_verification_banner.dart';
import 'package:app_medicament/core/widgets/placeholder_page.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Temporary Task 6 placeholder so setup can finish on `/setup/invite`.
class InviteFamilySetupPage extends StatelessWidget {
  const InviteFamilySetupPage({super.key});

  static const Key pageKey = Key('invite_family_setup_page');
  static const Key skipButtonKey = Key('invite_family_skip');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);

    return Scaffold(
      key: pageKey,
      appBar: AppBar(title: Text(l10n.inviteFamilyTitle)),
      body: SafeArea(
        child: Column(
          children: [
            const EmailVerificationBanner(),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                tokens.spacing.lg,
                tokens.spacing.lg,
                tokens.spacing.lg,
                0,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.setupStepIndicator(2, 2),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
            Expanded(
              child: PlaceholderPage(
                title: l10n.inviteFamilyTitle,
                message: l10n.inviteFamilyPlaceholderMessage,
              ),
            ),
            Padding(
              padding: EdgeInsets.all(tokens.spacing.lg),
              child: SizedBox(
                width: double.infinity,
                child: TextButton(
                  key: skipButtonKey,
                  onPressed: () => context.go(AppDestination.home.path),
                  child: Text(l10n.skipForNow),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
