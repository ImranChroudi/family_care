import 'package:app_medicament/features/care_space/domain/value_objects/family_task_draft.dart';
import 'package:app_medicament/features/care_space/presentation/providers/family_task_providers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FamilyTaskRules.validateTitle', () {
    test('requires non-whitespace title and enforces max length', () {
      expect(FamilyTaskRules.validateTitle(null), TaskTitleError.required);
      expect(FamilyTaskRules.validateTitle(''), TaskTitleError.required);
      expect(FamilyTaskRules.validateTitle('   '), TaskTitleError.required);
      expect(FamilyTaskRules.validateTitle('a' * 120), isNull);
      expect(FamilyTaskRules.validateTitle('a' * 121), TaskTitleError.tooLong);
      expect(FamilyTaskRules.validateTitle('  Valid title  '), isNull);
    });
  });

  group('resolveTaskDueAt', () {
    final now = DateTime.utc(2026, 1, 1, 10);

    test('returns null for no due date', () {
      expect(
        resolveTaskDueAt(option: TaskDueOption.none, now: now, timeZone: 'UTC'),
        isNull,
      );
    });

    test('resolves today, tomorrow, and end of week in the recipient zone', () {
      expect(
        resolveTaskDueAt(
          option: TaskDueOption.today,
          now: now,
          timeZone: 'UTC',
        ),
        DateTime.utc(2026, 1, 1, 23, 59, 59),
      );
      expect(
        resolveTaskDueAt(
          option: TaskDueOption.tomorrow,
          now: now,
          timeZone: 'UTC',
        ),
        DateTime.utc(2026, 1, 2, 23, 59, 59),
      );
      // 2026-01-01 is a Thursday; the week ends on Sunday 2026-01-04.
      expect(
        resolveTaskDueAt(
          option: TaskDueOption.thisWeek,
          now: now,
          timeZone: 'UTC',
        ),
        DateTime.utc(2026, 1, 4, 23, 59, 59),
      );
    });

    test('uses recipient local calendar day across midnight', () {
      // 23:30 UTC on Jan 1 is 00:30 on Jan 2 in Casablanca (UTC+1).
      final lateNow = DateTime.utc(2026, 1, 1, 23, 30);
      expect(
        resolveTaskDueAt(
          option: TaskDueOption.today,
          now: lateNow,
          timeZone: 'Africa/Casablanca',
        ),
        DateTime.utc(2026, 1, 2, 22, 59, 59),
      );
    });

    test('uses the picked calendar date and returns null without one', () {
      expect(
        resolveTaskDueAt(
          option: TaskDueOption.pickDate,
          now: now,
          timeZone: 'UTC',
        ),
        isNull,
      );
      expect(
        resolveTaskDueAt(
          option: TaskDueOption.pickDate,
          pickedDate: DateTime(2026, 2, 14, 15, 45),
          now: now,
          timeZone: 'UTC',
        ),
        DateTime.utc(2026, 2, 14, 23, 59, 59),
      );
    });
  });
}
