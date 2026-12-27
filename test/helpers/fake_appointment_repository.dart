import 'dart:async';

import 'package:app_medicament/features/appointments/domain/entities/appointment.dart';
import 'package:app_medicament/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:app_medicament/features/appointments/domain/value_objects/appointment_draft.dart';

class FakeAppointmentRepository implements AppointmentRepository {
  final StreamController<AppointmentsResult> _listController =
      StreamController<AppointmentsResult>.broadcast();
  final StreamController<AppointmentResult> _detailController =
      StreamController<AppointmentResult>.broadcast();

  AppointmentsResult appointmentsResult = const AppointmentsLoaded(
    <Appointment>[],
  );
  Completer<void>? appointmentsGate;
  int watchAppointmentsCalls = 0;
  String? lastWatchSpaceId;

  AppointmentResult appointmentResult = const AppointmentLoaded(null);
  Completer<void>? appointmentGate;
  int watchAppointmentCalls = 0;
  String? lastDetailSpaceId;
  String? lastDetailAppointmentId;

  int createCalls = 0;
  String? lastCreateSpaceId;
  String? lastCreateCreatedByUid;
  AppointmentDraft? lastCreateDraft;
  AppointmentFailureCode? createFailureCode;
  Completer<void>? createPending;

  int markCompletedCalls = 0;
  final List<({String spaceId, String appointmentId, String actorUid})>
  markCompletedRequests = [];
  AppointmentFailureCode? markCompletedFailureCode;
  Completer<void>? markCompletedPending;

  void emitAppointments(AppointmentsResult result) {
    appointmentsResult = result;
    _listController.add(result);
  }

  void emitAppointment(AppointmentResult result) {
    appointmentResult = result;
    _detailController.add(result);
  }

  Future<void> dispose() async {
    await _listController.close();
    await _detailController.close();
  }

  @override
  Stream<AppointmentsResult> watchAppointments({required String spaceId}) {
    watchAppointmentsCalls++;
    lastWatchSpaceId = spaceId;
    return _listStream();
  }

  Stream<AppointmentsResult> _listStream() async* {
    final gate = appointmentsGate;
    if (gate != null) {
      await gate.future;
    }
    yield appointmentsResult;
    yield* _listController.stream;
  }

  @override
  Stream<AppointmentResult> watchAppointment({
    required String spaceId,
    required String appointmentId,
  }) {
    watchAppointmentCalls++;
    lastDetailSpaceId = spaceId;
    lastDetailAppointmentId = appointmentId;
    return _detailStream();
  }

  Stream<AppointmentResult> _detailStream() async* {
    final gate = appointmentGate;
    if (gate != null) {
      await gate.future;
    }
    yield appointmentResult;
    yield* _detailController.stream;
  }

  @override
  Future<AppointmentMutationResult> createAppointment({
    required String spaceId,
    required String createdByUid,
    required AppointmentDraft draft,
  }) async {
    createCalls++;
    lastCreateSpaceId = spaceId;
    lastCreateCreatedByUid = createdByUid;
    lastCreateDraft = draft;
    final pending = createPending;
    if (pending != null) {
      await pending.future;
    }
    final failure = createFailureCode;
    if (failure != null) {
      return AppointmentMutationFailed(failure);
    }
    return const AppointmentMutationSuccess();
  }

  @override
  Future<AppointmentMutationResult> markCompleted({
    required String spaceId,
    required String appointmentId,
    required String actorUid,
  }) async {
    markCompletedCalls++;
    markCompletedRequests.add((
      spaceId: spaceId,
      appointmentId: appointmentId,
      actorUid: actorUid,
    ));
    final pending = markCompletedPending;
    if (pending != null) {
      await pending.future;
    }
    final failure = markCompletedFailureCode;
    if (failure != null) {
      return AppointmentMutationFailed(failure);
    }
    return const AppointmentMutationSuccess();
  }
}
