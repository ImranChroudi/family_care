import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/app_text_field.dart';
import 'package:app_medicament/features/auth/presentation/providers/auth_controller.dart';
import 'package:app_medicament/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ForgotPasswordDialog extends ConsumerStatefulWidget {
  const ForgotPasswordDialog({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  ConsumerState<ForgotPasswordDialog> createState() =>
      _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends ConsumerState<ForgotPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      ref
          .read(passwordResetControllerProvider.notifier)
          .send(email: _emailController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(passwordResetControllerProvider);

    return AlertDialog(
      title: Text(
        state.emailSent ? l10n.resetLinkSentTitle : l10n.forgotPasswordTitle,
      ),
      content: SingleChildScrollView(
        child: state.emailSent
            ? _ResetLinkSent(message: l10n.resetLinkSentMessage)
            : _ResetForm(
                formKey: _formKey,
                emailController: _emailController,
                state: state,
                onSubmit: _submit,
              ),
      ),
      actions: state.emailSent
          ? [
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.close),
              ),
            ]
          : [
              TextButton(
                onPressed: state.isLoading
                    ? null
                    : () => Navigator.of(context).pop(),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: state.isLoading ? null : _submit,
                child: state.isLoading
                    ? _LoadingIndicator(label: l10n.loading)
                    : Text(l10n.sendResetLink),
              ),
            ],
    );
  }
}

class _ResetForm extends StatelessWidget {
  const _ResetForm({
    required this.formKey,
    required this.emailController,
    required this.state,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final PasswordResetState state;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final failureCode = state.failureCode;

    return Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.forgotPasswordDescription),
          SizedBox(height: tokens.spacing.lg),
          AppTextField(
            controller: emailController,
            label: l10n.emailLabel,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            enabled: !state.isLoading,
            autofocus: true,
            onFieldSubmitted: (_) => onSubmit(),
            validator: (value) {
              final error = AuthInputValidator.validateEmail(value);
              return error == null ? null : authFieldErrorMessage(l10n, error);
            },
          ),
          if (failureCode != null) ...[
            SizedBox(height: tokens.spacing.md),
            AuthErrorBanner(message: authFailureMessage(l10n, failureCode)),
          ],
        ],
      ),
    );
  }
}

class _ResetLinkSent extends StatelessWidget {
  const _ResetLinkSent({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Icon(
            Icons.mark_email_read_outlined,
            size: tokens.iconLarge,
            color: theme.colorScheme.primary,
          ),
        ),
        SizedBox(height: tokens.spacing.md),
        Text(
          message,
          style: theme.textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    return SizedBox.square(
      dimension: tokens.iconStandard,
      child: Semantics(label: label, child: const CircularProgressIndicator()),
    );
  }
}
