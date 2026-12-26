import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';

/// Result of reading the signed-in user's space membership.
sealed class SpaceMembershipResult {
  const SpaceMembershipResult();
}

final class SpaceMembershipLoaded extends SpaceMembershipResult {
  const SpaceMembershipLoaded(this.membership);

  /// Null when the user has not created or joined a family space yet.
  final SpaceMembership? membership;
}

final class SpaceMembershipFailed extends SpaceMembershipResult {
  const SpaceMembershipFailed(this.code);

  final SpaceMembershipFailureCode code;
}

enum SpaceMembershipFailureCode {
  permissionDenied,
  unavailable,
  invalidData,
  unknown,
}

abstract interface class SpaceMembershipRepository {
  Future<SpaceMembershipResult> fetchMySpace(String uid);
}
