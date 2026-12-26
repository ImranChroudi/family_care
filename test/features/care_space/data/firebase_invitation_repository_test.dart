import 'package:app_medicament/features/care_space/data/firebase_invitation_repository.dart';
import 'package:app_medicament/features/care_space/domain/entities/family_invitation.dart';
import 'package:app_medicament/features/care_space/domain/repositories/invitation_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeFunctionsException extends FirebaseFunctionsException {
  _FakeFunctionsException(String code)
    : super(message: 'Fictional callable failure', code: code);
}

Future<Object?> _unusedCreate(Map<String, Object?> payload) async => null;
Future<Object?> _unusedAccept(Map<String, Object?> payload) async => null;
Future<List<InvitationDocument>> _emptyPending(String spaceId) async => [];
Future<void> _unusedRevoke(String spaceId, String invitationId) async {}

FirebaseInvitationRepository _repository({
  CreateInvitationHandler? create,
  AcceptInvitationHandler? accept,
  ReadPendingInvitationsHandler? read,
  RevokeInvitationHandler? revoke,
}) {
  return FirebaseInvitationRepository.withHandlers(
    create ?? _unusedCreate,
    accept ?? _unusedAccept,
    read ?? _emptyPending,
    revoke ?? _unusedRevoke,
  );
}

