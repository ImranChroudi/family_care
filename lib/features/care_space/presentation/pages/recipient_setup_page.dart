import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/app_text_field.dart';
import 'package:app_medicament/core/widgets/email_verification_banner.dart';
import 'package:app_medicament/core/widgets/sign_out_button.dart';
import 'package:app_medicament/features/care_space/presentation/providers/recipient_setup_controller.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/care_space_error_banner.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/relationship_chips_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class RecipientSetupPage extends ConsumerStatefulWidget {
  const RecipientSetupPage({super.key});

  static const Key pageKey = Key('recipient_setup_page');
  static const Key nameFieldKey = Key('recipient_setup_name');
  static const Key customRelationshipFieldKey = Key(
    'recipient_setup_custom_relationship',
  );
  static const Key submitButtonKey = Key('recipient_setup_submit');
  static const Key haveInvitationButtonKey = Key(
    'recipient_setup_have_invitation',
  );

  @override
  ConsumerState<RecipientSetupPage> createState() => _RecipientSetupPageState();
}

class _RecipientSetupPageState extends ConsumerState<RecipientSetupPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _customRelationshipController = TextEditingController();
  RelationshipChoice? _relationship;

  @override
  void dispose() {
    _nameController.dispose();
    _customRelationshipController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (ref.read(recipientSetupControllerProvider).isLoading) {
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final session = ref.read(sessionProvider);
    if (session is! SessionSignedIn) {
      return;
    }

    final l10n = AppLocalizations.of(context);
    final recipientName = _nameController.text.trim();
    final relationship = _relationship;
    final relationshipLabel = relationship == RelationshipChoice.other
        ? _customRelationshipController.text.trim()
        : relationship?.chipLabel(l10n) ?? '';

    final created = await ref
        .read(recipientSetupControllerProvider.notifier)
        .submit(
          user: session.user,
          recipientName: recipientName,
          relationshipLabel: relationshipLabel,
          spaceName: buildFamilySpaceName(l10n, recipientName),
        );
    if (!created) {
      return;
    }
    if (!mounted) {
      return;
    }
    context.go(AppRoutes.inviteSetup);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(recipientSetupControllerProvider);
    final failureCode = state.failureCode;
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final isOther = _relationship == RelationshipChoice.other;

    return Scaffold(
      key: RecipientSetupPage.pageKey,
      appBar: AppBar(title: Text(l10n.recipientSetupTitle)),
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
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.setupStepIndicator(1, 2),
                            style: theme.textTheme.bodyMedium,
                          ),
                          SizedBox(height: tokens.spacing.sm),
                          Text(
                            l10n.recipientSetupHeading,
                            style: theme.textTheme.headlineMedium,
                          ),
                          SizedBox(height: tokens.spacing.sm),
                          Text(
                            l10n.recipientSetupIntro,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          SizedBox(height: tokens.spacing.xl),
                          AppTextField(
                            key: RecipientSetupPage.nameFieldKey,
                            controller: _nameController,
                            label: l10n.recipientNameLabel,
                            keyboardType: TextInputType.name,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.name],
                            enabled: !state.isLoading,
                            prefixIcon: Icons.person_outline,
                            validator: (value) {
                              final error =
                                  RecipientSetupValidator.validateRecipientName(
                                    value,
                                  );
                              return error == null
                                  ? null
                                  : recipientSetupFieldErrorMessage(
                                      l10n,
                                      error,
                                    );
                            },
                          ),
                          SizedBox(height: tokens.spacing.xl),
                          RelationshipChipsField(
                            selected: _relationship,
                            enabled: !state.isLoading,
                            onChanged: (choice) {
                              setState(() => _relationship = choice);
                            },
                          ),
                          if (isOther) ...[
                            SizedBox(height: tokens.spacing.lg),
                            AppTextField(
                              key:
                                  RecipientSetupPage.customRelationshipFieldKey,
                              controller: _customRelationshipController,
                              label: l10n.relationshipCustomLabel,
                              helperText: l10n.relationshipCustomHelper,
                              textInputAction: TextInputAction.done,
                              enabled: !state.isLoading,
                              onFieldSubmitted: (_) => _submit(),
                              validator: (value) {
                                final error =
                                    RecipientSetupValidator.validateCustomRelationship(
                                      value,
                                    );
                                return error == null
                                    ? null
                                    : recipientSetupFieldErrorMessage(
                                        l10n,
                                        error,
                                      );
                              },
                            ),
                          ],
                          if (failureCode != null) ...[
                            SizedBox(height: tokens.spacing.lg),
                            CareSpaceErrorBanner(
                              message: careSpaceFailureMessage(
                                l10n,
                                failureCode,
                              ),
                            ),
                          ],
                          SizedBox(height: tokens.spacing.xl),
                          FilledButton(
                            key: RecipientSetupPage.submitButtonKey,
                            onPressed: state.isLoading ? null : _submit,
                            child: state.isLoading
                                ? _SetupButtonLoading(label: l10n.loading)
                                : Text(l10n.saveAndContinue),
                          ),
                          SizedBox(height: tokens.spacing.md),
                          OutlinedButton(
                            key: RecipientSetupPage.haveInvitationButtonKey,
                            onPressed: state.isLoading
                                ? null
                                : () => context.go(AppRoutes.acceptInvitation),
                            child: Text(l10n.recipientSetupHaveInvitation),
                          ),
                          SizedBox(height: tokens.spacing.xl),
                          const Center(child: SignOutButton()),
                        ],
                      ),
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

class _SetupButtonLoading extends StatelessWidget {
  const _SetupButtonLoading({required this.label});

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
