import 'package:app_medicament/core/time/recipient_time.dart';
import 'package:app_medicament/core/widgets/app_status.dart';
import 'package:app_medicament/features/appointments/domain/entities/appointment.dart';
import 'package:material_ui/material_ui.dart';

/// Maps appointment wire statuses to the shared status chip values.
AppStatus appointmentAppStatus(AppointmentStatus status) {
  return switch (status) {
    AppointmentStatus.scheduled => AppStatus.scheduled,
    AppointmentStatus.completed => AppStatus.completed,
    AppointmentStatus.cancelled => AppStatus.cancelled,
  };
}

/// Appointment wall-clock time in the time zone stored with the appointment.
DateTime appointmentLocalTime(Appointment appointment) {
  return recipientLocalTime(appointment.startsAt, appointment.timeZone);
}

String formatAppointmentDate(
  MaterialLocalizations material,
  DateTime localTime,
) {
  return material.formatMediumDate(localTime);
}

String formatAppointmentTime(
  MaterialLocalizations material,
  DateTime localTime,
) {
  return material.formatTimeOfDay(
    TimeOfDay(hour: localTime.hour, minute: localTime.minute),
    alwaysUse24HourFormat: true,
  );
}
