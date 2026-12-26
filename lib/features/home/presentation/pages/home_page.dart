import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/router/app_routes.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/empty_state.dart';
import 'package:app_medicament/core/widgets/error_state.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/features/care_space/domain/entities/care_recipient.dart';
import 'package:app_medicament/features/care_space/domain/repositories/care_space_repository.dart';
import 'package:app_medicament/features/home/presentation/widgets/care_profile_card.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const Key pageKey = Key('home_page');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final session = ref.watch(sessionProvider);
    final membership = session is SessionSignedIn ? session.membership : null;
    if (session is! SessionSignedIn || membership == null) {
      return const SizedBox.shrink();
    }

    final user = session.user;
    final query = (spaceId: membership.spaceId, uid: user.uid);
    final recipientAsync = ref.watch(careRecipientProvider(query));
    final displayName = user.fullName.trim().isNotEmpty
        ? user.fullName.trim()
        : user.email;

    return Column(
      key: pageKey,
      children: [
        Expanded(
          child: recipientAsync.when(
            loading: () => const _HomeLoading(),
            error: (_, _) => ErrorState(
              message: l10n.homeCareProfileLoadError,
              onRetry: () => ref.invalidate(careRecipientProvider(query)),
            ),
            data: (result) => switch (result) {
              RecipientLoaded(:final recipient) =>
                recipient == null
                    ? EmptyState(
                        icon: Icons.person_outline,
                        title: l10n.homeCareProfileTitle,
                        message: l10n.homeNoCareRecipient,
                      )
                    : _HomeContent(
                        displayName: displayName,
                        recipient: recipient,
                      ),
              RecipientFailed() => ErrorState(
                message: l10n.homeCareProfileLoadError,
                onRetry: () => ref.invalidate(careRecipientProvider(query)),
              ),
            },
          ),
        ),
        if (kDebugMode)
          Padding(
            padding: EdgeInsets.all(tokens.spacing.lg),
            child: OutlinedButton.icon(
              onPressed: () => context.push(AppRoutes.emulatorCheck),
              icon: const Icon(Icons.fact_check_outlined),
              label: Text(l10n.emulatorCheckEntry),
            ),
          ),
      ],
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.displayName, required this.recipient});

  final String displayName;
  final CareRecipient recipient;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(tokens.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.homeGreeting(displayName),
            style: theme.textTheme.headlineMedium,
          ),
          SizedBox(height: tokens.spacing.xl),
          Text(l10n.homeCareProfileTitle, style: theme.textTheme.titleMedium),
          SizedBox(height: tokens.spacing.sm),
          CareProfileCard(recipient: recipient),
          SizedBox(height: tokens.spacing.xl),
          Text(
            l10n.homeComingSoonMessage,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeLoading extends StatelessWidget {
  const _HomeLoading();

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeExtension.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.all(tokens.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const LoadingSkeleton(height: 32, width: 200),
          SizedBox(height: tokens.spacing.xl),
          const LoadingSkeleton(height: 20, width: 120),
          SizedBox(height: tokens.spacing.sm),
          LoadingSkeleton(height: 112, borderRadius: tokens.cardRadius),
        ],
      ),
    );
  }
}
