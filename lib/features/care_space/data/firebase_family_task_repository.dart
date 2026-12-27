import 'package:app_medicament/features/care_space/domain/entities/family_task.dart';
import 'package:app_medicament/features/care_space/domain/repositories/family_task_repository.dart';
import 'package:app_medicament/features/care_space/domain/value_objects/family_task_draft.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

typedef TaskDocument = ({String id, Map<String, Object?> data});

typedef WatchTasksHandler = Stream<List<TaskDocument>> Function(String spaceId);
typedef CreateTaskHandler = Future<String> Function(
  String spaceId,
  Map<String, Object?> payload,
);
typedef UpdateTaskHandler = Future<void> Function(
  String spaceId,
  String taskId,
  Map<String, Object?> payload,
);

/// Reads tasks through a realtime Firestore snapshot and writes task changes
/// through rules-protected Firestore updates. Screens only see typed results.
class FirebaseFamilyTaskRepository implements FamilyTaskRepository {
  FirebaseFamilyTaskRepository(FirebaseFirestore firestore)
    : _watchTasks = ((spaceId) {
        return firestore
            .collection('spaces')
            .doc(spaceId)
            .collection('tasks')
            .orderBy('createdAt', descending: true)
            .limit(100)
            .snapshots()
            .map(
              (snapshot) => [
                for (final document in snapshot.docs)
                  (id: document.id, data: document.data()),
              ],
            );
      }),
      _createTask = ((spaceId, payload) async {
        final reference = firestore
            .collection('spaces')
            .doc(spaceId)
            .collection('tasks')
            .doc();
        await reference.set(payload);
        return reference.id;
      }),
      _updateTask = ((spaceId, taskId, payload) async {
        await firestore
            .collection('spaces')
            .doc(spaceId)
            .collection('tasks')
            .doc(taskId)
            .update(payload);
      });

  FirebaseFamilyTaskRepository.withHandlers(
    this._watchTasks,
    this._createTask,
    this._updateTask,
  );

  final WatchTasksHandler _watchTasks;
  final CreateTaskHandler _createTask;
  final UpdateTaskHandler _updateTask;

  @override
  Stream<TasksResult> watchTasks({required String spaceId}) async* {
    try {
      await for (final documents in _watchTasks(spaceId)) {
        final tasks = <FamilyTask>[];
        var valid = true;
        for (final document in documents) {
          final task = _taskFrom(document);
          if (task == null) {
            valid = false;
            break;
          }
          tasks.add(task);
        }
        if (!valid) {
          yield const TasksFailed(FamilyTaskFailureCode.invalidData);
          continue;
        }
        tasks.sort(_compareTasks);
        yield TasksLoaded(List<FamilyTask>.unmodifiable(tasks));
      }
    } on FirebaseException catch (error) {
      yield TasksFailed(_firestoreFailureCode(error.code));
    } on Object {
      yield const TasksFailed(FamilyTaskFailureCode.unknown);
    }
  }

