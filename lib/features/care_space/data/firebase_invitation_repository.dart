import 'package:app_medicament/features/care_space/domain/entities/family_invitation.dart';
import 'package:app_medicament/features/care_space/domain/repositories/invitation_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

typedef InvitationDocument = ({String id, Map<String, Object?> data});

typedef CreateInvitationHandler = Future<Object?> Function(
  Map<String, Object?> payload,
);
typedef AcceptInvitationHandler = Future<Object?> Function(
  Map<String, Object?> payload,
);
typedef ReadPendingInvitationsHandler =
    Future<List<InvitationDocument>> Function(String spaceId);
typedef RevokeInvitationHandler = Future<void> Function(
  String spaceId,
  String invitationId,
);

/// Calls `createInvitation` / `acceptInvitation` and reads or revokes
/// invitations through Firebase. The rest of the app sees typed results.
class FirebaseInvitationRepository implements InvitationRepository {
  FirebaseInvitationRepository(
    FirebaseFunctions functions,
    FirebaseFirestore firestore,
  ) : _createInvitationHandler = ((payload) async {
        final result = await functions
            .httpsCallable('createInvitation')
            .call<Object?>(payload);
        return result.data;
      }),
      _acceptInvitationHandler = ((payload) async {
        final result = await functions
            .httpsCallable('acceptInvitation')
            .call<Object?>(payload);
        return result.data;
      }),
      _readPendingHandler = ((spaceId) async {
        final snapshot = await firestore
            .collection('spaces')
            .doc(spaceId)
            .collection('invitations')
            .where('status', isEqualTo: 'pending')
            .limit(50)
            .get();
        return [
          for (final document in snapshot.docs)
            (id: document.id, data: document.data()),
        ];
      }),
      _revokeHandler = ((spaceId, invitationId) async {
        await firestore
            .collection('spaces')
            .doc(spaceId)
            .collection('invitations')
            .doc(invitationId)
            .update({'status': 'revoked'});
      });

  FirebaseInvitationRepository.withHandlers(
    this._createInvitationHandler,
    this._acceptInvitationHandler,
    this._readPendingHandler,
    this._revokeHandler,
  );

  final CreateInvitationHandler _createInvitationHandler;
  final AcceptInvitationHandler _acceptInvitationHandler;
  final ReadPendingInvitationsHandler _readPendingHandler;
  final RevokeInvitationHandler _revokeHandler;

  @override
  Future<CreateInvitationResult> createInvitation({
    required String spaceId,
    required String email,
    required String role,
  }) async {
    try {
      final data = await _createInvitationHandler({
        'spaceId': spaceId,
        'email': email,
        'role': role,
      });
      if (data is! Map<Object?, Object?>) {
        return const CreateInvitationFailure(InvitationFailureCode.invalidData);
      }
      final invitationId = data['invitationId'];
      if (invitationId is! String || invitationId.isEmpty) {
        return const CreateInvitationFailure(InvitationFailureCode.invalidData);
      }
      return CreateInvitationSuccess(invitationId: invitationId);
    } on FirebaseFunctionsException catch (error) {
      return CreateInvitationFailure(switch (error.code) {
        'invalid-argument' => InvitationFailureCode.invalidInput,
        'already-exists' => InvitationFailureCode.alreadyPending,
        'unauthenticated' => InvitationFailureCode.unauthenticated,
        'permission-denied' => InvitationFailureCode.permissionDenied,
        'unavailable' ||
        'deadline-exceeded' => InvitationFailureCode.unavailable,
        _ => InvitationFailureCode.unknown,
      });
    } on Object {
      return const CreateInvitationFailure(InvitationFailureCode.unknown);
    }
  }

