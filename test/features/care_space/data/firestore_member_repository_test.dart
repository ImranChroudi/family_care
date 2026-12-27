import 'package:app_medicament/features/care_space/data/firestore_member_repository.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_member.dart';
import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:app_medicament/features/care_space/domain/repositories/member_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

MemberDocument _member({
  required String id,
  String role = 'caregiver',
  String status = 'active',
  Object? displayName = 'Omar',
}) {
  return (
    id: id,
    data: <String, Object?>{
      'role': role,
      'status': status,
      'displayName': displayName,
    },
  );
}

void main() {
  test('maps members, trims names, and sorts active members first', () async {
    String? requestedSpace;
    final repository = FirestoreMemberRepository.withReader((spaceId) async {
      requestedSpace = spaceId;
      return [
        _member(id: 'z-removed', status: 'removed', displayName: 'Zineb'),
        _member(id: 'b-active', displayName: '  Sara  '),
        _member(id: 'a-active', role: 'admin', displayName: 'amina'),
      ];
    });

    final result = await repository.fetchMembers(spaceId: 'space-1');

    expect(requestedSpace, 'space-1');
    expect(result, isA<MembersLoaded>());
    final members = (result as MembersLoaded).members;
    expect(members.map((m) => m.uid), ['a-active', 'b-active', 'z-removed']);
    expect(members.first.role, SpaceRole.admin);
    expect(members.first.displayName, 'amina');
    expect(members[1].displayName, 'Sara');
    expect(members.last.status, MemberStatus.removed);
  });

  test('returns invalidData for malformed member documents', () async {
    final cases = [
      _member(id: 'u1', role: 'owner'),
      _member(id: 'u2', status: 'deleted'),
      _member(id: 'u3', displayName: null),
      _member(id: 'u4', displayName: 42),
    ];

    for (final document in cases) {
      final repository = FirestoreMemberRepository.withReader(
        (spaceId) async => [document],
      );
      final result = await repository.fetchMembers(spaceId: 'space-1');
      expect(
        result,
        isA<MembersFailed>().having(
          (failure) => failure.code,
          'code',
          MemberFailureCode.invalidData,
        ),
      );
    }
  });

  test('maps Firestore and unexpected errors', () async {
    const expected = {
      'permission-denied': MemberFailureCode.permissionDenied,
      'unavailable': MemberFailureCode.unavailable,
      'deadline-exceeded': MemberFailureCode.unavailable,
      'internal': MemberFailureCode.unknown,
    };
    for (final entry in expected.entries) {
      final repository = FirestoreMemberRepository.withReader(
        (spaceId) async =>
            throw FirebaseException(plugin: 'cloud_firestore', code: entry.key),
      );
      final result = await repository.fetchMembers(spaceId: 'space-1');
      expect(
        result,
        isA<MembersFailed>().having(
          (failure) => failure.code,
          'code',
          entry.value,
        ),
        reason: entry.key,
      );
    }

    final unexpected = FirestoreMemberRepository.withReader(
      (spaceId) async => throw StateError('boom'),
    );
    expect(
      await unexpected.fetchMembers(spaceId: 'space-1'),
      isA<MembersFailed>().having(
        (failure) => failure.code,
        'code',
        MemberFailureCode.unknown,
      ),
    );
  });
}
