import 'package:app_medicament/features/care_space/data/firestore_space_membership_repository.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/space_membership_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('returns the mirrored membership', () async {
    final repository = FirestoreSpaceMembershipRepository.withReader(
      (uid) async => {
        'spaceId': 'space-1',
        'spaceName': 'Family of Youssef',
        'role': 'caregiver',
      },
    );

    final result = await repository.fetchMySpace('user-1');

    expect(
      result,
      isA<SpaceMembershipLoaded>().having(
        (loaded) => loaded.membership,
        'membership',
        const SpaceMembership(
          spaceId: 'space-1',
          spaceName: 'Family of Youssef',
          role: SpaceRole.caregiver,
        ),
      ),
    );
  });

  test('returns no membership when the mirror is empty', () async {
    final repository = FirestoreSpaceMembershipRepository.withReader(
      (uid) async => null,
    );

    final result = await repository.fetchMySpace('user-1');

    expect(
      result,
      isA<SpaceMembershipLoaded>().having(
        (loaded) => loaded.membership,
        'membership',
        isNull,
      ),
    );
  });

  test('fails on malformed mirror data', () async {
    final repository = FirestoreSpaceMembershipRepository.withReader(
      (uid) async => {'spaceId': 'space-1'},
    );

    final result = await repository.fetchMySpace('user-1');

    expect(
      result,
      isA<SpaceMembershipFailed>().having(
        (failed) => failed.code,
        'code',
        SpaceMembershipFailureCode.invalidData,
      ),
    );
  });

  test('maps Firestore failures to a non-throwing result', () async {
    final repository = FirestoreSpaceMembershipRepository.withReader(
      (uid) async => throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      ),
    );

    final result = await repository.fetchMySpace('user-1');

    expect(
      result,
      isA<SpaceMembershipFailed>().having(
        (failed) => failed.code,
        'code',
        SpaceMembershipFailureCode.permissionDenied,
      ),
    );
  });
}
