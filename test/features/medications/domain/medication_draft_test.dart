import 'package:app_medicament/features/medications/domain/entities/medication.dart';
import 'package:app_medicament/features/medications/domain/value_objects/medication_draft.dart';
import 'package:flutter_test/flutter_test.dart';

MedicationSchedule _schedule({
  String id = 'sched-1',
  String localTime = '08:00',
  ScheduleRecurrence recurrenceType = ScheduleRecurrence.daily,
  List<int> weekdays = const [],
  bool active = true,
}) {
  return MedicationSchedule(
    id: id,
    localTime: localTime,
    recurrenceType: recurrenceType,
    weekdays: weekdays,
    startDate: DateTime.utc(2025, 1, 1),
    active: active,
  );
}

void main() {
  group('MedicationRules text validation', () {
    test('name and dosage require non-whitespace text up to 120 chars', () {
      expect(MedicationRules.validateName(null), MedicationTextError.required);
      expect(MedicationRules.validateName('   '), MedicationTextError.required);
      expect(MedicationRules.validateDosage(''), MedicationTextError.required);
      expect(
        MedicationRules.validateName('a' * 121),
        MedicationTextError.tooLong,
      );
      expect(
        MedicationRules.validateDosage('a' * 121),
        MedicationTextError.tooLong,
      );
      expect(MedicationRules.validateName('a' * 120), isNull);
      expect(MedicationRules.validateDosage('a' * 120), isNull);
    });

    test('instructions are optional and capped at 500 chars', () {
      expect(MedicationRules.validateInstructions(null), isNull);
      expect(MedicationRules.validateInstructions('  \n '), isNull);
      expect(MedicationRules.validateInstructions('1 tablet'), isNull);
      expect(
        MedicationRules.validateInstructions('a' * 501),
        MedicationTextError.tooLong,
      );
      expect(MedicationRules.validateInstructions('a' * 500), isNull);
    });

    test('instructions keep exact prescribed text and blank becomes null', () {
      expect(MedicationRules.normalizedOptionalInstructions('  '), isNull);
      expect(
        MedicationRules.normalizedOptionalInstructions('  1 tablet  '),
        '  1 tablet  ',
      );
      expect(
        MedicationRules.normalizedOptionalInstructions('with food'),
        'with food',
      );
    });

    test('caregivers require 1 to 5 selections', () {
      expect(
        MedicationRules.validateCaregivers(const []),
        MedicationCaregiverError.required,
      );
      expect(
        MedicationRules.validateCaregivers(const ['a', 'b', 'c', 'd', 'e']),
        isNull,
      );
      expect(
        MedicationRules.validateCaregivers(const [
          'a',
          'b',
          'c',
          'd',
          'e',
          'f',
        ]),
        MedicationCaregiverError.limit,
      );
    });
  });

  group('MedicationRules schedule validation', () {
    test('time and weekdays are validated', () {
      expect(
        MedicationRules.validateTimeInput(
          const MedicationTimeInput(
            localTime: '',
            recurrenceType: ScheduleRecurrence.daily,
          ),
        ),
        MedicationTimeError.required,
      );
      for (final invalid in ['8:00', '24:00', '08:60', '0800']) {
        expect(
          MedicationRules.validateTimeInput(
            MedicationTimeInput(
              localTime: invalid,
              recurrenceType: ScheduleRecurrence.daily,
            ),
          ),
          MedicationTimeError.required,
          reason: invalid,
        );
      }
      expect(
        MedicationRules.validateTimeInput(
          const MedicationTimeInput(
            localTime: '08:00',
            recurrenceType: ScheduleRecurrence.weekdays,
          ),
        ),
        MedicationTimeError.weekdaysRequired,
      );
      expect(
        MedicationRules.validateTimeInput(
          const MedicationTimeInput(
            localTime: '08:00',
            recurrenceType: ScheduleRecurrence.weekdays,
            weekdays: [1, 8],
          ),
        ),
        MedicationTimeError.weekdaysRequired,
      );
      expect(
        MedicationRules.validateTimeInput(
          const MedicationTimeInput(
            localTime: '08:00',
            recurrenceType: ScheduleRecurrence.daily,
            weekdays: [1],
          ),
        ),
        isNull,
      );
      expect(
        MedicationRules.validateTimeInput(
          const MedicationTimeInput(
            localTime: '23:59',
            recurrenceType: ScheduleRecurrence.weekdays,
            weekdays: [1, 3, 5],
          ),
        ),
        isNull,
      );
    });

    test('plan validation catches empty, invalid, duplicate, and limits', () {
      expect(
        MedicationRules.validateScheduleInputs(
          existingSchedules: const [],
          inputs: const [],
        ),
        MedicationSchedulePlanError.required,
      );
      expect(
        MedicationRules.validateScheduleInputs(
          existingSchedules: const [],
          inputs: const [
            MedicationTimeInput(
              localTime: '',
              recurrenceType: ScheduleRecurrence.daily,
            ),
          ],
        ),
        MedicationSchedulePlanError.timeInvalid,
      );
      expect(
        MedicationRules.validateScheduleInputs(
          existingSchedules: const [],
          inputs: const [
            MedicationTimeInput(
              localTime: '08:00',
              recurrenceType: ScheduleRecurrence.weekdays,
            ),
          ],
        ),
        MedicationSchedulePlanError.weekdaysRequired,
      );
      expect(
        MedicationRules.validateScheduleInputs(
          existingSchedules: const [],
          inputs: const [
            MedicationTimeInput(
              localTime: '08:00',
              recurrenceType: ScheduleRecurrence.daily,
            ),
            MedicationTimeInput(
              localTime: '08:00',
              recurrenceType: ScheduleRecurrence.daily,
            ),
          ],
        ),
        MedicationSchedulePlanError.duplicate,
      );
      expect(
        MedicationRules.validateScheduleInputs(
          existingSchedules: const [],
          inputs: const [
            MedicationTimeInput(
              localTime: '08:00',
              recurrenceType: ScheduleRecurrence.weekdays,
              weekdays: [1, 3],
            ),
            MedicationTimeInput(
              localTime: '08:00',
              recurrenceType: ScheduleRecurrence.weekdays,
              weekdays: [3, 1],
            ),
          ],
        ),
        MedicationSchedulePlanError.duplicate,
      );
      expect(
        MedicationRules.validateScheduleInputs(
          existingSchedules: [_schedule(id: 'old', active: false)],
          inputs: const [
            MedicationTimeInput(
              localTime: '08:00',
              recurrenceType: ScheduleRecurrence.daily,
            ),
            MedicationTimeInput(
              localTime: '12:00',
              recurrenceType: ScheduleRecurrence.daily,
            ),
            MedicationTimeInput(
              localTime: '18:00',
              recurrenceType: ScheduleRecurrence.daily,
            ),
            MedicationTimeInput(
              localTime: '21:00',
              recurrenceType: ScheduleRecurrence.daily,
            ),
          ],
        ),
        MedicationSchedulePlanError.limit,
      );
    });

    test('unchanged active schedules are reused, not counted as new', () {
      final existing = [
        _schedule(id: 'sched-1', localTime: '08:00'),
        _schedule(
          id: 'sched-2',
          localTime: '20:00',
          recurrenceType: ScheduleRecurrence.weekdays,
          weekdays: [1, 3, 5],
        ),
        _schedule(id: 'sched-old', active: false),
      ];
      final result = MedicationRules.validateScheduleInputs(
        existingSchedules: existing,
        inputs: const [
          MedicationTimeInput(
            existingScheduleId: 'sched-1',
            localTime: '08:00',
            recurrenceType: ScheduleRecurrence.daily,
          ),
          MedicationTimeInput(
            existingScheduleId: 'sched-2',
            localTime: '20:00',
            recurrenceType: ScheduleRecurrence.weekdays,
            weekdays: [5, 1, 3],
          ),
        ],
      );
      expect(result, isNull);
    });
  });

  group('MedicationRules.planSchedules', () {
    test(
      'keeps unchanged schedules and deactivates changed or removed ones',
      () {
        final existing = [
          _schedule(id: 'keep', localTime: '08:00'),
          _schedule(id: 'change', localTime: '12:00'),
          _schedule(id: 'remove', localTime: '18:00'),
          _schedule(id: 'old', localTime: '09:00', active: false),
        ];
        final now = DateTime.utc(2026, 1, 2, 10);
        final plan = MedicationRules.planSchedules(
          existingSchedules: existing,
          inputs: const [
            MedicationTimeInput(
              existingScheduleId: 'keep',
              localTime: '08:00',
              recurrenceType: ScheduleRecurrence.daily,
            ),
            MedicationTimeInput(
              existingScheduleId: 'change',
              localTime: '13:00',
              recurrenceType: ScheduleRecurrence.weekdays,
              weekdays: [5, 1, 1],
            ),
          ],
          now: now,
          newId: (index) => 'new-$index',
        );

        expect(plan.newScheduleCount, 1);
        expect(plan.schedules.map((s) => s.id), [
          'keep',
          'change',
          'remove',
          'old',
          'new-1',
        ]);
        final byId = {for (final s in plan.schedules) s.id: s};
        expect(byId['keep']!.active, isTrue);
        expect(byId['keep']!.localTime, '08:00');
        expect(byId['change']!.active, isFalse);
        expect(byId['remove']!.active, isFalse);
        expect(byId['old']!.active, isFalse);
        final added = byId['new-1']!;
        expect(added.active, isTrue);
        expect(added.localTime, '13:00');
        expect(added.recurrenceType, ScheduleRecurrence.weekdays);
        expect(added.weekdays, [1, 5]);
        expect(added.startDate, now);
      },
    );

    test('creates a new active schedule when an inactive id is reused', () {
      final existing = [
        _schedule(id: 'old', localTime: '08:00', active: false),
      ];
      final plan = MedicationRules.planSchedules(
        existingSchedules: existing,
        inputs: const [
          MedicationTimeInput(
            existingScheduleId: 'old',
            localTime: '08:00',
            recurrenceType: ScheduleRecurrence.daily,
          ),
        ],
        now: DateTime.utc(2026, 1, 2),
        newId: (index) => 'fresh-$index',
      );
      expect(plan.newScheduleCount, 1);
      expect(plan.schedules.map((s) => s.id), ['old', 'fresh-0']);
      expect(plan.schedules.first.active, isFalse);
      expect(plan.schedules.last.active, isTrue);
    });

    test('adds brand new schedules with the provided ids', () {
      final plan = MedicationRules.planSchedules(
        existingSchedules: const [],
        inputs: const [
          MedicationTimeInput(
            localTime: '07:30',
            recurrenceType: ScheduleRecurrence.daily,
          ),
          MedicationTimeInput(
            localTime: '19:00',
            recurrenceType: ScheduleRecurrence.weekdays,
            weekdays: [6, 2],
          ),
        ],
        now: DateTime.utc(2026, 1, 2),
        newId: (index) => 'id-$index',
      );
      expect(plan.newScheduleCount, 2);
      expect(plan.schedules.map((s) => s.id), ['id-0', 'id-1']);
      expect(plan.schedules.last.weekdays, [2, 6]);
    });
  });
}
