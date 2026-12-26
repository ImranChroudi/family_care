import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_destinations.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/email_verification_banner.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/invite_family_form.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Setup step (2 of 2) where a new admin invites family members by email.
class InviteFamilySetupPage extends ConsumerWidget {
  const InviteFamilySetupPage({super.key});

  static const Key pageKey = Key('invite_family_setup_page');
  static const Key skipButtonKey = Key('invite_family_skip');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final session = ref.watch(sessionProvider);
    final membership = session is SessionSignedIn ? session.membership : null;
    if (session is! SessionSignedIn || membership == null) {
      return const SizedBox.shrink();
    }

    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return Scaffold(
      key: pageKey,
      appBar: AppBar(title: Text(l10n.inviteFamilyTitle)),
      body: SafeArea(
        child: Column(
          children: [
            const EmailVerificationBanner(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? tokens.spacing.xl : tokens.spacing.lg,
                  vertical: tokens.spacing.lg,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.setupStepIndicator(2, 2),
                          style: theme.textTheme.bodyMedium,
                        ),
                        SizedBox(height: tokens.spacing.sm),
                        Text(
                          l10n.inviteFamilyHeading,
                          style: theme.textTheme.headlineMedium,
                        ),
                        SizedBox(height: tokens.spacing.sm),
                        Text(
                          l10n.inviteFamilyIntro,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        SizedBox(height: tokens.spacing.lg),
                        _LocalInviteNote(message: l10n.inviteFamilyLocalNote),
                        SizedBox(height: tokens.spacing.xl),
                        InviteFamilyForm(
                          spaceId: membership.spaceId,
                          onCompleted: () =>
                              context.go(AppDestination.home.path),
                        ),
                        SizedBox(height: tokens.spacing.lg),
                        TextButton(
                          key: skipButtonKey,
                          onPressed: () => context.go(AppDestination.home.path),
                          child: Text(l10n.skipForNow),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocalInviteNote extends StatelessWidget {
  const _LocalInviteNote({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(tokens.inputRadius),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Icon(Icons.info_outline, color: theme.colorScheme.primary),
            ),
            SizedBox(width: tokens.spacing.sm),
            Expanded(child: Text(message, style: theme.textTheme.bodyMedium)),
          ],
        ),
      ),
    );
  }
}
