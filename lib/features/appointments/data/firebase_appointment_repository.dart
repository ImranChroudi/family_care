import 'package:app_medicament/features/appointments/domain/entities/appointment.dart';
import 'package:app_medicament/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:app_medicament/features/appointments/domain/value_objects/appointment_draft.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

typedef AppointmentDocument = ({String id, Map<String, Object?> data});

typedef WatchAppointmentsHandler = Stream<List<AppointmentDocument>> Function(
  String spaceId,
);
typedef WatchAppointmentHandler = Stream<AppointmentDocument?> Function(
  String spaceId,
  String appointmentId,
);
typedef CreateAppointmentHandler = Future<String> Function(
  String spaceId,
  Map<String, Object?> payload,
);
typedef UpdateAppointmentHandler = Future<void> Function(
  String spaceId,
  String appointmentId,
  Map<String, Object?> payload,
);

/// Reads appointments through realtime Firestore snapshots and writes changes
/// through rules-protected Firestore calls. Screens only see typed results.
class FirebaseAppointmentRepository implements AppointmentRepository {
  FirebaseAppointmentRepository(FirebaseFirestore firestore)
    : _watchAppointments = ((spaceId) {
        return firestore
            .collection('spaces')
            .doc(spaceId)
            .collection('appointments')
            .orderBy('startsAt')
            .limit(100)
            .snapshots()
            .map(
              (snapshot) => [
                for (final document in snapshot.docs)
                  (
                    id: document.id,
                    data: Map<String, Object?>.from(document.data()),
                  ),
              ],
            );
      }),
      _watchAppointment = ((spaceId, appointmentId) {
        return firestore
            .collection('spaces')
            .doc(spaceId)
            .collection('appointments')
            .doc(appointmentId)
            .snapshots()
            .map((snapshot) {
              if (!snapshot.exists) {
                return null;
              }
              return (
                id: snapshot.id,
                data: Map<String, Object?>.from(snapshot.data() ?? const {}),
              );
            });
      }),
      _createAppointment = ((spaceId, payload) async {
        final reference = firestore
            .collection('spaces')
            .doc(spaceId)
            .collection('appointments')
            .doc();
        await reference.set(payload);
        return reference.id;
      }),
      _updateAppointment = ((spaceId, appointmentId, payload) async {
        await firestore
            .collection('spaces')
            .doc(spaceId)
            .collection('appointments')
            .doc(appointmentId)
            .update(payload);
      });

  FirebaseAppointmentRepository.withHandlers(
    this._watchAppointments,
    this._watchAppointment,
    this._createAppointment,
    this._updateAppointment,
  );

  final WatchAppointmentsHandler _watchAppointments;
  final WatchAppointmentHandler _watchAppointment;
  final CreateAppointmentHandler _createAppointment;
  final UpdateAppointmentHandler _updateAppointment;

  @override
  Stream<AppointmentsResult> watchAppointments({
    required String spaceId,
  }) async* {
    try {
      await for (final documents in _watchAppointments(spaceId)) {
        final appointments = <Appointment>[];
        var valid = true;
        for (final document in documents) {
          final appointment = _appointmentFrom(document);
          if (appointment == null) {
            valid = false;
            break;
          }
          appointments.add(appointment);
        }
        if (!valid) {
          yield const AppointmentsFailed(AppointmentFailureCode.invalidData);
          continue;
        }
        appointments.sort(_compareAppointments);
        yield AppointmentsLoaded(List<Appointment>.unmodifiable(appointments));
      }
    } on FirebaseException catch (error) {
      yield AppointmentsFailed(_firestoreFailureCode(error.code));
    } on Object {
      yield const AppointmentsFailed(AppointmentFailureCode.unknown);
    }
  }

