import 'package:app_medicament/features/care_space/domain/entities/space_member.dart';

/// Errors when reading the space's member list.
enum MemberFailureCode { permissionDenied, unavailable, invalidData, unknown }

sealed class MembersResult {
  const MembersResult();
}

final class MembersLoaded extends MembersResult {
  const MembersLoaded(this.members);

  final List<SpaceMember> members;
}

final class MembersFailed extends MembersResult {
  const MembersFailed(this.code);

  final MemberFailureCode code;
}

abstract interface class MemberRepository {
  Future<MembersResult> fetchMembers({required String spaceId});
}
