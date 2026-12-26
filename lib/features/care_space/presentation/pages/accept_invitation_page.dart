import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_destinations.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/app_text_field.dart';
import 'package:app_medicament/core/widgets/email_verification_banner.dart';
import 'package:app_medicament/core/widgets/sign_out_button.dart';
import 'package:app_medicament/features/care_space/domain/value_objects/invitation_code.dart';
import 'package:app_medicament/features/care_space/presentation/providers/accept_invitation_controller.dart';
import 'package:app_medicament/features/care_space/presentation/providers/invitation_composer_controller.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/care_space_error_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Lets a signed-in user without a space join a family by pasting an
/// invitation link or compact code.
class AcceptInvitationPage extends ConsumerStatefulWidget {
  const AcceptInvitationPage({
    super.key,
    this.initialInvitationId,
    this.initialToken,
  });

  final String? initialInvitationId;
  final String? initialToken;

  static const Key pageKey = Key('accept_invitation_page');
  static const Key codeFieldKey = Key('accept_invitation_code');
  static const Key submitButtonKey = Key('accept_invitation_submit');

  @override
  ConsumerState<AcceptInvitationPage> createState() =>
      _AcceptInvitationPageState();
}

class _AcceptInvitationPageState extends ConsumerState<AcceptInvitationPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: _initialCode());
  }

  @override
  void didUpdateWidget(covariant AcceptInvitationPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialInvitationId != widget.initialInvitationId ||
        oldWidget.initialToken != widget.initialToken) {
      final initial = _initialCode();
      if (initial.isNotEmpty) {
        _codeController.text = initial;
      }
    }
  }

  String _initialCode() {
    final invitationId = widget.initialInvitationId?.trim();
    final token = widget.initialToken?.trim();
    if (invitationId == null ||
        invitationId.isEmpty ||
        token == null ||
        token.isEmpty) {
      return '';
    }
    return '$invitationId.$token';
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (ref.read(acceptInvitationControllerProvider).isSubmitting) {
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final session = ref.read(sessionProvider);
    if (session is! SessionSignedIn || !session.user.emailVerified) {
      return;
    }
    final code = InvitationCodeParser.parse(_codeController.text);
    if (code == null) {
      return;
    }
    final accepted = await ref
        .read(acceptInvitationControllerProvider.notifier)
        .submit(code: code, uid: session.user.uid);
    if (!accepted || !mounted) {
      return;
    }
    context.go(AppDestination.home.path);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final session = ref.watch(sessionProvider);
    if (session is! SessionSignedIn) {
      return const SizedBox.shrink();
    }
    final isVerified = session.user.emailVerified;
    final state = ref.watch(acceptInvitationControllerProvider);
    final failureCode = state.failureCode;
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return Scaffold(
      key: AcceptInvitationPage.pageKey,
      appBar: AppBar(title: Text(l10n.acceptInvitationTitle)),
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
                            l10n.acceptInvitationIntro,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          if (!isVerified) ...[
                            SizedBox(height: tokens.spacing.lg),
                            CareSpaceErrorBanner(
                              message:
                                  l10n.acceptInvitationVerificationRequired,
                            ),
                          ],
                          SizedBox(height: tokens.spacing.xl),
                          AppTextField(
                            key: AcceptInvitationPage.codeFieldKey,
                            controller: _codeController,
                            label: l10n.acceptInvitationCodeLabel,
                            keyboardType: TextInputType.url,
                            textInputAction: TextInputAction.done,
                            enabled: !state.isSubmitting && isVerified,
                            prefixIcon: Icons.link_outlined,
                            onFieldSubmitted: (_) => _submit(),
                            validator: (value) {
                              final raw = (value ?? '').trim();
                              if (raw.isEmpty) {
                                return l10n.acceptInvitationCodeRequired;
                              }
                              if (InvitationCodeParser.parse(raw) == null) {
                                return l10n.acceptInvitationCodeInvalid;
                              }
                              return null;
                            },
                          ),
                          if (failureCode != null) ...[
                            SizedBox(height: tokens.spacing.lg),
                            CareSpaceErrorBanner(
                              message: invitationFailureMessage(
                                l10n,
                                failureCode,
                              ),
                            ),
                          ],
                          SizedBox(height: tokens.spacing.xl),
                          FilledButton(
                            key: AcceptInvitationPage.submitButtonKey,
                            onPressed: state.isSubmitting || !isVerified
                                ? null
                                : _submit,
                            child: state.isSubmitting
                                ? _AcceptLoading(label: l10n.loading)
                                : Text(l10n.acceptInvitationButton),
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

class _AcceptLoading extends StatelessWidget {
  const _AcceptLoading({required this.label});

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
