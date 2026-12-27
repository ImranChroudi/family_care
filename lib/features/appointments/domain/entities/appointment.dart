import 'package:freezed_annotation/freezed_annotation.dart';

part 'appointment.freezed.dart';

/// Wire status of an appointment document from docs/DATABASE.md.
enum AppointmentStatus {
  scheduled,
  completed,
  cancelled;

  static AppointmentStatus? fromWireValue(Object? value) => switch (value) {
    'scheduled' => AppointmentStatus.scheduled,
    'completed' => AppointmentStatus.completed,
    'cancelled' => AppointmentStatus.cancelled,
    _ => null,
  };

  String toWireValue() => switch (this) {
    AppointmentStatus.scheduled => 'scheduled',
    AppointmentStatus.completed => 'completed',
    AppointmentStatus.cancelled => 'cancelled',
  };
}

/// A medical appointment stored under `spaces/{spaceId}/appointments`.
@freezed
abstract class Appointment with _$Appointment {
  const factory Appointment({
    required String id,
    required String recipientId,
    required String title,
    required DateTime startsAt,
    required String timeZone,
    required List<String> caregiverUids,
    required AppointmentStatus status,
    required String createdByUid,
    String? clinicianName,
    String? location,
    String? notes,
    String? completedByUid,
    DateTime? completedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Appointment;

  const Appointment._();

  bool get isCompleted => status == AppointmentStatus.completed;

  /// Upcoming means explicitly scheduled and not yet past. A past date alone
  /// never turns an appointment into a completed visit.
  bool isUpcomingAt(DateTime now) =>
      status == AppointmentStatus.scheduled && !startsAt.isBefore(now);
}
