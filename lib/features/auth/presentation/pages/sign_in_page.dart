import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/features/auth/domain/failures/auth_failure.dart';
import 'package:app_medicament/features/auth/domain/validators/auth_validators.dart';
import 'package:app_medicament/features/auth/presentation/auth_routes.dart';
import 'package:app_medicament/features/auth/presentation/l10n/auth_messages.dart';
import 'package:app_medicament/features/auth/presentation/providers/auth_controller.dart';
import 'package:app_medicament/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:app_medicament/features/auth/presentation/widgets/auth_page_frame.dart';
import 'package:app_medicament/features/auth/presentation/widgets/auth_prompt.dart';
import 'package:app_medicament/features/auth/presentation/widgets/auth_submit_button.dart';
import 'package:app_medicament/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:app_medicament/features/auth/presentation/widgets/password_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  static const Key pageKey = Key('sign_in_page');
  static const Key emailFieldKey = Key('sign_in_email_field');
  static const Key passwordFieldKey = Key('sign_in_password_field');
  static const Key submitButtonKey = Key('sign_in_submit_button');
  static const Key errorBannerKey = Key('sign_in_error');
  static const Key signUpLinkKey = Key('sign_in_sign_up_link');

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _emailError;
  String? _passwordError;
  AuthFailure? _failure;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _emailErrorValue(AppLocalizations l10n) {
    return authValidationMessage(
      AuthValidators.email(_emailController.text),
      l10n,
    );
  }

  String? _passwordErrorValue(AppLocalizations l10n) {
    return authValidationMessage(
      AuthValidators.password(_passwordController.text),
      l10n,
    );
  }

  void _validateEmailOnBlur() {
    if (!mounted) {
      return;
    }
    final error = _emailErrorValue(AppLocalizations.of(context));
    if (error == _emailError) {
      return;
    }
    setState(() => _emailError = error);
  }

  void _validatePasswordOnBlur() {
    if (!mounted) {
      return;
    }
    final error = _passwordErrorValue(AppLocalizations.of(context));
    if (error == _passwordError) {
      return;
    }
    setState(() => _passwordError = error);
  }

  void _clearFailureOnEdit(String _) {
    if (_failure == null) {
      return;
    }
    setState(() => _failure = null);
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final emailError = _emailErrorValue(l10n);
    final passwordError = _passwordErrorValue(l10n);
    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
      if (emailError != null || passwordError != null) {
        _failure = null;
      }
    });
    if (emailError != null || passwordError != null) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    final failure = await ref
        .read(authControllerProvider.notifier)
        .signIn(
          email: AuthValidators.normalizeEmail(_emailController.text),
          password: _passwordController.text,
        );
    if (!mounted) {
      return;
    }
    setState(() => _failure = failure);
  }

  void _openSignUp() {
    context.go(AuthRoutes.signUp);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final isSubmitting = ref.watch(
      authControllerProvider.select((state) => state.isSubmitting),
    );

    return AuthPageFrame(
      key: SignInPage.pageKey,
      title: l10n.signInTitle,
      subtitle: l10n.signInSubtitle,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_failure case final failure?) ...[
              AuthErrorBanner(
                key: SignInPage.errorBannerKey,
                message: authFailureMessage(failure, l10n),
              ),
              SizedBox(height: tokens.spacing.lg),
            ],
            AuthTextField(
              key: SignInPage.emailFieldKey,
              controller: _emailController,
              label: l10n.emailLabel,
              errorText: _emailError,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              onChanged: _clearFailureOnEdit,
              onBlur: _validateEmailOnBlur,
              onSubmitted: (_) => FocusScope.of(context).nextFocus(),
            ),
            SizedBox(height: tokens.spacing.lg),
            PasswordField(
              key: SignInPage.passwordFieldKey,
              controller: _passwordController,
              errorText: _passwordError,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onChanged: _clearFailureOnEdit,
              onBlur: _validatePasswordOnBlur,
              onSubmitted: (_) => _submit(),
            ),
            SizedBox(height: tokens.spacing.xl),
            AuthSubmitButton(
              key: SignInPage.submitButtonKey,
              label: l10n.signInButton,
              loadingLabel: l10n.loading,
              isLoading: isSubmitting,
              onPressed: _submit,
            ),
            SizedBox(height: tokens.spacing.lg),
            AuthPrompt(
              prompt: l10n.noAccountPrompt,
              linkLabel: l10n.signUpLink,
              linkKey: SignInPage.signUpLinkKey,
              onPressed: _openSignUp,
            ),
          ],
        ),
      ),
    );
  }
}
