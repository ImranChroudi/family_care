import 'package:app_medicament/core/time/recipient_time.dart';
import 'package:app_medicament/features/care_space/domain/entities/care_recipient.dart';
import 'package:app_medicament/features/care_space/domain/repositories/care_space_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

typedef RecipientDocument = ({String id, Map<String, Object?> data});

/// Calls `createFamilySpace` and reads `spaces/{spaceId}/recipients` through
/// the Firebase SDKs. The rest of the app sees only typed repository results.
class FirebaseCareSpaceRepository implements CareSpaceRepository {
  FirebaseCareSpaceRepository(
    FirebaseFunctions functions,
    FirebaseFirestore firestore,
  ) : _createFamilySpace = ((payload) async {
        final result = await functions
            .httpsCallable('createFamilySpace')
            .call<Object?>(payload);
        return result.data;
      }),
      _readRecipients = ((spaceId) async {
        final snapshot = await firestore
            .collection('spaces')
            .doc(spaceId)
            .collection('recipients')
            .limit(1)
            .get();
        return [
          for (final document in snapshot.docs)
            (id: document.id, data: document.data()),
        ];
      });

  FirebaseCareSpaceRepository.withHandlers(
    this._createFamilySpace,
    this._readRecipients,
  );

  final Future<Object?> Function(Map<String, Object?> payload)
  _createFamilySpace;
  final Future<List<RecipientDocument>> Function(String spaceId)
  _readRecipients;

  @override
  Future<CreateFamilySpaceResult> createFamilySpace({
    required String spaceName,
    required String recipientName,
    required String relationshipLabel,
    required String fullName,
  }) async {
    try {
      final data = await _createFamilySpace({
        'spaceName': spaceName,
        'recipientName': recipientName,
        'relationshipLabel': relationshipLabel,
        'fullName': fullName,
      });
      if (data is! Map<Object?, Object?>) {
        return const CreateFamilySpaceFailure(CareSpaceFailureCode.invalidData);
      }

      final spaceId = data['spaceId'];
      final recipientId = data['recipientId'];
      if (spaceId is! String ||
          spaceId.isEmpty ||
          recipientId is! String ||
          recipientId.isEmpty) {
        return const CreateFamilySpaceFailure(CareSpaceFailureCode.invalidData);
      }

      return CreateFamilySpaceSuccess(
        spaceId: spaceId,
        recipientId: recipientId,
      );
    } on FirebaseFunctionsException catch (error) {
      return CreateFamilySpaceFailure(switch (error.code) {
        'invalid-argument' => CareSpaceFailureCode.invalidInput,
        'unauthenticated' => CareSpaceFailureCode.unauthenticated,
        'failed-precondition' => CareSpaceFailureCode.alreadyHasSpace,
        'permission-denied' => CareSpaceFailureCode.permissionDenied,
        'unavailable' ||
        'deadline-exceeded' => CareSpaceFailureCode.unavailable,
        _ => CareSpaceFailureCode.unknown,
      });
    } on Object {
      return const CreateFamilySpaceFailure(CareSpaceFailureCode.unknown);
    }
  }

  @override
  Future<RecipientResult> fetchPrimaryRecipient({
    required String spaceId,
    required String uid,
  }) async {
    try {
      final documents = await _readRecipients(spaceId);
      if (documents.isEmpty) {
        return const RecipientLoaded(null);
      }

      final document = documents.first;
      final fullName = document.data['fullName'];
      if (fullName is! String || fullName.trim().isEmpty) {
        return const RecipientFailed(CareSpaceFailureCode.invalidData);
      }

      final storedTimeZone = document.data['timeZone'];
      final timeZone =
          storedTimeZone is String && storedTimeZone.trim().isNotEmpty
          ? storedTimeZone.trim()
          : defaultRecipientTimeZone;
      return RecipientLoaded(
        CareRecipient(
          id: document.id,
          fullName: fullName.trim(),
          relationshipLabel: _relationshipFor(
            document.data['relationships'],
            uid,
          ),
          timeZone: timeZone,
        ),
      );
    } on FirebaseException catch (error) {
      final code = switch (error.code) {
        'permission-denied' => CareSpaceFailureCode.permissionDenied,
        'unavailable' ||
        'deadline-exceeded' => CareSpaceFailureCode.unavailable,
        _ => CareSpaceFailureCode.unknown,
      };
      return RecipientFailed(code);
    } on Object {
      return const RecipientFailed(CareSpaceFailureCode.unknown);
    }
  }

  String _relationshipFor(Object? relationships, String uid) {
    if (relationships is! Map<Object?, Object?>) {
      return '';
    }
    final ownLabel = relationships[uid];
    if (ownLabel is String && ownLabel.trim().isNotEmpty) {
      return ownLabel.trim();
    }
    for (final value in relationships.values) {
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return '';
  }
}
