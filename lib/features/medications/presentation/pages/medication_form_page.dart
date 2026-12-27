import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/time/recipient_time.dart';
import 'package:app_medicament/core/widgets/empty_state.dart';
import 'package:app_medicament/core/widgets/error_state.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/core/widgets/offline_banner.dart';
import 'package:app_medicament/features/care_space/domain/repositories/care_space_repository.dart';
import 'package:app_medicament/features/medications/domain/repositories/medication_repository.dart';
import 'package:app_medicament/features/medications/presentation/providers/medication_providers.dart';
import 'package:app_medicament/features/medications/presentation/widgets/medication_form.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class MedicationFormPage extends ConsumerWidget {
  const MedicationFormPage({super.key, this.medicationId});

  final String? medicationId;

  static const Key pageKey = Key('medication_form_page');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final membership = session is SessionSignedIn ? session.membership : null;
    if (session is! SessionSignedIn || membership == null) {
      return const SizedBox.shrink();
    }
    final spaceId = membership.spaceId;
    final uid = session.user.uid;
    final id = medicationId;

    if (id != null) {
      final query = (spaceId: spaceId, medicationId: id);
      final medicationAsync = ref.watch(medicationDetailsProvider(query));
      final recipientResult = ref
          .watch(careRecipientProvider((spaceId: spaceId, uid: uid)))
          .value;
      final timeZone = recipientResult is RecipientLoaded
          ? recipientResult.recipient?.timeZone ?? defaultRecipientTimeZone
          : defaultRecipientTimeZone;
      return Scaffold(
        key: pageKey,
        appBar: AppBar(title: Text(l10n.medicationEditTitle)),
        body: SafeArea(
          child: medicationAsync.when(
            loading: () => const _FormLoading(),
            error: (_, _) => ErrorState(
              message: l10n.medicationLoadError,
              onRetry: () => ref.invalidate(medicationDetailsProvider(query)),
            ),
            data: (result) => switch (result) {
              MedicationFailed(:final code) => _FormLoadFailure(
                code: code,
                onRetry: () => ref.invalidate(medicationDetailsProvider(query)),
              ),
              MedicationLoaded(:final medication) =>
                medication == null
                    ? EmptyState(
                        icon: Icons.medication_outlined,
                        message: l10n.medicationNotFound,
                      )
                    : MedicationForm(
                        key: ValueKey('edit_${medication.id}'),
                        spaceId: spaceId,
                        createdByUid: uid,
                        existing: medication,
                        recipientId: medication.recipientId,
                        recipientTimeZone: timeZone,
                      ),
            },
          ),
        ),
      );
    }

    final recipientQuery = (spaceId: spaceId, uid: uid);
    final recipientAsync = ref.watch(careRecipientProvider(recipientQuery));
    return Scaffold(
      key: pageKey,
      appBar: AppBar(title: Text(l10n.medicationAddTitle)),
      body: SafeArea(
        child: recipientAsync.when(
          loading: () => const _FormLoading(),
          error: (_, _) => ErrorState(
            message: l10n.medicationsCareProfileLoadError,
            onRetry: () =>
                ref.invalidate(careRecipientProvider(recipientQuery)),
          ),
          data: (result) => switch (result) {
            RecipientFailed() => ErrorState(
              message: l10n.medicationsCareProfileLoadError,
              onRetry: () =>
                  ref.invalidate(careRecipientProvider(recipientQuery)),
            ),
            RecipientLoaded(:final recipient) =>
              recipient == null
                  ? EmptyState(
                      icon: Icons.person_outline,
                      message: l10n.homeNoCareRecipient,
                    )
                  : MedicationForm(
                      key: const ValueKey('add'),
                      spaceId: spaceId,
                      createdByUid: uid,
                      existing: null,
                      recipientId: recipient.id,
                      recipientTimeZone: recipient.timeZone.trim().isEmpty
                          ? defaultRecipientTimeZone
                          : recipient.timeZone,
                    ),
          },
        ),
      ),
    );
  }
}

class _FormLoadFailure extends StatelessWidget {
  const _FormLoadFailure({required this.code, required this.onRetry});

  final MedicationFailureCode code;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final offline = code == MedicationFailureCode.unavailable;
    return Column(
      children: [
        if (offline)
          Padding(
            padding: EdgeInsets.all(tokens.spacing.lg),
            child: const OfflineBanner(),
          ),
        Expanded(
          child: ErrorState(
            message: l10n.medicationLoadError,
            onRetry: onRetry,
          ),
        ),
      ],
    );
  }
}

class _FormLoading extends StatelessWidget {
  const _FormLoading();

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.all(tokens.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LoadingSkeleton(height: 56),
          SizedBox(height: tokens.spacing.lg),
          const LoadingSkeleton(height: 56),
          SizedBox(height: tokens.spacing.md),
          const LoadingSkeleton(height: 56),
          SizedBox(height: tokens.spacing.xl),
          LoadingSkeleton(height: 160, borderRadius: tokens.cardRadius),
        ],
      ),
    );
  }
}