  @override
  Stream<AppointmentResult> watchAppointment({
    required String spaceId,
    required String appointmentId,
  }) async* {
    try {
      await for (final document in _watchAppointment(spaceId, appointmentId)) {
        if (document == null) {
          yield const AppointmentLoaded(null);
          continue;
        }
        final appointment = _appointmentFrom(document);
        if (appointment == null) {
          yield const AppointmentFailed(AppointmentFailureCode.invalidData);
          continue;
        }
        yield AppointmentLoaded(appointment);
      }
    } on FirebaseException catch (error) {
      yield AppointmentFailed(_firestoreFailureCode(error.code));
    } on Object {
      yield const AppointmentFailed(AppointmentFailureCode.unknown);
    }
  }

  @override
  Future<AppointmentMutationResult> createAppointment({
    required String spaceId,
    required String createdByUid,
    required AppointmentDraft draft,
  }) async {
    final clinicianName = _normalizedOptional(draft.clinicianName);
    final location = _normalizedOptional(draft.location);
    final notes = _normalizedOptional(draft.notes);
    final payload = <String, Object?>{
      'recipientId': draft.recipientId,
      'title': draft.title.trim(),
      'clinicianName': ?clinicianName,
      'location': ?location,
      'notes': ?notes,
      'startsAt': Timestamp.fromDate(draft.startsAt.toUtc()),
      'timeZone': draft.timeZone.trim(),
      'caregiverUids': List<String>.unmodifiable(draft.caregiverUids),
      'status': AppointmentStatus.scheduled.toWireValue(),
      'createdByUid': createdByUid,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    try {
      final appointmentId = await _createAppointment(spaceId, payload);
      if (appointmentId.isEmpty) {
        return const AppointmentMutationFailed(
          AppointmentFailureCode.invalidData,
        );
      }
      return const AppointmentMutationSuccess();
    } on FirebaseException catch (error) {
      return AppointmentMutationFailed(_firestoreFailureCode(error.code));
    } on Object {
      return const AppointmentMutationFailed(AppointmentFailureCode.unknown);
    }
  }

  @override
  Future<AppointmentMutationResult> markCompleted({
    required String spaceId,
    required String appointmentId,
    required String actorUid,
  }) async {
    final payload = <String, Object?>{
      'status': AppointmentStatus.completed.toWireValue(),
      'completedByUid': actorUid,
      'completedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    try {
      await _updateAppointment(spaceId, appointmentId, payload);
      return const AppointmentMutationSuccess();
    } on FirebaseException catch (error) {
      return AppointmentMutationFailed(_firestoreFailureCode(error.code));
    } on Object {
      return const AppointmentMutationFailed(AppointmentFailureCode.unknown);
    }
  }

  int _compareAppointments(Appointment a, Appointment b) {
    final startsCompare = a.startsAt.compareTo(b.startsAt);
    if (startsCompare != 0) {
      return startsCompare;
    }
    return a.id.compareTo(b.id);
  }

  String? _normalizedOptional(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }

  Appointment? _appointmentFrom(AppointmentDocument document) {
    final data = document.data;
    final title = data['title'];
    final recipientId = data['recipientId'];
    final timeZone = data['timeZone'];
    final createdByUid = data['createdByUid'];
    final status = AppointmentStatus.fromWireValue(data['status']);
    if (title is! String ||
        title.trim().isEmpty ||
        title.trim().length > AppointmentRules.maxTitleLength ||
        recipientId is! String ||
        recipientId.trim().isEmpty ||
        timeZone is! String ||
        timeZone.trim().isEmpty ||
        timeZone.trim().length > 64 ||
        createdByUid is! String ||
        createdByUid.trim().isEmpty ||
        status == null) {
      return null;
    }

    final startsAt = _requiredDate(data, 'startsAt');
    final startsAtValue = startsAt.value;
    if (startsAt.invalid || startsAtValue == null) {
      return null;
    }
    final caregiverUids = _caregiverUids(data['caregiverUids']);
    if (caregiverUids == null) {
      return null;
    }

    final clinicianName = _optionalText(
      data,
      'clinicianName',
      AppointmentRules.maxClinicianNameLength,
    );
    final location = _optionalText(
      data,
      'location',
      AppointmentRules.maxLocationLength,
    );
    final notes = _optionalText(data, 'notes', AppointmentRules.maxNotesLength);
    if (clinicianName.invalid || location.invalid || notes.invalid) {
      return null;
    }

    final completedByUid = _optionalId(data, 'completedByUid');
    if (completedByUid.invalid) {
      return null;
    }
    final completedAt = _optionalDate(data, 'completedAt');
    final createdAt = _optionalDate(data, 'createdAt');
    final updatedAt = _optionalDate(data, 'updatedAt');
    if (completedAt.invalid || createdAt.invalid || updatedAt.invalid) {
      return null;
    }

    return Appointment(
      id: document.id,
      recipientId: recipientId.trim(),
      title: title.trim(),
      clinicianName: clinicianName.value,
      location: location.value,
      notes: notes.value,
      startsAt: startsAtValue,
      timeZone: timeZone.trim(),
      caregiverUids: List<String>.unmodifiable(caregiverUids),
      status: status,
      completedByUid: completedByUid.value,
      completedAt: completedAt.value,
      createdByUid: createdByUid.trim(),
      createdAt: createdAt.value,
      updatedAt: updatedAt.value,
    );
  }

  List<String>? _caregiverUids(Object? raw) {
    if (raw is! List) {
      return null;
    }
    final uids = <String>[];
    for (final item in raw) {
      if (item is! String || item.trim().isEmpty || item.length > 128) {
        return null;
      }
      uids.add(item);
    }
    if (uids.isEmpty ||
        uids.length > AppointmentRules.maxCaregivers ||
        uids.toSet().length != uids.length) {
      return null;
    }
    return uids;
  }

  ({String? value, bool invalid}) _optionalText(
    Map<String, Object?> data,
    String key,
    int maxLength,
  ) {
    if (!data.containsKey(key) || data[key] == null) {
      return (value: null, invalid: false);
    }
    final raw = data[key];
    if (raw is! String) {
      return (value: null, invalid: true);
    }
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.length > maxLength) {
      return (value: null, invalid: true);
    }
    return (value: trimmed, invalid: false);
  }

