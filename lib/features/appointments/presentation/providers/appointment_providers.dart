import 'package:app_medicament/core/l10n/generated/app_localizations.dart';
import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:app_medicament/features/appointments/domain/value_objects/appointment_draft.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

typedef AppointmentDetailsQuery = ({String spaceId, String appointmentId});
typedef AppointmentDatePicker = Future<DateTime?> Function(
  BuildContext context,
  DateTime initialDate,
);
typedef AppointmentTimePicker = Future<TimeOfDay?> Function(
  BuildContext context,
  TimeOfDay initialTime,
);

final appointmentsProvider = StreamProvider.autoDispose
    .family<AppointmentsResult, String>((ref, spaceId) {
      return ref
          .watch(appointmentRepositoryProvider)
          .watchAppointments(spaceId: spaceId);
    });

final appointmentDetailsProvider = StreamProvider.autoDispose
    .family<AppointmentResult, AppointmentDetailsQuery>((ref, query) {
      return ref
          .watch(appointmentRepositoryProvider)
          .watchAppointment(
            spaceId: query.spaceId,
            appointmentId: query.appointmentId,
          );
    });

final appointmentDatePickerProvider = Provider<AppointmentDatePicker>((ref) {
  return (context, initialDate) => showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: DateTime(initialDate.year - 5),
    lastDate: DateTime(initialDate.year + 5),
  );
});

final appointmentTimePickerProvider = Provider<AppointmentTimePicker>((ref) {
  return (context, initialTime) => showTimePicker(
    context: context,
    initialTime: initialTime,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
      child: child ?? const SizedBox.shrink(),
    ),
  );
});

class AddAppointmentState {
  const AddAppointmentState({this.isSaving = false, this.failureCode});

  final bool isSaving;
  final AppointmentFailureCode? failureCode;
}

final addAppointmentControllerProvider =
    NotifierProvider.autoDispose<AddAppointmentController, AddAppointmentState>(
      AddAppointmentController.new,
    );

class AddAppointmentController extends Notifier<AddAppointmentState> {
  @override
  AddAppointmentState build() => const AddAppointmentState();

  Future<bool> create({
    required String spaceId,
    required String createdByUid,
    required AppointmentDraft draft,
  }) async {
    if (state.isSaving) {
      return false;
    }
    state = const AddAppointmentState(isSaving: true);
    final result = await ref
        .read(appointmentRepositoryProvider)
        .createAppointment(
          spaceId: spaceId,
          createdByUid: createdByUid,
          draft: draft,
        );
    if (!ref.mounted) {
      return false;
    }
    switch (result) {
      case AppointmentMutationSuccess():
        state = const AddAppointmentState();
        return true;
      case AppointmentMutationFailed(:final code):
        state = AddAppointmentState(failureCode: code);
        return false;
    }
  }
}

class AppointmentCompletionState {
  const AppointmentCompletionState({
    this.isSaving = false,
    this.succeeded = false,
    this.failureCode,
  });

  final bool isSaving;
  final bool succeeded;
  final AppointmentFailureCode? failureCode;
}

final appointmentCompletionControllerProvider =
    NotifierProvider.autoDispose<
      AppointmentCompletionController,
      AppointmentCompletionState
    >(AppointmentCompletionController.new);

class AppointmentCompletionController
    extends Notifier<AppointmentCompletionState> {
  @override
  AppointmentCompletionState build() => const AppointmentCompletionState();

  /// Marks an appointment completed. A double-tap lock blocks repeat calls and
  /// the UI never changes status optimistically.
  Future<bool> markDone({
    required String spaceId,
    required String appointmentId,
    required String actorUid,
  }) async {
    if (state.isSaving || state.succeeded) {
      return false;
    }
    state = const AppointmentCompletionState(isSaving: true);
    final result = await ref
        .read(appointmentRepositoryProvider)
        .markCompleted(
          spaceId: spaceId,
          appointmentId: appointmentId,
          actorUid: actorUid,
        );
    if (!ref.mounted) {
      return false;
    }
    switch (result) {
      case AppointmentMutationSuccess():
        state = const AppointmentCompletionState(succeeded: true);
        return true;
      case AppointmentMutationFailed(:final code):
        state = AppointmentCompletionState(failureCode: code);
        return false;
    }
  }
}

String appointmentFailureMessage(
  AppLocalizations l10n,
  AppointmentFailureCode code,
) {
  return switch (code) {
    AppointmentFailureCode.invalidInput => l10n.appointmentErrorInvalidInput,
    AppointmentFailureCode.invalidData => l10n.appointmentErrorInvalidData,
    AppointmentFailureCode.permissionDenied =>
      l10n.appointmentErrorPermissionDenied,
    AppointmentFailureCode.unauthenticated =>
      l10n.appointmentErrorUnauthenticated,
    AppointmentFailureCode.notFound => l10n.appointmentErrorNotFound,
    AppointmentFailureCode.unavailable => l10n.appointmentErrorUnavailable,
    AppointmentFailureCode.unknown => l10n.appointmentErrorUnknown,
  };
}

Map<String, String> appointmentMemberNames(MembersResult? result) {
  if (result is! MembersLoaded) {
    return const <String, String>{};
  }
  return <String, String>{
    for (final member in result.members) member.uid: member.displayName,
  };
}

String appointmentAccompanyingNames({
  required AppLocalizations l10n,
  required List<String> caregiverUids,
  required Map<String, String> memberNames,
}) {
  return caregiverUids
      .map((uid) => memberNames[uid] ?? l10n.appointmentUnknownMember)
      .join(l10n.appointmentNamesSeparator);
}

String appointmentCaregiverErrorMessage(
  AppLocalizations l10n,
  AppointmentCaregiverError error,
) {
  return switch (error) {
    AppointmentCaregiverError.required => l10n.appointmentCaregiversRequired,
    AppointmentCaregiverError.limit => l10n.appointmentCaregiversLimit,
  };
}

String appointmentTextErrorMessage({
  required AppLocalizations l10n,
  required AppointmentTextError error,
  required String requiredMessage,
  required String tooLongMessage,
}) {
  return switch (error) {
    AppointmentTextError.required => requiredMessage,
    AppointmentTextError.tooLong => tooLongMessage,
  };
}
