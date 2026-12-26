import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Temporary sign-out action shown on placeholder screens until Profile is
/// built.
class SignOutButton extends ConsumerWidget {
  const SignOutButton({super.key});

  static const Key buttonKey = Key('sign_out_button');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(signOutControllerProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlinedButton.icon(
          key: buttonKey,
          onPressed: state.isLoading
              ? null
              : () => ref.read(signOutControllerProvider.notifier).signOut(),
          style: OutlinedButton.styleFrom(
            minimumSize: Size(tokens.minTapTarget, tokens.minTapTarget),
          ),
          icon: state.isLoading
              ? SizedBox.square(
                  dimension: tokens.iconStandard,
                  child: Semantics(
                    label: l10n.loading,
                    child: const CircularProgressIndicator(),
                  ),
                )
              : const Icon(Icons.logout),
          label: Text(l10n.signOut),
        ),
        if (state.hasError) ...[
          SizedBox(height: tokens.spacing.sm),
          Text(
            l10n.signOutError,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
