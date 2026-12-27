import 'dart:async';

import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/theme/app_theme_extension.dart';
import 'package:app_medicament/core/time/clock_providers.dart';
import 'package:app_medicament/core/time/recipient_time.dart';
import 'package:app_medicament/core/widgets/empty_state.dart';
import 'package:app_medicament/core/widgets/loading_skeleton.dart';
import 'package:app_medicament/core/widgets/offline_banner.dart';
import 'package:app_medicament/features/care_space/domain/entities/family_task.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_member.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/care_space_repository.dart';
import 'package:app_medicament/features/care_space/domain/repositories/family_task_repository.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:app_medicament/features/care_space/presentation/providers/family_task_providers.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/add_task_sheet.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/care_space_error_banner.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/family_task_tile.dart';
import 'package:app_medicament/features/care_space/presentation/widgets/inline_retry_error.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class FamilyTasksSection extends ConsumerWidget {
  const FamilyTasksSection({
    super.key,
    required this.spaceId,
    required this.currentUid,
  });

  final String spaceId;
  final String currentUid;

  static const Key addTaskButtonKey = Key('family_add_task_button');
  static const Key retryButtonKey = Key('family_tasks_retry');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    final tasksAsync = ref.watch(familyTasksProvider(spaceId));
    final membersAsync = ref.watch(spaceMembersProvider(spaceId));
    final recipientAsync = ref.watch(
      careRecipientProvider((spaceId: spaceId, uid: currentUid)),
    );
    final toggleState = ref.watch(taskToggleControllerProvider);
    final now = ref.watch(currentInstantProvider)();

    final membersResult = membersAsync.value;
    final activeMembers = membersResult is MembersLoaded
        ? [
            for (final member in membersResult.members)
              if (member.status == MemberStatus.active) member,
          ]
        : const <SpaceMember>[];
    final assignableMembers = [
      for (final member in activeMembers)
        if (member.role == SpaceRole.admin ||
            member.role == SpaceRole.caregiver)
          member,
    ];
    final memberNames = <String, String>{
      for (final member in activeMembers) member.uid: member.displayName,
    };
    final recipientResult = recipientAsync.value;
    final timeZone = switch (recipientResult) {
      RecipientLoaded(:final recipient) when recipient != null =>
        recipient.timeZone,
      _ => defaultRecipientTimeZone,
    };

    final tasksOffline =
        tasksAsync.value is TasksFailed &&
        (tasksAsync.value as TasksFailed).code ==
            FamilyTaskFailureCode.unavailable;
    final membersOffline =
        membersResult is MembersFailed &&
        membersResult.code == MemberFailureCode.unavailable;
    final isOffline =
        tasksOffline || membersOffline || toggleState.hasUnavailableFailure;

    FamilyTaskFailureCode? firstFailure;
    for (final code in toggleState.failures.values) {
      firstFailure ??= code;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.familyTasksTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            SizedBox(width: tokens.spacing.sm),
            FilledButton.icon(
              key: addTaskButtonKey,
              onPressed: assignableMembers.isEmpty
                  ? null
                  : () => _openAddSheet(
                      context,
                      ref,
                      assignableMembers: assignableMembers,
                      timeZone: timeZone,
                    ),
              icon: const Icon(Icons.add_task_outlined),
              label: Text(l10n.familyAddTask),
            ),
          ],
        ),
        SizedBox(height: tokens.spacing.sm),
        if (isOffline) ...[
          const OfflineBanner(),
          SizedBox(height: tokens.spacing.sm),
        ],
        tasksAsync.when(
          loading: () => Column(
            children: [
              for (var index = 0; index < 3; index++) ...[
                LoadingSkeleton(height: 76, borderRadius: tokens.cardRadius),
                SizedBox(height: tokens.spacing.sm),
              ],
            ],
          ),
          error: (_, _) => InlineRetryError(
            message: l10n.familyTasksLoadError,
            onRetry: () => ref.invalidate(familyTasksProvider(spaceId)),
            retryKey: retryButtonKey,
          ),
          data: (result) => switch (result) {
            TasksFailed() => InlineRetryError(
              message: l10n.familyTasksLoadError,
              onRetry: () => ref.invalidate(familyTasksProvider(spaceId)),
              retryKey: retryButtonKey,
            ),
            TasksLoaded(:final tasks) when tasks.isEmpty => EmptyState(
              icon: Icons.assignment_outlined,
              title: l10n.familyNoTasksTitle,
              message: l10n.familyNoTasksMessage,
            ),
            TasksLoaded(:final tasks) => _TaskList(
              tasks: tasks,
              memberNames: memberNames,
              toggleState: toggleState,
              timeZone: timeZone,
              now: now,
              onToggle: (task) {
                unawaited(
                  ref
                      .read(taskToggleControllerProvider.notifier)
                      .toggle(
                        spaceId: spaceId,
                        task: task,
                        actorUid: currentUid,
                      ),
                );
              },
            ),
          },
        ),
        if (firstFailure != null) ...[
          SizedBox(height: tokens.spacing.sm),
          CareSpaceErrorBanner(
            message: familyTaskFailureMessage(l10n, firstFailure),
          ),
        ],
      ],
    );
  }

  Future<void> _openAddSheet(
    BuildContext context,
    WidgetRef ref, {
    required List<SpaceMember> assignableMembers,
    required String timeZone,
  }) async {
    final l10n = AppLocalizations.of(context);
    final created = await showAddTaskSheet(
      context,
      spaceId: spaceId,
      currentUid: currentUid,
      members: assignableMembers,
      recipientTimeZone: timeZone,
    );
    if (created == true && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.familyTaskAdded)));
    }
  }
}

class _TaskList extends StatelessWidget {
  const _TaskList({
    required this.tasks,
    required this.memberNames,
    required this.toggleState,
    required this.timeZone,
    required this.now,
    required this.onToggle,
  });

  final List<FamilyTask> tasks;
  final Map<String, String> memberNames;
  final TaskToggleState toggleState;
  final String timeZone;
  final DateTime now;
  final ValueChanged<FamilyTask> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeExtension.of(context);
    final material = MaterialLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < tasks.length; index++) ...[
          Builder(
            builder: (context) {
              final task = tasks[index];
              final dueAt = task.dueAt;
              final dueText = dueAt == null
                  ? null
                  : taskDueLabel(
                      l10n: l10n,
                      material: material,
                      dueAt: dueAt,
                      timeZone: timeZone,
                      now: now,
                    );
              return FamilyTaskTile(
                task: task,
                assigneeName: taskAssigneeLabelText(
                  l10n,
                  task.assignedToUid,
                  memberNames,
                ),
                dueText: dueText,
                isUpdating: toggleState.isUpdating(task.id),
                onToggle: () => onToggle(task),
              );
            },
          ),
          if (index < tasks.length - 1) SizedBox(height: tokens.spacing.sm),
        ],
      ],
    );
  }
}
