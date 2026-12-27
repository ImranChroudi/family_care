import 'package:app_medicament/core/time/recipient_time.dart';
import 'package:app_medicament/features/medications/domain/entities/dose.dart';

/// Time-of-day buckets used to group today's doses.
enum DoseTimeGroup { morning, afternoon, evening, night }

class DoseGroup {
  const DoseGroup({required this.timeGroup, required this.doses});

  final DoseTimeGroup timeGroup;
  final List<Dose> doses;
}

class DoseDateGroup {
  const DoseDateGroup({required this.localDate, required this.doses});

  final String localDate;
  final List<Dose> doses;
}

DoseTimeGroup doseTimeGroupForInstant(DateTime scheduledAt, String? timeZone) {
  final hour = recipientLocalTime(scheduledAt, timeZone).hour;
  if (hour >= 5 && hour < 12) {
    return DoseTimeGroup.morning;
  }
  if (hour >= 12 && hour < 17) {
    return DoseTimeGroup.afternoon;
  }
  if (hour >= 17 && hour < 21) {
    return DoseTimeGroup.evening;
  }
  return DoseTimeGroup.night;
}

/// Groups doses by time of day in the recipient's zone. Groups with no doses
/// are omitted; inside each group pending doses come first, then by time.
List<DoseGroup> groupTodayDoses(List<Dose> doses, {required String? timeZone}) {
  final morning = <Dose>[];
  final afternoon = <Dose>[];
  final evening = <Dose>[];
  final night = <Dose>[];

  for (final dose in doses) {
    switch (doseTimeGroupForInstant(dose.scheduledAt, timeZone)) {
      case DoseTimeGroup.morning:
        morning.add(dose);
      case DoseTimeGroup.afternoon:
        afternoon.add(dose);
      case DoseTimeGroup.evening:
        evening.add(dose);
      case DoseTimeGroup.night:
        night.add(dose);
    }
  }

  int compare(Dose a, Dose b) {
    final pendingA = a.status == DoseStatus.pending ? 0 : 1;
    final pendingB = b.status == DoseStatus.pending ? 0 : 1;
    if (pendingA != pendingB) {
      return pendingA.compareTo(pendingB);
    }
    return a.scheduledAt.compareTo(b.scheduledAt);
  }

  final result = <DoseGroup>[];
  void addGroup(DoseTimeGroup group, List<Dose> list) {
    if (list.isEmpty) {
      return;
    }
    list.sort(compare);
    result.add(
      DoseGroup(timeGroup: group, doses: List<Dose>.unmodifiable(list)),
    );
  }

  addGroup(DoseTimeGroup.morning, morning);
  addGroup(DoseTimeGroup.afternoon, afternoon);
  addGroup(DoseTimeGroup.evening, evening);
  addGroup(DoseTimeGroup.night, night);
  return result;
}

/// Groups History doses by recipient local date, newest date first and newest
/// scheduled time first inside each date.
List<DoseDateGroup> groupHistoryDoses(List<Dose> doses) {
  final byDate = <String, List<Dose>>{};
  for (final dose in doses) {
    byDate.putIfAbsent(dose.localDate, () => <Dose>[]).add(dose);
  }
  final dates = byDate.keys.toList()..sort((a, b) => b.compareTo(a));
  final groups = <DoseDateGroup>[];
  for (final date in dates) {
    final list = byDate[date];
    if (list == null) {
      continue;
    }
    list.sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));
    groups.add(
      DoseDateGroup(localDate: date, doses: List<Dose>.unmodifiable(list)),
    );
  }
  return groups;
}
