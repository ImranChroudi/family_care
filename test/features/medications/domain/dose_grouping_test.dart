import 'package:app_medicament/features/medications/domain/entities/dose.dart';
import 'package:app_medicament/features/medications/domain/value_objects/dose_grouping.dart';
import 'package:flutter_test/flutter_test.dart';

Dose _dose({
  required String id,
  required DateTime scheduledAt,
  String localDate = '2026-01-01',
  DoseStatus status = DoseStatus.pending,
}) {
  return Dose(
    id: id,
    medicationId: 'med-1',
    scheduleId: 'sched-1',
    recipientId: 'recipient-1',
    medicationName: 'Paracetamol',
    prescribedDosage: '500 mg',
    caregiverUids: const ['caregiver-1'],
    scheduledAt: scheduledAt,
    localDate: localDate,
    status: status,
  );
}

void main() {
  test('maps local hours to time-of-day groups', () {
    DoseTimeGroup groupAt(int hour, [int minute = 0]) {
      return doseTimeGroupForInstant(
        DateTime.utc(2026, 1, 1, hour, minute),
        'UTC',
      );
    }

    expect(groupAt(4, 59), DoseTimeGroup.night);
    expect(groupAt(5), DoseTimeGroup.morning);
    expect(groupAt(11, 59), DoseTimeGroup.morning);
    expect(groupAt(12), DoseTimeGroup.afternoon);
    expect(groupAt(16, 59), DoseTimeGroup.afternoon);
    expect(groupAt(17), DoseTimeGroup.evening);
    expect(groupAt(20, 59), DoseTimeGroup.evening);
    expect(groupAt(21), DoseTimeGroup.night);
    expect(groupAt(23, 59), DoseTimeGroup.night);
  });

  test('uses the recipient time zone for group hours', () {
    final instant = DateTime.utc(2026, 1, 1, 11, 30);
    expect(doseTimeGroupForInstant(instant, 'UTC'), DoseTimeGroup.morning);
    expect(
      doseTimeGroupForInstant(instant, 'Africa/Casablanca'),
      DoseTimeGroup.afternoon,
    );
  });

  test('groups today doses by time of day with pending first', () {
    final doses = [
      _dose(
        id: 'evening-taken',
        scheduledAt: DateTime.utc(2026, 1, 1, 19),
        status: DoseStatus.taken,
      ),
      _dose(
        id: 'morning-taken',
        scheduledAt: DateTime.utc(2026, 1, 1, 7),
        status: DoseStatus.taken,
      ),
      _dose(id: 'night-pending', scheduledAt: DateTime.utc(2026, 1, 1, 22)),
      _dose(
        id: 'morning-pending-late',
        scheduledAt: DateTime.utc(2026, 1, 1, 9),
      ),
      _dose(
        id: 'morning-pending-early',
        scheduledAt: DateTime.utc(2026, 1, 1, 8),
      ),
      _dose(
        id: 'afternoon-unconfirmed',
        scheduledAt: DateTime.utc(2026, 1, 1, 13),
        status: DoseStatus.unconfirmed,
      ),
    ];

    final groups = groupTodayDoses(doses, timeZone: 'UTC');

    expect(groups.map((g) => g.timeGroup), [
      DoseTimeGroup.morning,
      DoseTimeGroup.afternoon,
      DoseTimeGroup.evening,
      DoseTimeGroup.night,
    ]);
    expect(groups[0].doses.map((d) => d.id), [
      'morning-pending-early',
      'morning-pending-late',
      'morning-taken',
    ]);
    expect(groups[1].doses.single.id, 'afternoon-unconfirmed');
    expect(groups[2].doses.single.id, 'evening-taken');
    expect(groups[3].doses.single.id, 'night-pending');
  });

  test('omits empty groups', () {
    final groups = groupTodayDoses([
      _dose(id: 'night', scheduledAt: DateTime.utc(2026, 1, 1, 23)),
    ], timeZone: 'UTC');
    expect(groups.map((g) => g.timeGroup), [DoseTimeGroup.night]);
  });

  test('groups history by local date newest first and time newest first', () {
    final groups = groupHistoryDoses([
      _dose(
        id: 'day1-early',
        scheduledAt: DateTime.utc(2026, 1, 1, 8),
        localDate: '2026-01-01',
      ),
      _dose(
        id: 'day2-late',
        scheduledAt: DateTime.utc(2026, 1, 2, 20),
        localDate: '2026-01-02',
      ),
      _dose(
        id: 'day1-late',
        scheduledAt: DateTime.utc(2026, 1, 1, 20),
        localDate: '2026-01-01',
      ),
      _dose(
        id: 'day2-early',
        scheduledAt: DateTime.utc(2026, 1, 2, 8),
        localDate: '2026-01-02',
      ),
    ]);

    expect(groups.map((g) => g.localDate), ['2026-01-02', '2026-01-01']);
    expect(groups[0].doses.map((d) => d.id), ['day2-late', 'day2-early']);
    expect(groups[1].doses.map((d) => d.id), ['day1-late', 'day1-early']);
  });
}
