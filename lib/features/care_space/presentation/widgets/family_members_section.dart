import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_member.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/family_member_card.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/inline_retry_error.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class FamilyMembersSection extends ConsumerWidget {
  const FamilyMembersSection({super.key, required this.spaceId});

  final String spaceId;

  static const Key retryButtonKey = Key('family_members_retry');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final async = ref.watch(spaceMembersProvider(spaceId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.familyMembersTitle, style: theme.textTheme.titleMedium),
        SizedBox(height: tokens.spacing.sm),
        async.when(
          loading: () => Column(
            children: [
              LoadingSkeleton(height: 72, borderRadius: tokens.cardRadius),
              SizedBox(height: tokens.spacing.sm),
              LoadingSkeleton(height: 72, borderRadius: tokens.cardRadius),
            ],
          ),
          error: (_, _) => InlineRetryError(
            message: l10n.familyMembersLoadError,
            onRetry: () => ref.invalidate(spaceMembersProvider(spaceId)),
            retryKey: retryButtonKey,
          ),
          data: (result) => switch (result) {
            MembersFailed() => InlineRetryError(
              message: l10n.familyMembersLoadError,
              onRetry: () => ref.invalidate(spaceMembersProvider(spaceId)),
              retryKey: retryButtonKey,
            ),
            MembersLoaded(:final members) => _MemberList(
              members: [
                for (final member in members)
                  if (member.status == MemberStatus.active) member,
              ],
            ),
          },
        ),
      ],
    );
  }
}

class _MemberList extends StatelessWidget {
  const _MemberList({required this.members});

  final List<SpaceMember> members;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    if (members.isEmpty) {
      return Text(
        l10n.familyNoMembers,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < members.length; index++) ...[
          FamilyMemberCard(member: members[index]),
          if (index < members.length - 1) SizedBox(height: tokens.spacing.sm),
        ],
      ],
    );
  }
}
