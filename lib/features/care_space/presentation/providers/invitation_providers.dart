import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/features/care_space/domain/repositories/invitation_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final pendingInvitationsProvider = FutureProvider.autoDispose
    .family<PendingInvitationsResult, String>((ref, spaceId) {
      return ref
          .watch(invitationRepositoryProvider)
          .fetchPendingInvitations(spaceId: spaceId);
    });

class RevokeInvitationState {
  const RevokeInvitationState({this.revokingId, this.failureCode});

  final String? revokingId;
  final InvitationFailureCode? failureCode;
}

final revokeInvitationControllerProvider =
    NotifierProvider.autoDispose<
      RevokeInvitationController,
      RevokeInvitationState
    >(RevokeInvitationController.new);

class RevokeInvitationController extends Notifier<RevokeInvitationState> {
  @override
  RevokeInvitationState build() => const RevokeInvitationState();

  Future<bool> revoke({
    required String spaceId,
    required String invitationId,
  }) async {
    if (state.revokingId != null) {
      return false;
    }
    state = RevokeInvitationState(revokingId: invitationId);
    final result = await ref
        .read(invitationRepositoryProvider)
        .revokeInvitation(spaceId: spaceId, invitationId: invitationId);
    if (!ref.mounted) {
      return false;
    }
    switch (result) {
      case RevokeInvitationSuccess():
        ref.invalidate(pendingInvitationsProvider(spaceId));
        state = const RevokeInvitationState();
        return true;
      case RevokeInvitationFailure(:final code):
        state = RevokeInvitationState(failureCode: code);
        return false;
    }
  }
}
