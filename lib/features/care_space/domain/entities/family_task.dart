import 'package:freezed_annotation/freezed_annotation.dart';

part 'family_task.freezed.dart';

/// Wire status of a task document from docs/DATABASE.md.
enum FamilyTaskStatus {
  open,
  done,
  cancelled;

  static FamilyTaskStatus? fromWireValue(Object? value) => switch (value) {
    'open' => FamilyTaskStatus.open,
    'done' => FamilyTaskStatus.done,
    'cancelled' => FamilyTaskStatus.cancelled,
    _ => null,
  };

  String toWireValue() => switch (this) {
    FamilyTaskStatus.open => 'open',
    FamilyTaskStatus.done => 'done',
    FamilyTaskStatus.cancelled => 'cancelled',
  };
}

/// A shared family task as shown on the Family page.
@freezed
abstract class FamilyTask with _$FamilyTask {
  const factory FamilyTask({
    required String id,
    required String title,
    required FamilyTaskStatus status,
    required String createdByUid,
    String? description,
    String? assignedToUid,
    DateTime? dueAt,
    String? completedByUid,
    DateTime? completedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _FamilyTask;

  const FamilyTask._();

  bool get isDone => status == FamilyTaskStatus.done;
}
