import 'package:app_medicament/features/care_space/data/firebase_family_task_repository.dart';
import 'package:app_medicament/features/care_space/domain/entities/family_task.dart';
import 'package:app_medicament/features/care_space/domain/repositories/family_task_repository.dart';
import 'package:app_medicament/features/care_space/domain/value_objects/family_task_draft.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

Stream<List<TaskDocument>> _emptyWatch(String spaceId) =>
    Stream.value(const <TaskDocument>[]);
Future<String> _unusedCreate(
  String spaceId,
  Map<String, Object?> payload,
) async => 'task-1';
Future<void> _unusedUpdate(
  String spaceId,
  String taskId,
  Map<String, Object?> payload,
) async {}

FirebaseFamilyTaskRepository _repository({
  WatchTasksHandler? watch,
  CreateTaskHandler? create,
  UpdateTaskHandler? update,
}) {
  return FirebaseFamilyTaskRepository.withHandlers(
    watch ?? _emptyWatch,
    create ?? _unusedCreate,
    update ?? _unusedUpdate,
  );
}

TaskDocument _taskDocument({
  String id = 'task-1',
  Map<String, Object?> overrides = const {},
}) {
  return (
    id: id,
    data: {
      'title': 'Fictional task',
      'status': 'open',
      'assignedToUid': 'u-caregiver',
      'createdByUid': 'u-admin',
      'createdAt': Timestamp.fromDate(DateTime.utc(2026, 1, 1, 10)),
      'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 1, 1, 10)),
      ...overrides,
    },
  );
}

