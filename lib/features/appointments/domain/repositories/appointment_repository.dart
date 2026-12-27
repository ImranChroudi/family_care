import 'package:app_medicament/features/appointments/domain/entities/appointment.dart';
import 'package:app_medicament/features/appointments/domain/value_objects/appointment_draft.dart';

/// Friendly failure categories mapped from Firestore errors.
enum AppointmentFailureCode {
  invalidInput,
  invalidData,
  permissionDenied,
  unauthenticated,
  notFound,
  unavailable,
  unknown,
}

sealed class AppointmentsResult {
  const AppointmentsResult();
}

final class AppointmentsLoaded extends AppointmentsResult {
  const AppointmentsLoaded(this.appointments);

  final List<Appointment> appointments;
}

final class AppointmentsFailed extends AppointmentsResult {
  const AppointmentsFailed(this.code);

  final AppointmentFailureCode code;
}

sealed class AppointmentResult {
  const AppointmentResult();
}

final class AppointmentLoaded extends AppointmentResult {
  const AppointmentLoaded(this.appointment);

  final Appointment? appointment;
}

final class AppointmentFailed extends AppointmentResult {
  const AppointmentFailed(this.code);

  final AppointmentFailureCode code;
}

sealed class AppointmentMutationResult {
  const AppointmentMutationResult();
}

final class AppointmentMutationSuccess extends AppointmentMutationResult {
  const AppointmentMutationSuccess();
}

final class AppointmentMutationFailed extends AppointmentMutationResult {
  const AppointmentMutationFailed(this.code);

  final AppointmentFailureCode code;
}

/// Appointment operations exposed to the app. Screens never call Firebase.
abstract interface class AppointmentRepository {
  Stream<AppointmentsResult> watchAppointments({required String spaceId});

  Stream<AppointmentResult> watchAppointment({
    required String spaceId,
    required String appointmentId,
  });

  Future<AppointmentMutationResult> createAppointment({
    required String spaceId,
    required String createdByUid,
    required AppointmentDraft draft,
  });

  Future<AppointmentMutationResult> markCompleted({
    required String spaceId,
    required String appointmentId,
    required String actorUid,
  });
}
