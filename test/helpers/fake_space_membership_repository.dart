import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/space_membership_repository.dart';

class FakeSpaceMembershipRepository implements SpaceMembershipRepository {
  FakeSpaceMembershipRepository({this.membership});

  SpaceMembership? membership;
  SpaceMembershipFailureCode? failureCode;
  int fetchCalls = 0;
  String? lastUid;

  @override
  Future<SpaceMembershipResult> fetchMySpace(String uid) async {
    fetchCalls++;
    lastUid = uid;
    final failure = failureCode;
    if (failure != null) {
      return SpaceMembershipFailed(failure);
    }
    return SpaceMembershipLoaded(membership);
  }
}
