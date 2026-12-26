import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/space_membership_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Reads the user's `users/{uid}/spaces` mirror written by Cloud Functions.
class FirestoreSpaceMembershipRepository implements SpaceMembershipRepository {
  FirestoreSpaceMembershipRepository(FirebaseFirestore firestore)
    : _readMirror = ((uid) async {
        final snapshot = await firestore
            .collection('users')
            .doc(uid)
            .collection('spaces')
            .limit(1)
            .get();
        if (snapshot.docs.isEmpty) {
          return null;
        }
        return snapshot.docs.first.data();
      });

  FirestoreSpaceMembershipRepository.withReader(this._readMirror);

  final Future<Map<String, dynamic>?> Function(String uid) _readMirror;

  @override
  Future<SpaceMembershipResult> fetchMySpace(String uid) async {
    try {
      final data = await _readMirror(uid);
      if (data == null) {
        return const SpaceMembershipLoaded(null);
      }

      final spaceId = data['spaceId'];
      final spaceName = data['spaceName'];
      final role = SpaceRole.fromWireValue(data['role']);
      if (spaceId is! String ||
          spaceId.isEmpty ||
          spaceName is! String ||
          spaceName.isEmpty ||
          role == SpaceRole.unknown) {
        return const SpaceMembershipFailed(
          SpaceMembershipFailureCode.invalidData,
        );
      }

      return SpaceMembershipLoaded(
        SpaceMembership(spaceId: spaceId, spaceName: spaceName, role: role),
      );
    } on FirebaseException catch (error) {
      final code = switch (error.code) {
        'permission-denied' => SpaceMembershipFailureCode.permissionDenied,
        'unavailable' => SpaceMembershipFailureCode.unavailable,
        _ => SpaceMembershipFailureCode.unknown,
      };
      return SpaceMembershipFailed(code);
    } on Object {
      return const SpaceMembershipFailed(SpaceMembershipFailureCode.unknown);
    }
  }
}
