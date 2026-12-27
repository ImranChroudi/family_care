/// Field-level validation errors for the task title.
enum TaskTitleError { required, tooLong }

/// Due choices offered by the Add task sheet.
enum TaskDueOption { none, today, tomorrow, thisWeek, pickDate }

/// Values saved when a task is created.
class FamilyTaskDraft {
  const FamilyTaskDraft({
    required this.title,
    required this.assignedToUid,
    this.dueAt,
  });

  final String title;
  final String assignedToUid;
  final DateTime? dueAt;
}

/// Pure validation rules shared by the Add task form and its tests.
abstract final class FamilyTaskRules {
  static const int maxTitleLength = 120;

  static TaskTitleError? validateTitle(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) {
      return TaskTitleError.required;
    }
    if (value.length > maxTitleLength) {
      return TaskTitleError.tooLong;
    }
    return null;
  }
}
