import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/features/auth/domain/failures/auth_failure.dart';
import 'package:app_medicament/features/auth/presentation/l10n/auth_messages.dart';
import 'package:app_medicament/features/auth/presentation/providers/auth_controller.dart';
import 'package:app_medicament/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Temporary sign-out action shown on the Profile placeholder until Task 17.
class SignOutButton extends ConsumerStatefulWidget {
  const SignOutButton({super.key});

  static const Key buttonKey = Key('sign_out_button');
  static const Key errorBannerKey = Key('sign_out_error');

  @override
  ConsumerState<SignOutButton> createState() => _SignOutButtonState();
}

class _SignOutButtonState extends ConsumerState<SignOutButton> {
  AuthFailure? _failure;

  Future<void> _signOut() async {
    final failure = await ref.read(authControllerProvider.notifier).signOut();
    if (!mounted) {
      return;
    }
    setState(() => _failure = failure);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = AppThemeExtension.of(context);
    final isSubmitting = ref.watch(
      authControllerProvider.select((state) => state.isSubmitting),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_failure case final failure?) ...[
          AuthErrorBanner(
            key: SignOutButton.errorBannerKey,
            message: authFailureMessage(failure, l10n),
          ),
          SizedBox(height: tokens.spacing.md),
        ],
        OutlinedButton.icon(
          key: SignOutButton.buttonKey,
          onPressed: isSubmitting ? null : _signOut,
          style: OutlinedButton.styleFrom(
            minimumSize: Size(tokens.minTapTarget, tokens.minTapTarget),
          ),
          icon: isSubmitting
              ? SizedBox.square(
                  dimension: tokens.iconStandard,
                  child: CircularProgressIndicator(
                    color: theme.colorScheme.primary,
                  ),
                )
              : const Icon(Icons.logout),
          label: Text(isSubmitting ? l10n.signingOut : l10n.signOut),
        ),
      ],
    );
  }
}
