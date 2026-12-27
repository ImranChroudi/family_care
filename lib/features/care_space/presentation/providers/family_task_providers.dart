import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/core/time/recipient_time.dart';
import 'package:app_medicament/features/care_space/domain/entities/family_task.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/family_task_repository.dart';
import 'package:app_medicament/features/care_space/domain/value_objects/family_task_draft.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

typedef TaskDatePicker = Future<DateTime?> Function(
  BuildContext context,
  DateTime initialDate,
);

final familyTasksProvider = StreamProvider.autoDispose
    .family<TasksResult, String>((ref, spaceId) {
      return ref
          .watch(familyTaskRepositoryProvider)
          .watchTasks(spaceId: spaceId);
    });

final taskDatePickerProvider = Provider<TaskDatePicker>((ref) {
  return (context, initialDate) => showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: initialDate,
    lastDate: initialDate.add(const Duration(days: 365)),
  );
});

class AddTaskState {
  const AddTaskState({this.isSaving = false, this.failureCode});

  final bool isSaving;
  final FamilyTaskFailureCode? failureCode;
}

final addTaskControllerProvider =
    NotifierProvider.autoDispose<AddTaskController, AddTaskState>(
      AddTaskController.new,
    );

class AddTaskController extends Notifier<AddTaskState> {
  @override
  AddTaskState build() => const AddTaskState();

  Future<bool> create({
    required String spaceId,
    required String createdByUid,
    required FamilyTaskDraft draft,
  }) async {
    if (state.isSaving) {
      return false;
    }
    state = const AddTaskState(isSaving: true);
    final result = await ref
        .read(familyTaskRepositoryProvider)
        .createTask(spaceId: spaceId, createdByUid: createdByUid, draft: draft);
    if (!ref.mounted) {
      return false;
    }
    switch (result) {
      case TaskMutationSuccess():
        state = const AddTaskState();
        return true;
      case TaskMutationFailed(:final code):
        state = AddTaskState(failureCode: code);
        return false;
    }
  }
}

class TaskToggleState {
  const TaskToggleState({
    this.updatingIds = const <String>{},
    this.failures = const <String, FamilyTaskFailureCode>{},
  });

  final Set<String> updatingIds;
  final Map<String, FamilyTaskFailureCode> failures;

  bool isUpdating(String taskId) => updatingIds.contains(taskId);

  FamilyTaskFailureCode? failureFor(String taskId) => failures[taskId];

  bool get hasUnavailableFailure =>
      failures.values.contains(FamilyTaskFailureCode.unavailable);
}

final taskToggleControllerProvider =
    NotifierProvider.autoDispose<TaskToggleController, TaskToggleState>(
      TaskToggleController.new,
    );

class TaskToggleController extends Notifier<TaskToggleState> {
  @override
  TaskToggleState build() => const TaskToggleState();

  /// Marks a task done or reopens it. A per-task in-flight lock blocks double
  /// taps, and the checkbox state is never updated optimistically.
  Future<bool> toggle({
    required String spaceId,
    required FamilyTask task,
    required String actorUid,
  }) async {
    if (state.isUpdating(task.id)) {
      return false;
    }
    final updatedFailures = Map<String, FamilyTaskFailureCode>.from(
      state.failures,
    )..remove(task.id);
    state = TaskToggleState(
      updatingIds: Set<String>.unmodifiable({...state.updatingIds, task.id}),
      failures: Map<String, FamilyTaskFailureCode>.unmodifiable(
        updatedFailures,
      ),
    );

    final result = await ref
        .read(familyTaskRepositoryProvider)
        .setTaskDone(
          spaceId: spaceId,
          taskId: task.id,
          done: !task.isDone,
          actorUid: actorUid,
        );
    if (!ref.mounted) {
      return false;
    }

    final updating = Set<String>.from(state.updatingIds)..remove(task.id);
    final failures = Map<String, FamilyTaskFailureCode>.from(state.failures)
      ..remove(task.id);
    switch (result) {
      case TaskMutationSuccess():
        state = TaskToggleState(
          updatingIds: Set<String>.unmodifiable(updating),
          failures: Map<String, FamilyTaskFailureCode>.unmodifiable(failures),
        );
        return true;
      case TaskMutationFailed(:final code):
        failures[task.id] = code;
        state = TaskToggleState(
          updatingIds: Set<String>.unmodifiable(updating),
          failures: Map<String, FamilyTaskFailureCode>.unmodifiable(failures),
        );
        return false;
    }
  }
}