  @override
  Future<TaskMutationResult> createTask({
    required String spaceId,
    required String createdByUid,
    required FamilyTaskDraft draft,
  }) async {
    final dueAt = draft.dueAt;
    final payload = <String, Object?>{
      'title': draft.title,
      'assignedToUid': draft.assignedToUid,
      if (dueAt != null) 'dueAt': Timestamp.fromDate(dueAt.toUtc()),
      'status': FamilyTaskStatus.open.toWireValue(),
      'createdByUid': createdByUid,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    try {
      final taskId = await _createTask(spaceId, payload);
      if (taskId.isEmpty) {
        return const TaskMutationFailed(FamilyTaskFailureCode.invalidData);
      }
      return const TaskMutationSuccess();
    } on FirebaseException catch (error) {
      return TaskMutationFailed(_firestoreFailureCode(error.code));
    } on Object {
      return const TaskMutationFailed(FamilyTaskFailureCode.unknown);
    }
  }

  @override
  Future<TaskMutationResult> setTaskDone({
    required String spaceId,
    required String taskId,
    required bool done,
    required String actorUid,
  }) async {
    final payload = done
        ? <String, Object?>{
            'status': FamilyTaskStatus.done.toWireValue(),
            'completedByUid': actorUid,
            'completedAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          }
        : <String, Object?>{
            'status': FamilyTaskStatus.open.toWireValue(),
            'completedByUid': FieldValue.delete(),
            'completedAt': FieldValue.delete(),
            'updatedAt': FieldValue.serverTimestamp(),
          };
    try {
      await _updateTask(spaceId, taskId, payload);
      return const TaskMutationSuccess();
    } on FirebaseException catch (error) {
      return TaskMutationFailed(_firestoreFailureCode(error.code));
    } on Object {
      return const TaskMutationFailed(FamilyTaskFailureCode.unknown);
    }
  }

  int _compareTasks(FamilyTask a, FamilyTask b) {
    final rankA = _statusRank(a.status);
    final rankB = _statusRank(b.status);
    if (rankA != rankB) {
      return rankA.compareTo(rankB);
    }
    final dueA = a.dueAt;
    final dueB = b.dueAt;
    if (a.status == FamilyTaskStatus.open && dueA != dueB) {
      if (dueA == null) {
        return 1;
      }
      if (dueB == null) {
        return -1;
      }
      final dueOrder = dueA.compareTo(dueB);
      if (dueOrder != 0) {
        return dueOrder;
      }
    }
    final createdA = a.createdAt;
    final createdB = b.createdAt;
    if (createdA == null && createdB == null) {
      return 0;
    }
    if (createdA == null) {
      return 1;
    }
    if (createdB == null) {
      return -1;
    }
    return createdB.compareTo(createdA);
  }

  int _statusRank(FamilyTaskStatus status) => switch (status) {
    FamilyTaskStatus.open => 0,
    FamilyTaskStatus.done => 1,
    FamilyTaskStatus.cancelled => 2,
  };

  FamilyTask? _taskFrom(TaskDocument document) {
    final data = document.data;
    final title = data['title'];
    final status = FamilyTaskStatus.fromWireValue(data['status']);
    final createdByUid = data['createdByUid'];
    if (title is! String ||
        title.trim().isEmpty ||
        title.length > FamilyTaskRules.maxTitleLength ||
        status == null ||
        createdByUid is! String ||
        createdByUid.isEmpty) {
      return null;
    }

    final description = data['description'];
    if (description != null && description is! String) {
      return null;
    }
    final assignedToUid = data['assignedToUid'];
    if (assignedToUid != null &&
        (assignedToUid is! String || assignedToUid.isEmpty)) {
      return null;
    }
    final completedByUid = data['completedByUid'];
    if (completedByUid != null &&
        (completedByUid is! String || completedByUid.isEmpty)) {
      return null;
    }

    final dueAt = _optionalDate(data, 'dueAt');
    final completedAt = _optionalDate(data, 'completedAt');
    final createdAt = _optionalDate(data, 'createdAt');
    final updatedAt = _optionalDate(data, 'updatedAt');
    if (dueAt.invalid ||
        completedAt.invalid ||
        createdAt.invalid ||
        updatedAt.invalid) {
      return null;
    }

    return FamilyTask(
      id: document.id,
      title: title.trim(),
      status: status,
      createdByUid: createdByUid,
      description: description as String?,
      assignedToUid: assignedToUid as String?,
      dueAt: dueAt.value,
      completedByUid: completedByUid as String?,
      completedAt: completedAt.value,
      createdAt: createdAt.value,
      updatedAt: updatedAt.value,
    );
  }

  ({DateTime? value, bool invalid}) _optionalDate(
    Map<String, Object?> data,
    String key,
  ) {
    if (!data.containsKey(key) || data[key] == null) {
      return (value: null, invalid: false);
    }
    final raw = data[key];
    if (raw is Timestamp) {
      return (value: raw.toDate().toUtc(), invalid: false);
    }
    if (raw is DateTime) {
      return (value: raw.toUtc(), invalid: false);
    }
    return (value: null, invalid: true);
  }

  FamilyTaskFailureCode _firestoreFailureCode(String code) {
    return switch (code) {
      'permission-denied' => FamilyTaskFailureCode.permissionDenied,
      'unauthenticated' => FamilyTaskFailureCode.unauthenticated,
      'invalid-argument' => FamilyTaskFailureCode.invalidInput,
      'unavailable' || 'deadline-exceeded' => FamilyTaskFailureCode.unavailable,
      _ => FamilyTaskFailureCode.unknown,
    };
  }
}
