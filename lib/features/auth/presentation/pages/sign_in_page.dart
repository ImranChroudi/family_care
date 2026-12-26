import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/app_text_field.dart';
import 'package:app_medicament/features/auth/presentation/providers/auth_controller.dart';
import 'package:app_medicament/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:app_medicament/features/auth/presentation/widgets/forgot_password_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  static const Key pageKey = Key('sign_in_page');
  static const Key submitButtonKey = Key('sign_in_submit');
  static const Key forgotPasswordKey = Key('forgot_password_action');

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      ref
          .read(signInControllerProvider.notifier)
          .submit(
            email: _emailController.text,
            password: _passwordController.text,
          );
    }
  }

  Future<void> _openForgotPassword() async {
    await showDialog<void>(
      context: context,
      builder: (context) =>
          ForgotPasswordDialog(initialEmail: _emailController.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final state = ref.watch(signInControllerProvider);
    final failureCode = state.failureCode;

    return Scaffold(
      key: SignInPage.pageKey,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(tokens.spacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _AuthHeader(
                      title: l10n.signInTitle,
                      subtitle: l10n.signInSubtitle,
                    ),
                    SizedBox(height: tokens.spacing.xl),
                    AppTextField(
                      controller: _emailController,
                      label: l10n.emailLabel,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      enabled: !state.isLoading,
                      prefixIcon: Icons.email_outlined,
                      validator: (value) {
                        final error = AuthInputValidator.validateEmail(value);
                        return error == null
                            ? null
                            : authFieldErrorMessage(l10n, error);
                      },
                    ),
                    SizedBox(height: tokens.spacing.md),
                    AppTextField(
                      controller: _passwordController,
                      label: l10n.passwordLabel,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      enabled: !state.isLoading,
                      prefixIcon: Icons.lock_outline,
                      onFieldSubmitted: (_) => _submit(),
                      validator: (value) {
                        final error = AuthInputValidator.validateSignInPassword(
                          value,
                        );
                        return error == null
                            ? null
                            : authFieldErrorMessage(l10n, error);
                      },
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        key: SignInPage.forgotPasswordKey,
                        onPressed: state.isLoading ? null : _openForgotPassword,
                        child: Text(l10n.forgotPassword),
                      ),
                    ),
                    if (failureCode != null) ...[
                      AuthErrorBanner(
                        message: authFailureMessage(l10n, failureCode),
                      ),
                      SizedBox(height: tokens.spacing.md),
                    ],
                    FilledButton(
                      key: SignInPage.submitButtonKey,
                      onPressed: state.isLoading ? null : _submit,
                      child: state.isLoading
                          ? _ButtonLoading(label: l10n.loading)
                          : Text(l10n.signInButton),
                    ),
                    SizedBox(height: tokens.spacing.sm),
                    TextButton(
                      onPressed: state.isLoading
                          ? null
                          : () {
                              final from = GoRouterState.of(context)
                                  .uri
                                  .queryParameters['from'];
                              context.go(
                                AppRoutes.withFrom(AppRoutes.signUp, from),
                              );
                            },
                      child: Text(l10n.signUpLink),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthHeader extends StatelessWidget {
  const _AuthHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);

    return Column(
      children: [
        ExcludeSemantics(
          child: Icon(
            Icons.family_restroom_outlined,
            size: tokens.iconLarge,
            color: theme.colorScheme.primary,
          ),
        ),
        SizedBox(height: tokens.spacing.md),
        Text(
          title,
          style: theme.textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: tokens.spacing.sm),
        Text(
          subtitle,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ButtonLoading extends StatelessWidget {
  const _ButtonLoading({required this.label});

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