String familyTaskFailureMessage(
  AppLocalizations l10n,
  FamilyTaskFailureCode code,
) {
  return switch (code) {
    FamilyTaskFailureCode.invalidInput => l10n.taskErrorInvalidInput,
    FamilyTaskFailureCode.invalidData => l10n.taskErrorInvalidData,
    FamilyTaskFailureCode.permissionDenied => l10n.taskErrorPermissionDenied,
    FamilyTaskFailureCode.unauthenticated => l10n.taskErrorUnauthenticated,
    FamilyTaskFailureCode.unavailable => l10n.taskErrorUnavailable,
    FamilyTaskFailureCode.unknown => l10n.taskErrorUnknown,
  };
}

String taskTitleErrorMessage(AppLocalizations l10n, TaskTitleError error) {
  return switch (error) {
    TaskTitleError.required => l10n.taskTitleRequired,
    TaskTitleError.tooLong => l10n.taskTitleTooLong,
  };
}

String memberRoleLabel(AppLocalizations l10n, SpaceRole role) {
  return switch (role) {
    SpaceRole.admin => l10n.familyRoleAdmin,
    SpaceRole.caregiver => l10n.familyRoleCaregiver,
    SpaceRole.careRecipient => l10n.familyRoleCareRecipient,
    SpaceRole.unknown => l10n.familyRoleUnknown,
  };
}

String taskAssigneeLabelText(
  AppLocalizations l10n,
  String? uid,
  Map<String, String> memberNames,
) {
  if (uid == null || uid.isEmpty) {
    return l10n.taskUnassigned;
  }
  return memberNames[uid] ?? l10n.medicationsUnknownMember;
}

String taskDueLabel({
  required AppLocalizations l10n,
  required MaterialLocalizations material,
  required DateTime dueAt,
  required String timeZone,
  required DateTime now,
}) {
  final dueLocal = recipientLocalTime(dueAt, timeZone);
  final dueDate = DateTime(dueLocal.year, dueLocal.month, dueLocal.day);
  final nowLocal = recipientLocalTime(now, timeZone);
  final today = DateTime(nowLocal.year, nowLocal.month, nowLocal.day);
  if (dueDate == today) {
    return l10n.taskDueTodayLabel;
  }
  if (dueDate == today.add(const Duration(days: 1))) {
    return l10n.taskDueTomorrowLabel;
  }
  return l10n.taskDueOn(material.formatMediumDate(dueDate));
}

DateTime? resolveTaskDueAt({
  required TaskDueOption option,
  DateTime? pickedDate,
  required DateTime now,
  required String timeZone,
}) {
  if (option == TaskDueOption.none) {
    return null;
  }
  final nowLocal = recipientLocalTime(now, timeZone);
  final today = DateTime(nowLocal.year, nowLocal.month, nowLocal.day);
  final DateTime localDate;
  switch (option) {
    case TaskDueOption.none:
      return null;
    case TaskDueOption.today:
      localDate = today;
    case TaskDueOption.tomorrow:
      localDate = today.add(const Duration(days: 1));
    case TaskDueOption.thisWeek:
      localDate = today.add(Duration(days: DateTime.sunday - today.weekday));
    case TaskDueOption.pickDate:
      final picked = pickedDate;
      if (picked == null) {
        return null;
      }
      localDate = DateTime(picked.year, picked.month, picked.day);
  }
  return recipientEndOfDayUtc(localDate, timeZone);
}
