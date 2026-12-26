import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/app_text_field.dart';
import 'package:app_medicament/features/care_space/presentation/providers/invitation_composer_controller.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/care_space_error_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Shared invite-by-email form used in the setup step and the Family sheet.
class InviteFamilyForm extends ConsumerStatefulWidget {
  const InviteFamilyForm({
    super.key,
    required this.spaceId,
    required this.onCompleted,
  });

  final String spaceId;
  final VoidCallback onCompleted;

  static const Key emailFieldKey = Key('invite_email_field');
  static const Key addButtonKey = Key('invite_add_button');
  static const Key continueButtonKey = Key('invite_continue_button');
  static const Key listKey = Key('invite_email_list');

  static Key emailRowKey(String email) => ValueKey('invite_email_$email');
  static Key removeButtonKey(String email) => ValueKey('invite_remove_$email');

  @override
  ConsumerState<InviteFamilyForm> createState() => _InviteFamilyFormState();
}

class _InviteFamilyFormState extends ConsumerState<InviteFamilyForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _addEmail() {
    final state = ref.read(invitationComposerControllerProvider);
    if (state.isSending) {
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final error = ref
        .read(invitationComposerControllerProvider.notifier)
        .addEmail(_emailController.text);
    if (error != null) {
      return;
    }
    _emailController.clear();
    _formKey.currentState?.reset();
  }

  Future<void> _continue() async {
    final failure = await ref
        .read(invitationComposerControllerProvider.notifier)
        .send(spaceId: widget.spaceId);
    if (!mounted) {
      return;
    }
    if (failure == null) {
      widget.onCompleted();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(invitationComposerControllerProvider);
    final failureCode = state.failureCode;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  key: InviteFamilyForm.emailFieldKey,
                  controller: _emailController,
                  label: l10n.inviteEmailLabel,
                  helperText: l10n.inviteEmailHelper,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.email],
                  enabled: !state.isSending,
                  prefixIcon: Icons.email_outlined,
                  onFieldSubmitted: (_) => _addEmail(),
                  validator: (value) {
                    final error = InviteEmailValidator.validate(
                      value,
                      existing: state.emails,
                    );
                    return error == null
                        ? null
                        : inviteEmailErrorMessage(l10n, error);
                  },
                ),
              ),
              SizedBox(width: tokens.spacing.sm),
              SizedBox(
                height: tokens.minTapTarget + tokens.spacing.sm,
                child: FilledButton.tonal(
                  key: InviteFamilyForm.addButtonKey,
                  onPressed: state.isSending ? null : _addEmail,
                  child: Text(l10n.inviteAddButton),
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spacing.lg),
          if (state.emails.isEmpty)
            Text(
              l10n.inviteFamilyEmptyList,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else
            Column(
              key: InviteFamilyForm.listKey,
              children: [
                for (final email in state.emails)
                  Padding(
                    padding: EdgeInsets.only(bottom: tokens.spacing.sm),
                    child: _InviteEmailRow(
                      key: InviteFamilyForm.emailRowKey(email),
                      email: email,
                      enabled: !state.isSending,
                      onRemove: () => ref
                          .read(invitationComposerControllerProvider.notifier)
                          .removeEmail(email),
                    ),
                  ),
              ],
            ),
          if (failureCode != null) ...[
            SizedBox(height: tokens.spacing.sm),
            CareSpaceErrorBanner(
              message: invitationFailureMessage(l10n, failureCode),
            ),
          ],
          SizedBox(height: tokens.spacing.xl),
          FilledButton(
            key: InviteFamilyForm.continueButtonKey,
            onPressed: state.isSending ? null : _continue,
            child: state.isSending
                ? _ButtonLoading(label: l10n.loading)
                : Text(l10n.inviteContinueButton),
          ),
        ],
      ),
    );
  }
}

class _InviteEmailRow extends StatelessWidget {
  const _InviteEmailRow({
    super.key,
    required this.email,
    required this.enabled,
    required this.onRemove,
  });

  final String email;
  final bool enabled;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(tokens.inputRadius),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          tokens.spacing.lg,
          tokens.spacing.xs,
          tokens.spacing.xs,
          tokens.spacing.xs,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                email,
                style: theme.textTheme.bodyLarge,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              key: InviteFamilyForm.removeButtonKey(email),
              tooltip: l10n.inviteRemoveEmailTooltip,
              onPressed: enabled ? onRemove : null,
              icon: const Icon(Icons.close),
              constraints: BoxConstraints(
                minWidth: tokens.minTapTarget,
                minHeight: tokens.minTapTarget,
              ),
            ),
          ],
        ),
      ),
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
