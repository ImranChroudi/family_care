import 'dart:async';

import 'package:app_medicament/features/care_space/domain/entities/family_task.dart';
import 'package:app_medicament/features/care_space/domain/repositories/family_task_repository.dart';
import 'package:app_medicament/features/care_space/domain/value_objects/family_task_draft.dart';

class FakeFamilyTaskRepository implements FamilyTaskRepository {
  final StreamController<TasksResult> _controller =
      StreamController<TasksResult>.broadcast();

  TasksResult tasksResult = const TasksLoaded(<FamilyTask>[]);
  Completer<void>? tasksGate;
  int watchCalls = 0;
  String? lastWatchSpaceId;

  int createCalls = 0;
  String? lastCreateSpaceId;
  String? lastCreateCreatedByUid;
  FamilyTaskDraft? lastCreateDraft;
  FamilyTaskFailureCode? createFailureCode;
  Completer<void>? createPending;

  int setDoneCalls = 0;
  final List<({String spaceId, String taskId, bool done, String actorUid})>
  setDoneRequests = [];
  FamilyTaskFailureCode? setDoneFailureCode;
  Completer<void>? setDonePending;

  void emitTasks(TasksResult result) {
    tasksResult = result;
    _controller.add(result);
  }

  Future<void> dispose() => _controller.close();

  @override
  Stream<TasksResult> watchTasks({required String spaceId}) {
    watchCalls++;
    lastWatchSpaceId = spaceId;
    return _stream();
  }

  Stream<TasksResult> _stream() async* {
    final gate = tasksGate;
    if (gate != null) {
      await gate.future;
    }
    yield tasksResult;
    yield* _controller.stream;
  }

  @override
  Future<TaskMutationResult> createTask({
    required String spaceId,
    required String createdByUid,
    required FamilyTaskDraft draft,
  }) async {
    createCalls++;
    lastCreateSpaceId = spaceId;
    lastCreateCreatedByUid = createdByUid;
    lastCreateDraft = draft;
    final pending = createPending;
    if (pending != null) {
      await pending.future;
    }
    final failure = createFailureCode;
    if (failure != null) {
      return TaskMutationFailed(failure);
    }
    return const TaskMutationSuccess();
  }

  @override
  Future<TaskMutationResult> setTaskDone({
    required String spaceId,
    required String taskId,
    required bool done,
    required String actorUid,
  }) async {
    setDoneCalls++;
    setDoneRequests.add((
      spaceId: spaceId,
      taskId: taskId,
      done: done,
      actorUid: actorUid,
    ));
    final pending = setDonePending;
    if (pending != null) {
      await pending.future;
    }
    final failure = setDoneFailureCode;
    if (failure != null) {
      return TaskMutationFailed(failure);
    }
    return const TaskMutationSuccess();
  }
}