  ({String? value, bool invalid}) _optionalId(
    Map<String, Object?> data,
    String key,
  ) {
    if (!data.containsKey(key) || data[key] == null) {
      return (value: null, invalid: false);
    }
    final raw = data[key];
    if (raw is! String) {
      return (value: null, invalid: true);
    }
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.length > 128) {
      return (value: null, invalid: true);
    }
    return (value: trimmed, invalid: false);
  }

  ({DateTime? value, bool invalid}) _requiredDate(
    Map<String, Object?> data,
    String key,
  ) {
    if (!data.containsKey(key) || data[key] == null) {
      return (value: null, invalid: true);
    }
    return _dateValue(data[key]);
  }

  ({DateTime? value, bool invalid}) _optionalDate(
    Map<String, Object?> data,
    String key,
  ) {
    if (!data.containsKey(key) || data[key] == null) {
      return (value: null, invalid: false);
    }
    return _dateValue(data[key]);
  }

  ({DateTime? value, bool invalid}) _dateValue(Object? raw) {
    if (raw is Timestamp) {
      return (value: raw.toDate().toUtc(), invalid: false);
    }
    if (raw is DateTime) {
      return (value: raw.toUtc(), invalid: false);
    }
    return (value: null, invalid: true);
  }

  AppointmentFailureCode _firestoreFailureCode(String code) {
    return switch (code) {
      'permission-denied' => AppointmentFailureCode.permissionDenied,
      'unauthenticated' => AppointmentFailureCode.unauthenticated,
      'invalid-argument' => AppointmentFailureCode.invalidInput,
      'not-found' => AppointmentFailureCode.notFound,
      'unavailable' ||
      'deadline-exceeded' => AppointmentFailureCode.unavailable,
      _ => AppointmentFailureCode.unknown,
    };
  }
}
