import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/app_text_field.dart';
import 'package:app_medicament/features/auth/presentation/providers/auth_controller.dart';
import 'package:app_medicament/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  static const Key pageKey = Key('sign_up_page');
  static const Key submitButtonKey = Key('sign_up_submit');

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      ref
          .read(signUpControllerProvider.notifier)
          .submit(
            name: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final state = ref.watch(signUpControllerProvider);
    final failureCode = state.failureCode;

    return Scaffold(
      key: SignUpPage.pageKey,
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
                    ExcludeSemantics(
                      child: Icon(
                        Icons.family_restroom_outlined,
                        size: tokens.iconLarge,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    SizedBox(height: tokens.spacing.md),
                    Text(
                      l10n.signUpTitle,
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: tokens.spacing.sm),
                    Text(
                      l10n.signUpSubtitle,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: tokens.spacing.xl),
                    AppTextField(
                      controller: _nameController,
                      label: l10n.nameLabel,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      enabled: !state.isLoading,
                      prefixIcon: Icons.person_outline,
                      validator: (value) {
                        final error = AuthInputValidator.validateName(value);
                        return error == null
                            ? null
                            : authFieldErrorMessage(l10n, error);
                      },
                    ),
                    SizedBox(height: tokens.spacing.md),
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
                      helperText: l10n.passwordHelper,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.newPassword],
                      enabled: !state.isLoading,
                      prefixIcon: Icons.lock_outline,
                      onFieldSubmitted: (_) => _submit(),
                      validator: (value) {
                        final error = AuthInputValidator.validateSignUpPassword(
                          value,
                        );
                        return error == null
                            ? null
                            : authFieldErrorMessage(l10n, error);
                      },
                    ),
                    SizedBox(height: tokens.spacing.sm),
                    Text(
                      l10n.verificationEmailNotice,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (failureCode != null) ...[
                      SizedBox(height: tokens.spacing.md),
                      AuthErrorBanner(
                        message: authFailureMessage(l10n, failureCode),
                      ),
                    ],
                    SizedBox(height: tokens.spacing.lg),
                    FilledButton(
                      key: SignUpPage.submitButtonKey,
                      onPressed: state.isLoading ? null : _submit,
                      child: state.isLoading
                          ? _SignUpLoading(label: l10n.loading)
                          : Text(l10n.signUpButton),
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
                                AppRoutes.withFrom(AppRoutes.signIn, from),
                              );
                            },
                      child: Text(l10n.signInLink),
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

class _SignUpLoading extends StatelessWidget {
  const _SignUpLoading({required this.label});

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
