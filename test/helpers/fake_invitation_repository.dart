import 'dart:async';

import 'package:app_medicament/features/care_space/domain/entities/family_invitation.dart';
import 'package:app_medicament/features/care_space/domain/repositories/invitation_repository.dart';

class FakeInvitationRepository implements InvitationRepository {
  List<FamilyInvitation> pendingInvitations = [];
  InvitationFailureCode? fetchFailureCode;
  InvitationFailureCode? createFailureCode;
  Map<String, InvitationFailureCode> createFailuresByEmail = {};
  InvitationFailureCode? revokeFailureCode;
  InvitationFailureCode? acceptFailureCode;
  String acceptSpaceId = 'test-space';

  Completer<void>? fetchPending;
  Completer<void>? createPending;
  Completer<void>? revokePending;
  Completer<void>? acceptPending;

  int fetchCalls = 0;
  int createCalls = 0;
  int revokeCalls = 0;
  int acceptCalls = 0;

  final List<({String spaceId, String email, String role})> createRequests = [];
  final List<({String spaceId, String invitationId})> revokeRequests = [];
  final List<({String invitationId, String token})> acceptRequests = [];
  final List<String> fetchSpaceIds = [];

  @override
  Future<CreateInvitationResult> createInvitation({
    required String spaceId,
    required String email,
    required String role,
  }) async {
    createRequests.add((spaceId: spaceId, email: email, role: role));
    createCalls++;
    final pending = createPending;
    if (pending != null) {
      await pending.future;
    }
    final failure = createFailuresByEmail[email] ?? createFailureCode;
    if (failure != null) {
      return CreateInvitationFailure(failure);
    }
    final invitationId = 'inv-$createCalls';
    pendingInvitations = [
      ...pendingInvitations,
      FamilyInvitation(
        id: invitationId,
        email: email,
        role: role,
        status: InvitationStatus.pending,
        createdAt: DateTime.now().toUtc(),
      ),
    ];
    return CreateInvitationSuccess(invitationId: invitationId);
  }

  @override
  Future<PendingInvitationsResult> fetchPendingInvitations({
    required String spaceId,
  }) async {
    fetchSpaceIds.add(spaceId);
    fetchCalls++;
    final pending = fetchPending;
    if (pending != null) {
      await pending.future;
    }
    final failure = fetchFailureCode;
    if (failure != null) {
      return PendingInvitationsFailed(failure);
    }
    return PendingInvitationsLoaded(
      List<FamilyInvitation>.from(pendingInvitations),
    );
  }

  @override
  Future<RevokeInvitationResult> revokeInvitation({
    required String spaceId,
    required String invitationId,
  }) async {
    revokeRequests.add((spaceId: spaceId, invitationId: invitationId));
    revokeCalls++;
    final pending = revokePending;
    if (pending != null) {
      await pending.future;
    }
    final failure = revokeFailureCode;
    if (failure != null) {
      return RevokeInvitationFailure(failure);
    }
    pendingInvitations = [
      for (final invitation in pendingInvitations)
        if (invitation.id != invitationId) invitation,
    ];
    return const RevokeInvitationSuccess();
  }

  @override
  Future<AcceptInvitationResult> acceptInvitation({
    required String invitationId,
    required String token,
  }) async {
    acceptRequests.add((invitationId: invitationId, token: token));
    acceptCalls++;
    final pending = acceptPending;
    if (pending != null) {
      await pending.future;
    }
    final failure = acceptFailureCode;
    if (failure != null) {
      return AcceptInvitationFailure(failure);
    }
    return AcceptInvitationSuccess(spaceId: acceptSpaceId);
  }
}