  @override
  Future<PendingInvitationsResult> fetchPendingInvitations({
    required String spaceId,
  }) async {
    try {
      final documents = await _readPendingHandler(spaceId);
      final invitations = <FamilyInvitation>[];
      for (final document in documents) {
        final invitation = _invitationFrom(document);
        if (invitation == null) {
          return const PendingInvitationsFailed(
            InvitationFailureCode.invalidData,
          );
        }
        invitations.add(invitation);
      }
      invitations.sort((a, b) {
        final aTime = a.createdAt;
        final bTime = b.createdAt;
        if (aTime == null && bTime == null) {
          return 0;
        }
        if (aTime == null) {
          return 1;
        }
        if (bTime == null) {
          return -1;
        }
        return bTime.compareTo(aTime);
      });
      return PendingInvitationsLoaded(invitations);
    } on FirebaseException catch (error) {
      return PendingInvitationsFailed(_firestoreFailureCode(error.code));
    } on Object {
      return const PendingInvitationsFailed(InvitationFailureCode.unknown);
    }
  }

  @override
  Future<RevokeInvitationResult> revokeInvitation({
    required String spaceId,
    required String invitationId,
  }) async {
    try {
      await _revokeHandler(spaceId, invitationId);
      return const RevokeInvitationSuccess();
    } on FirebaseException catch (error) {
      return RevokeInvitationFailure(_firestoreFailureCode(error.code));
    } on Object {
      return const RevokeInvitationFailure(InvitationFailureCode.unknown);
    }
  }

  @override
  Future<AcceptInvitationResult> acceptInvitation({
    required String invitationId,
    required String token,
  }) async {
    try {
      final data = await _acceptInvitationHandler({
        'invitationId': invitationId,
        'token': token,
      });
      if (data is! Map<Object?, Object?>) {
        return const AcceptInvitationFailure(InvitationFailureCode.invalidData);
      }
      final spaceId = data['spaceId'];
      if (spaceId is! String || spaceId.isEmpty) {
        return const AcceptInvitationFailure(InvitationFailureCode.invalidData);
      }
      return AcceptInvitationSuccess(spaceId: spaceId);
    } on FirebaseFunctionsException catch (error) {
      return AcceptInvitationFailure(switch (error.code) {
        'invalid-argument' => InvitationFailureCode.invalidInput,
        'not-found' ||
        'failed-precondition' => InvitationFailureCode.invalidInvitation,
        'permission-denied' => InvitationFailureCode.wrongAccount,
        'unauthenticated' => InvitationFailureCode.unauthenticated,
        'unavailable' ||
        'deadline-exceeded' => InvitationFailureCode.unavailable,
        _ => InvitationFailureCode.unknown,
      });
    } on Object {
      return const AcceptInvitationFailure(InvitationFailureCode.unknown);
    }
  }

  FamilyInvitation? _invitationFrom(InvitationDocument document) {
    final email = document.data['email'];
    final role = document.data['role'];
    final status = document.data['status'];
    if (email is! String ||
        email.trim().isEmpty ||
        role is! String ||
        role.trim().isEmpty ||
        status is! String) {
      return null;
    }
    return FamilyInvitation(
      id: document.id,
      email: email.trim(),
      role: role.trim(),
      status: _statusFrom(status),
      expiresAt: _dateTimeFrom(document.data['expiresAt']),
      createdAt: _dateTimeFrom(document.data['createdAt']),
    );
  }

  InvitationStatus _statusFrom(String value) {
    return switch (value) {
      'pending' => InvitationStatus.pending,
      'accepted' => InvitationStatus.accepted,
      'expired' => InvitationStatus.expired,
      'revoked' => InvitationStatus.revoked,
      _ => InvitationStatus.unknown,
    };
  }

  DateTime? _dateTimeFrom(Object? value) {
    if (value is Timestamp) {
      return value.toDate().toUtc();
    }
    if (value is DateTime) {
      return value.toUtc();
    }
    return null;
  }

  InvitationFailureCode _firestoreFailureCode(String code) {
    return switch (code) {
      'permission-denied' => InvitationFailureCode.permissionDenied,
      'unavailable' || 'deadline-exceeded' => InvitationFailureCode.unavailable,
      'not-found' => InvitationFailureCode.invalidInvitation,
      _ => InvitationFailureCode.unknown,
    };
  }
}
