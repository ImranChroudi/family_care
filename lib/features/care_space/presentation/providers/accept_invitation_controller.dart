import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/features/care_space/domain/repositories/invitation_repository.dart';
import 'package:app_medicament/features/care_space/domain/value_objects/invitation_code.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AcceptInvitationState {
  const AcceptInvitationState({this.isSubmitting = false, this.failureCode});

  final bool isSubmitting;
  final InvitationFailureCode? failureCode;
}

final acceptInvitationControllerProvider =
    NotifierProvider.autoDispose<
      AcceptInvitationController,
      AcceptInvitationState
    >(AcceptInvitationController.new);

class AcceptInvitationController extends Notifier<AcceptInvitationState> {
  @override
  AcceptInvitationState build() => const AcceptInvitationState();

  Future<bool> submit({
    required InvitationCode code,
    required String uid,
  }) async {
    if (state.isSubmitting) {
      return false;
    }
    state = const AcceptInvitationState(isSubmitting: true);

    final result = await ref
        .read(invitationRepositoryProvider)
        .acceptInvitation(invitationId: code.invitationId, token: code.token);
    if (!ref.mounted) {
      return false;
    }

    switch (result) {
      case AcceptInvitationSuccess():
        ref.invalidate(spaceMembershipProvider(uid));
        state = const AcceptInvitationState();
        return true;
      case AcceptInvitationFailure(:final code):
        state = AcceptInvitationState(failureCode: code);
        return false;
    }
  }
}
