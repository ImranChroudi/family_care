import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/time/recipient_time.dart';
import 'package:app_medicament/core/widgets/empty_state.dart';
import 'package:app_medicament/core/widgets/error_state.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/features/appointments/presentation/widgets/appointment_form.dart';
import 'package:app_medicament/features/care_space/domain/repositories/care_space_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AppointmentFormPage extends ConsumerWidget {
  const AppointmentFormPage({super.key});

  static const Key pageKey = Key('appointment_form_page');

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
    final recipientQuery = (spaceId: spaceId, uid: uid);
    final recipientAsync = ref.watch(careRecipientProvider(recipientQuery));

    return Scaffold(
      key: pageKey,
      appBar: AppBar(title: Text(l10n.appointmentAddTitle)),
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
                  : AppointmentForm(
                      key: const ValueKey('add'),
                      spaceId: spaceId,
                      createdByUid: uid,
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
          SizedBox(height: tokens.spacing.md),
          const LoadingSkeleton(height: 56),
          SizedBox(height: tokens.spacing.xl),
          LoadingSkeleton(height: 160, borderRadius: tokens.cardRadius),
        ],
      ),
    );
  }
}
