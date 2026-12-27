import 'package:app_medicament/features/care_space/domain/entities/family_task.dart';
import 'package:app_medicament/features/care_space/domain/value_objects/family_task_draft.dart';

/// Friendly failure categories mapped from Firestore errors.
enum FamilyTaskFailureCode {
  invalidInput,
  invalidData,
  permissionDenied,
  unauthenticated,
  unavailable,
  unknown,
}

sealed class TasksResult {
  const TasksResult();
}

final class TasksLoaded extends TasksResult {
  const TasksLoaded(this.tasks);

  final List<FamilyTask> tasks;
}

final class TasksFailed extends TasksResult {
  const TasksFailed(this.code);

  final FamilyTaskFailureCode code;
}

sealed class TaskMutationResult {
  const TaskMutationResult();
}

final class TaskMutationSuccess extends TaskMutationResult {
  const TaskMutationSuccess();
}

final class TaskMutationFailed extends TaskMutationResult {
  const TaskMutationFailed(this.code);

  final FamilyTaskFailureCode code;
}

/// Task operations exposed to the app. Screens never call Firebase directly.
abstract interface class FamilyTaskRepository {
  Stream<TasksResult> watchTasks({required String spaceId});

  Future<TaskMutationResult> createTask({
    required String spaceId,
    required String createdByUid,
    required FamilyTaskDraft draft,
  });

  Future<TaskMutationResult> setTaskDone({
    required String spaceId,
    required String taskId,
    required bool done,
    required String actorUid,
  });
}