void main() {
  group('createInvitation', () {
    test('sends the three fields and returns the created id', () async {
      Map<String, Object?>? payload;
      final repository = _repository(
        create: (value) async {
          payload = value;
          return {'invitationId': 'inv-1'};
        },
      );

      final result = await repository.createInvitation(
        spaceId: 'space-1',
        email: 'new.member@example.test',
        role: 'caregiver',
      );

      expect(payload, {
        'spaceId': 'space-1',
        'email': 'new.member@example.test',
        'role': 'caregiver',
      });
      expect(result, isA<CreateInvitationSuccess>());
      expect((result as CreateInvitationSuccess).invitationId, 'inv-1');
    });

    test('maps function errors to friendly failure codes', () async {
      const cases = {
        'invalid-argument': InvitationFailureCode.invalidInput,
        'already-exists': InvitationFailureCode.alreadyPending,
        'unauthenticated': InvitationFailureCode.unauthenticated,
        'permission-denied': InvitationFailureCode.permissionDenied,
        'unavailable': InvitationFailureCode.unavailable,
        'deadline-exceeded': InvitationFailureCode.unavailable,
        'failed-precondition': InvitationFailureCode.unknown,
        'internal': InvitationFailureCode.unknown,
      };

      for (final entry in cases.entries) {
        final repository = _repository(
          create: (value) async => throw _FakeFunctionsException(entry.key),
        );
        final result = await repository.createInvitation(
          spaceId: 'space-1',
          email: 'new.member@example.test',
          role: 'caregiver',
        );

        expect(
          result,
          isA<CreateInvitationFailure>().having(
            (failed) => failed.code,
            'code',
            entry.value,
          ),
          reason: entry.key,
        );
      }
    });

    test('rejects malformed success payloads', () async {
      for (final payload in [null, 'text', <Object?>[], <String, Object?>{}]) {
        final repository = _repository(create: (value) async => payload);
        final result = await repository.createInvitation(
          spaceId: 'space-1',
          email: 'new.member@example.test',
          role: 'caregiver',
        );

        expect(
          result,
          isA<CreateInvitationFailure>().having(
            (failed) => failed.code,
            'code',
            InvitationFailureCode.invalidData,
          ),
        );
      }
    });
  });

  group('fetchPendingInvitations', () {
    test('parses fields and sorts newest createdAt first', () async {
      final repository = _repository(
        read: (spaceId) async => [
          (
            id: 'old',
            data: {
              'email': ' Old@Example.TEST ',
              'role': 'caregiver',
              'status': 'pending',
              'createdAt': Timestamp.fromDate(DateTime.utc(2026, 1, 1)),
              'expiresAt': Timestamp.fromDate(DateTime.utc(2026, 1, 8)),
            },
          ),
          (
            id: 'new',
            data: {
              'email': 'new@example.test',
              'role': 'caregiver',
              'status': 'accepted',
              'createdAt': Timestamp.fromDate(DateTime.utc(2026, 1, 2)),
            },
          ),
          (
            id: 'unknown',
            data: {
              'email': 'unknown@example.test',
              'role': 'caregiver',
              'status': 'something-else',
            },
          ),
        ],
      );

      final result = await repository.fetchPendingInvitations(
        spaceId: 'space-1',
      );

      expect(result, isA<PendingInvitationsLoaded>());
      final invitations = (result as PendingInvitationsLoaded).invitations;
      expect(invitations.map((invitation) => invitation.id), [
        'new',
        'old',
        'unknown',
      ]);
      expect(invitations[0].status, InvitationStatus.accepted);
      expect(invitations[1].email, 'Old@Example.TEST');
      expect(invitations[1].status, InvitationStatus.pending);
      expect(invitations[1].expiresAt, DateTime.utc(2026, 1, 8));
      expect(invitations[2].status, InvitationStatus.unknown);
      expect(invitations[2].createdAt, isNull);
    });

    test('maps all known invitation statuses', () async {
      final repository = _repository(
        read: (spaceId) async => [
          for (final status in ['pending', 'accepted', 'expired', 'revoked'])
            (
              id: status,
              data: {
                'email': '$status@example.test',
                'role': 'caregiver',
                'status': status,
              },
            ),
        ],
      );

      final result = await repository.fetchPendingInvitations(
        spaceId: 'space-1',
      ) as PendingInvitationsLoaded;

      expect(result.invitations.map((invitation) => invitation.status), [
        InvitationStatus.pending,
        InvitationStatus.accepted,
        InvitationStatus.expired,
        InvitationStatus.revoked,
      ]);
    });

    test('rejects malformed invitation documents', () async {
      final malformed = [
        {'role': 'caregiver', 'status': 'pending'},
        {'email': 'a@example.test', 'status': 'pending'},
        {'email': 'a@example.test', 'role': 'caregiver'},
        {'email': 'a@example.test', 'role': 'caregiver', 'status': 1},
      ];

      for (final data in malformed) {
        final repository = _repository(
          read: (spaceId) async => [(id: 'inv-1', data: data)],
        );
        final result = await repository.fetchPendingInvitations(
          spaceId: 'space-1',
        );

        expect(
          result,
          isA<PendingInvitationsFailed>().having(
            (failed) => failed.code,
            'code',
            InvitationFailureCode.invalidData,
          ),
        );
      }
    });

    test('maps Firestore failures to a non-throwing result', () async {
      const cases = {
        'permission-denied': InvitationFailureCode.permissionDenied,
        'unavailable': InvitationFailureCode.unavailable,
        'deadline-exceeded': InvitationFailureCode.unavailable,
        'not-found': InvitationFailureCode.invalidInvitation,
        'internal': InvitationFailureCode.unknown,
      };

      for (final entry in cases.entries) {
        final repository = _repository(
          read: (spaceId) async => throw FirebaseException(
            plugin: 'cloud_firestore',
            code: entry.key,
          ),
        );
        final result = await repository.fetchPendingInvitations(
          spaceId: 'space-1',
        );

        expect(
          result,
          isA<PendingInvitationsFailed>().having(
            (failed) => failed.code,
            'code',
            entry.value,
          ),
          reason: entry.key,
        );
      }
    });
  });

  group('revokeInvitation', () {
    test('sends the space and invitation ids', () async {
      String? receivedSpaceId;
      String? receivedInvitationId;
      final repository = _repository(
        revoke: (spaceId, invitationId) async {
          receivedSpaceId = spaceId;
          receivedInvitationId = invitationId;
        },
      );

      final result = await repository.revokeInvitation(
        spaceId: 'space-1',
        invitationId: 'inv-1',
      );

      expect(receivedSpaceId, 'space-1');
      expect(receivedInvitationId, 'inv-1');
      expect(result, isA<RevokeInvitationSuccess>());
    });

    test('maps Firestore failures to a non-throwing result', () async {
      const cases = {
        'permission-denied': InvitationFailureCode.permissionDenied,
        'unavailable': InvitationFailureCode.unavailable,
        'not-found': InvitationFailureCode.invalidInvitation,
        'internal': InvitationFailureCode.unknown,
      };

      for (final entry in cases.entries) {
        final repository = _repository(
          revoke: (spaceId, invitationId) async => throw FirebaseException(
            plugin: 'cloud_firestore',
            code: entry.key,
          ),
        );
        final result = await repository.revokeInvitation(
          spaceId: 'space-1',
          invitationId: 'inv-1',
        );

        expect(
          result,
          isA<RevokeInvitationFailure>().having(
            (failed) => failed.code,
            'code',
            entry.value,
          ),
          reason: entry.key,
        );
      }
    });
  });

  group('acceptInvitation', () {
    test('sends the two fields and returns the space id', () async {
      Map<String, Object?>? payload;
      final repository = _repository(
        accept: (value) async {
          payload = value;
          return {'spaceId': 'space-1'};
        },
      );

      final result = await repository.acceptInvitation(
        invitationId: 'inv-1',
        token: 'token-123',
      );

      expect(payload, {'invitationId': 'inv-1', 'token': 'token-123'});
      expect(result, isA<AcceptInvitationSuccess>());
      expect((result as AcceptInvitationSuccess).spaceId, 'space-1');
    });

    test('maps function errors to friendly failure codes', () async {
      const cases = {
        'invalid-argument': InvitationFailureCode.invalidInput,
        'not-found': InvitationFailureCode.invalidInvitation,
        'failed-precondition': InvitationFailureCode.invalidInvitation,
        'permission-denied': InvitationFailureCode.wrongAccount,
        'unauthenticated': InvitationFailureCode.unauthenticated,
        'unavailable': InvitationFailureCode.unavailable,
        'deadline-exceeded': InvitationFailureCode.unavailable,
        'internal': InvitationFailureCode.unknown,
      };

      for (final entry in cases.entries) {
        final repository = _repository(
          accept: (value) async => throw _FakeFunctionsException(entry.key),
        );
        final result = await repository.acceptInvitation(
          invitationId: 'inv-1',
          token: 'token-123',
        );

        expect(
          result,
          isA<AcceptInvitationFailure>().having(
            (failed) => failed.code,
            'code',
            entry.value,
          ),
          reason: entry.key,
        );
      }
    });

    test('rejects malformed success payloads', () async {
      for (final payload in [
        null,
        'text',
        <Object?>[],
        <String, Object?>{},
        {'spaceId': ''},
        {'spaceId': 42},
      ]) {
        final repository = _repository(accept: (value) async => payload);
        final result = await repository.acceptInvitation(
          invitationId: 'inv-1',
          token: 'token-123',
        );

        expect(
          result,
          isA<AcceptInvitationFailure>().having(
            (failed) => failed.code,
            'code',
            InvitationFailureCode.invalidData,
          ),
        );
      }
    });
  });
}