void main() {
  group('watchTasks', () {
    test(
      'parses documents, trims title, and sorts open then completed',
      () async {
        final repository = _repository(
          watch: (spaceId) => Stream.value([
            _taskDocument(
              id: 'done-new',
              overrides: {
                'title': '  Done newest  ',
                'status': 'done',
                'completedByUid': 'u-caregiver',
                'completedAt': Timestamp.fromDate(DateTime.utc(2026, 1, 3)),
                'createdAt': Timestamp.fromDate(DateTime.utc(2026, 1, 3)),
              },
            ),
            _taskDocument(
              id: 'open-no-due',
              overrides: {
                'assignedToUid': null,
                'createdAt': Timestamp.fromDate(DateTime.utc(2026, 1, 4)),
              },
            ),
            _taskDocument(
              id: 'open-late',
              overrides: {
                'dueAt': Timestamp.fromDate(DateTime.utc(2026, 1, 5, 23)),
              },
            ),
            _taskDocument(
              id: 'open-early',
              overrides: {
                'title': '  Early  ',
                'description': 'Fictional note',
                'dueAt': Timestamp.fromDate(DateTime.utc(2026, 1, 2, 23)),
              },
            ),
            _taskDocument(
              id: 'cancelled',
              overrides: {
                'status': 'cancelled',
                'createdAt': Timestamp.fromDate(DateTime.utc(2026, 1, 6)),
              },
            ),
          ]),
        );

        final result = await repository.watchTasks(spaceId: 'space-1').first;

        expect(result, isA<TasksLoaded>());
        final tasks = (result as TasksLoaded).tasks;
        expect(tasks.map((task) => task.id), [
          'open-early',
          'open-late',
          'open-no-due',
          'done-new',
          'cancelled',
        ]);
        expect(tasks.first.title, 'Early');
        expect(tasks.first.description, 'Fictional note');
        expect(tasks.first.dueAt, DateTime.utc(2026, 1, 2, 23));
        expect(tasks[2].assignedToUid, isNull);
        expect(tasks[3].title, 'Done newest');
        expect(tasks[3].completedByUid, 'u-caregiver');
        expect(tasks[3].completedAt, DateTime.utc(2026, 1, 3));
        expect(tasks[3].isDone, isTrue);
        expect(tasks[4].status, FamilyTaskStatus.cancelled);
      },
    );

    test('rejects malformed task documents as invalid data', () async {
      final invalidOverrides = <Map<String, Object?>>[
        {'title': ''},
        {'title': '   '},
        {'title': 'a' * 121},
        {'title': 42},
        {'status': 'unknown'},
        {'createdByUid': ''},
        {'assignedToUid': 5},
        {'assignedToUid': ''},
        {'completedByUid': 7},
        {'description': 12},
        {'dueAt': '2026-01-02'},
        {'createdAt': 'yesterday'},
      ];
      for (final overrides in invalidOverrides) {
        final repository = _repository(
          watch: (spaceId) =>
              Stream.value([_taskDocument(overrides: overrides)]),
        );
        final result = await repository.watchTasks(spaceId: 's').first;
        expect(
          result,
          isA<TasksFailed>().having(
            (failed) => failed.code,
            'code',
            FamilyTaskFailureCode.invalidData,
          ),
          reason: overrides.toString(),
        );
      }
    });

    test('maps stream Firestore errors to friendly codes', () async {
      final cases = {
        'permission-denied': FamilyTaskFailureCode.permissionDenied,
        'unauthenticated': FamilyTaskFailureCode.unauthenticated,
        'unavailable': FamilyTaskFailureCode.unavailable,
        'deadline-exceeded': FamilyTaskFailureCode.unavailable,
        'internal': FamilyTaskFailureCode.unknown,
      };
      for (final entry in cases.entries) {
        final repository = _repository(
          watch: (spaceId) => Stream.error(
            FirebaseException(plugin: 'cloud_firestore', code: entry.key),
          ),
        );
        final result = await repository.watchTasks(spaceId: 's').first;
        expect(
          result,
          isA<TasksFailed>().having(
            (failed) => failed.code,
            'code',
            entry.value,
          ),
          reason: entry.key,
        );
      }
    });
  });

  group('createTask', () {
    test('writes strict payload with server timestamps and dueAt', () async {
      String? requestedSpace;
      Map<String, Object?>? payload;
      final repository = _repository(
        create: (spaceId, data) async {
          requestedSpace = spaceId;
          payload = data;
          return 'new-task';
        },
      );
      final dueAt = DateTime.utc(2026, 1, 2, 22, 59, 59);

      final result = await repository.createTask(
        spaceId: 'space-1',
        createdByUid: 'u-admin',
        draft: FamilyTaskDraft(
          title: 'Pick up fictional prescription',
          assignedToUid: 'u-caregiver',
          dueAt: dueAt,
        ),
      );

      expect(requestedSpace, 'space-1');
      expect(result, isA<TaskMutationSuccess>());
      expect(payload!.keys.toSet(), {
        'title',
        'assignedToUid',
        'dueAt',
        'status',
        'createdByUid',
        'createdAt',
        'updatedAt',
      });
      expect(payload!['title'], 'Pick up fictional prescription');
      expect(payload!['assignedToUid'], 'u-caregiver');
      expect(payload!['dueAt'], Timestamp.fromDate(dueAt));
      expect(payload!['status'], 'open');
      expect(payload!['createdByUid'], 'u-admin');
      expect(payload!['createdAt'], isA<FieldValue>());
      expect(payload!['updatedAt'], isA<FieldValue>());
    });

    test('omits dueAt when absent and maps failures', () async {
      Map<String, Object?>? payload;
      final repository = _repository(
        create: (spaceId, data) async {
          payload = data;
          return 'new-task';
        },
      );
      await repository.createTask(
        spaceId: 's',
        createdByUid: 'u-admin',
        draft: const FamilyTaskDraft(
          title: 'Call the fictional clinic',
          assignedToUid: 'u-admin',
        ),
      );
      expect(payload!.containsKey('dueAt'), isFalse);

      final emptyId = _repository(create: (spaceId, data) async => '');
      expect(
        await emptyId.createTask(
          spaceId: 's',
          createdByUid: 'u-admin',
          draft: const FamilyTaskDraft(title: 'Task', assignedToUid: 'u-admin'),
        ),
        isA<TaskMutationFailed>().having(
          (failed) => failed.code,
          'code',
          FamilyTaskFailureCode.invalidData,
        ),
      );

      final denied = _repository(
        create: (spaceId, data) async => throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
        ),
      );
      expect(
        await denied.createTask(
          spaceId: 's',
          createdByUid: 'u-admin',
          draft: const FamilyTaskDraft(title: 'Task', assignedToUid: 'u-admin'),
        ),
        isA<TaskMutationFailed>().having(
          (failed) => failed.code,
          'code',
          FamilyTaskFailureCode.permissionDenied,
        ),
      );
    });
  });

  group('setTaskDone', () {
    test('marking done sets caller, server time, and status', () async {
      String? requestedSpace;
      String? requestedTask;
      Map<String, Object?>? payload;
      final repository = _repository(
        update: (spaceId, taskId, data) async {
          requestedSpace = spaceId;
          requestedTask = taskId;
          payload = data;
        },
      );

      final result = await repository.setTaskDone(
        spaceId: 'space-1',
        taskId: 'task-1',
        done: true,
        actorUid: 'u-caregiver',
      );

      expect(requestedSpace, 'space-1');
      expect(requestedTask, 'task-1');
      expect(result, isA<TaskMutationSuccess>());
      expect(payload!.keys.toSet(), {
        'status',
        'completedByUid',
        'completedAt',
        'updatedAt',
      });
      expect(payload!['status'], 'done');
      expect(payload!['completedByUid'], 'u-caregiver');
      expect(payload!['completedAt'], isA<FieldValue>());
      expect(payload!['updatedAt'], isA<FieldValue>());
    });

    test('reopening clears completion fields and maps failures', () async {
      Map<String, Object?>? payload;
      final repository = _repository(
        update: (spaceId, taskId, data) async {
          payload = data;
        },
      );
      await repository.setTaskDone(
        spaceId: 's',
        taskId: 'task-1',
        done: false,
        actorUid: 'u-admin',
      );
      expect(payload!.keys.toSet(), {
        'status',
        'completedByUid',
        'completedAt',
        'updatedAt',
      });
      expect(payload!['status'], 'open');
      expect(payload!['completedByUid'], isA<FieldValue>());
      expect(payload!['completedAt'], isA<FieldValue>());
      expect(payload!['updatedAt'], isA<FieldValue>());

      final unavailable = _repository(
        update: (spaceId, taskId, data) async => throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'unavailable',
        ),
      );
      expect(
        await unavailable.setTaskDone(
          spaceId: 's',
          taskId: 'task-1',
          done: true,
          actorUid: 'u-admin',
        ),
        isA<TaskMutationFailed>().having(
          (failed) => failed.code,
          'code',
          FamilyTaskFailureCode.unavailable,
        ),
      );
    });
  });
}
