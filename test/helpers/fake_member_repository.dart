import 'dart:async';

import 'package:app_medicament/features/care_space/domain/entities/space_member.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';

class FakeMemberRepository implements MemberRepository {
  MembersResult result = const MembersLoaded(<SpaceMember>[]);
  Completer<void>? pending;
  int fetchCalls = 0;
  String? lastSpaceId;

  @override
  Future<MembersResult> fetchMembers({required String spaceId}) async {
    fetchCalls++;
    lastSpaceId = spaceId;
    final wait = pending;
    if (wait != null) {
      await wait.future;
    }
    return result;
  }
}
