import 'package:app_medicament/features/care_space/domain/entities/family_invitation.dart';

/// Errors from invitation calls and Firestore reads, mapped to friendly
/// client-side categories.
enum InvitationFailureCode {
  invalidInput,
  invalidInvitation,
  wrongAccount,
  permissionDenied,
  alreadyPending,
  unauthenticated,
  unavailable,
  invalidData,
  unknown,
}

sealed class CreateInvitationResult {
  const CreateInvitationResult();
}

final class CreateInvitationSuccess extends CreateInvitationResult {
  const CreateInvitationSuccess({required this.invitationId});

  final String invitationId;
}

final class CreateInvitationFailure extends CreateInvitationResult {
  const CreateInvitationFailure(this.code);

  final InvitationFailureCode code;
}

sealed class PendingInvitationsResult {
  const PendingInvitationsResult();
}

final class PendingInvitationsLoaded extends PendingInvitationsResult {
  const PendingInvitationsLoaded(this.invitations);

  final List<FamilyInvitation> invitations;
}

final class PendingInvitationsFailed extends PendingInvitationsResult {
  const PendingInvitationsFailed(this.code);

  final InvitationFailureCode code;
}

sealed class RevokeInvitationResult {
  const RevokeInvitationResult();
}

final class RevokeInvitationSuccess extends RevokeInvitationResult {
  const RevokeInvitationSuccess();
}

final class RevokeInvitationFailure extends RevokeInvitationResult {
  const RevokeInvitationFailure(this.code);

  final InvitationFailureCode code;
}

sealed class AcceptInvitationResult {
  const AcceptInvitationResult();
}

final class AcceptInvitationSuccess extends AcceptInvitationResult {
  const AcceptInvitationSuccess({required this.spaceId});

  final String spaceId;
}

final class AcceptInvitationFailure extends AcceptInvitationResult {
  const AcceptInvitationFailure(this.code);

  final InvitationFailureCode code;
}

/// Invitation operations exposed to the app. Screens never call Firebase
/// directly.
abstract interface class InvitationRepository {
  Future<CreateInvitationResult> createInvitation({
    required String spaceId,
    required String email,
    required String role,
  });

  Future<PendingInvitationsResult> fetchPendingInvitations({
    required String spaceId,
  });

  Future<RevokeInvitationResult> revokeInvitation({
    required String spaceId,
    required String invitationId,
  });

  Future<AcceptInvitationResult> acceptInvitation({
    required String invitationId,
    required String token,
  });
}
