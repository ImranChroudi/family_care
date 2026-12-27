import 'package:app_medicament/features/care_space/domain/entities/space_member.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

typedef MemberDocument = ({String id, Map<String, Object?> data});
typedef ReadMembersHandler = Future<List<MemberDocument>> Function(
  String spaceId,
);

/// Reads the space member directory (names and roles) for caregiver pickers,
/// dose attribution, and member lists. Active members may read this path.
class FirestoreMemberRepository implements MemberRepository {
  FirestoreMemberRepository(FirebaseFirestore firestore)
    : _readMembers = ((spaceId) async {
        final snapshot = await firestore
            .collection('spaces')
            .doc(spaceId)
            .collection('members')
            .limit(50)
            .get();
        return [
          for (final document in snapshot.docs)
            (id: document.id, data: document.data()),
        ];
      });

  FirestoreMemberRepository.withReader(this._readMembers);

  final ReadMembersHandler _readMembers;

  @override
  Future<MembersResult> fetchMembers({required String spaceId}) async {
    try {
      final documents = await _readMembers(spaceId);
      final members = <SpaceMember>[];
      for (final document in documents) {
        final member = _memberFrom(document);
        if (member == null) {
          return const MembersFailed(MemberFailureCode.invalidData);
        }
        members.add(member);
      }
      members.sort((a, b) {
        final activeA = a.status == MemberStatus.active ? 0 : 1;
        final activeB = b.status == MemberStatus.active ? 0 : 1;
        if (activeA != activeB) {
          return activeA.compareTo(activeB);
        }
        return a.displayName.toLowerCase().compareTo(
          b.displayName.toLowerCase(),
        );
      });
      return MembersLoaded(members);
    } on FirebaseException catch (error) {
      return MembersFailed(switch (error.code) {
        'permission-denied' => MemberFailureCode.permissionDenied,
        'unavailable' || 'deadline-exceeded' => MemberFailureCode.unavailable,
        _ => MemberFailureCode.unknown,
      });
    } on Object {
      return const MembersFailed(MemberFailureCode.unknown);
    }
  }

  SpaceMember? _memberFrom(MemberDocument document) {
    final role = SpaceRole.fromWireValue(document.data['role']);
    final status = MemberStatus.fromWireValue(document.data['status']);
    final displayName = document.data['displayName'];
    if (role == SpaceRole.unknown ||
        status == MemberStatus.unknown ||
        displayName is! String) {
      return null;
    }
    return SpaceMember(
      uid: document.id,
      role: role,
      status: status,
      displayName: displayName.trim(),
    );
  }
}
