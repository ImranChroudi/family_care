import 'package:app_medicament/features/care_space/data/firebase_care_space_repository.dart';
import 'package:app_medicament/features/care_space/domain/entities/care_recipient.dart';
import 'package:app_medicament/features/care_space/domain/repositories/care_space_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeFunctionsException extends FirebaseFunctionsException {
  _FakeFunctionsException(String code)
    : super(message: 'Fictional callable failure', code: code);
}

Future<List<RecipientDocument>> _noRecipients(String spaceId) async => [];

void main() {
  group('createFamilySpace', () {
    test('sends the four fields and returns the created ids', () async {
      Map<String, Object?>? receivedPayload;
      final repository = FirebaseCareSpaceRepository.withHandlers((
        payload,
      ) async {
        receivedPayload = payload;
        return {'spaceId': 'space-1', 'recipientId': 'recipient-1'};
      }, _noRecipients);

      final result = await repository.createFamilySpace(
        spaceName: 'Family of Youssef',
        recipientName: 'Youssef Bennani',
        relationshipLabel: 'Dad',
        fullName: 'Sara Bennani',
      );

      expect(receivedPayload, {
        'spaceName': 'Family of Youssef',
        'recipientName': 'Youssef Bennani',
        'relationshipLabel': 'Dad',
        'fullName': 'Sara Bennani',
      });
      expect(
        result,
        isA<CreateFamilySpaceSuccess>()
            .having((success) => success.spaceId, 'spaceId', 'space-1')
            .having(
              (success) => success.recipientId,
              'recipientId',
              'recipient-1',
            ),
      );
    });

    test('maps callable errors to friendly failure codes', () async {
      const expectedCodes = {
        'invalid-argument': CareSpaceFailureCode.invalidInput,
        'unauthenticated': CareSpaceFailureCode.unauthenticated,
        'failed-precondition': CareSpaceFailureCode.alreadyHasSpace,
        'permission-denied': CareSpaceFailureCode.permissionDenied,
        'unavailable': CareSpaceFailureCode.unavailable,
        'deadline-exceeded': CareSpaceFailureCode.unavailable,
        'internal': CareSpaceFailureCode.unknown,
      };

      for (final entry in expectedCodes.entries) {
        final repository = FirebaseCareSpaceRepository.withHandlers(
          (payload) async => throw _FakeFunctionsException(entry.key),
          _noRecipients,
        );

        final result = await repository.createFamilySpace(
          spaceName: 'Family of Youssef',
          recipientName: 'Youssef Bennani',
          relationshipLabel: 'Dad',
          fullName: 'Sara Bennani',
        );

        expect(
          result,
          isA<CreateFamilySpaceFailure>().having(
            (failure) => failure.code,
            'code',
            entry.value,
          ),
          reason: 'callable code ${entry.key}',
        );
      }
    });

    test('fails on malformed responses and unexpected errors', () async {
      final malformed = FirebaseCareSpaceRepository.withHandlers(
        (payload) async => {'spaceId': 'space-1'},
        _noRecipients,
      );
      final unexpected = FirebaseCareSpaceRepository.withHandlers(
        (payload) async => throw StateError('unexpected'),
        _noRecipients,
      );

      final malformedResult = await malformed.createFamilySpace(
        spaceName: 'Family of Youssef',
        recipientName: 'Youssef Bennani',
        relationshipLabel: 'Dad',
        fullName: 'Sara Bennani',
      );
      final unexpectedResult = await unexpected.createFamilySpace(
        spaceName: 'Family of Youssef',
        recipientName: 'Youssef Bennani',
        relationshipLabel: 'Dad',
        fullName: 'Sara Bennani',
      );

      expect(
        malformedResult,
        isA<CreateFamilySpaceFailure>().having(
          (failure) => failure.code,
          'code',
          CareSpaceFailureCode.invalidData,
        ),
      );
      expect(
        unexpectedResult,
        isA<CreateFamilySpaceFailure>().having(
          (failure) => failure.code,
          'code',
          CareSpaceFailureCode.unknown,
        ),
      );
    });
  });

  group('fetchPrimaryRecipient', () {
    test('returns the recipient with the current user relationship', () async {
      String? requestedSpaceId;
      final repository = FirebaseCareSpaceRepository.withHandlers(
        (payload) async => null,
        (spaceId) async {
          requestedSpaceId = spaceId;
          return [
            (
              id: 'recipient-1',
              data: <String, Object?>{
                'fullName': '  Youssef Bennani  ',
                'relationships': <String, Object?>{
                  'user-1': 'Dad',
                  'user-2': 'Parent',
                },
              },
            ),
          ];
        },
      );

      final result = await repository.fetchPrimaryRecipient(
        spaceId: 'space-1',
        uid: 'user-1',
      );

      expect(requestedSpaceId, 'space-1');
      expect(
        result,
        isA<RecipientLoaded>().having(
          (loaded) => loaded.recipient,
          'recipient',
          const CareRecipient(
            id: 'recipient-1',
            fullName: 'Youssef Bennani',
            relationshipLabel: 'Dad',
          ),
        ),
      );
    });

    test(
      'falls back to another relationship label when own uid is absent',
      () async {
        final repository = FirebaseCareSpaceRepository.withHandlers(
          (payload) async => null,
          (spaceId) async => [
            (
              id: 'recipient-1',
              data: <String, Object?>{
                'fullName': 'Youssef Bennani',
                'relationships': <String, Object?>{
                  'user-1': 'Dad',
                  'space-owner': 'Parent',
                },
              },
            ),
          ],
        );

        final result = await repository.fetchPrimaryRecipient(
          spaceId: 'space-1',
          uid: 'user-missing',
        );

        expect(
          result,
          isA<RecipientLoaded>().having(
            (loaded) => loaded.recipient?.relationshipLabel,
            'relationshipLabel',
            'Dad',
          ),
        );
      },
    );

    test('returns no recipient when the collection is empty', () async {
      final repository = FirebaseCareSpaceRepository.withHandlers(
        (payload) async => null,
        (spaceId) async => [],
      );

      final result = await repository.fetchPrimaryRecipient(
        spaceId: 'space-1',
        uid: 'user-1',
      );

      expect(
        result,
        isA<RecipientLoaded>().having(
          (loaded) => loaded.recipient,
          'recipient',
          isNull,
        ),
      );
    });

    test('fails on malformed recipient data', () async {
      final repository = FirebaseCareSpaceRepository.withHandlers(
        (payload) async => null,
        (spaceId) async => [
          (id: 'recipient-1', data: <String, Object?>{'fullName': 42}),
        ],
      );

      final result = await repository.fetchPrimaryRecipient(
        spaceId: 'space-1',
        uid: 'user-1',
      );

      expect(
        result,
        isA<RecipientFailed>().having(
          (failed) => failed.code,
          'code',
          CareSpaceFailureCode.invalidData,
        ),
      );
    });

    test('maps Firestore failures to non-throwing results', () async {
      final repository = FirebaseCareSpaceRepository.withHandlers(
        (payload) async => null,
        (spaceId) async => throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
        ),
      );

      final result = await repository.fetchPrimaryRecipient(
        spaceId: 'space-1',
        uid: 'user-1',
      );

      expect(
        result,
        isA<RecipientFailed>().having(
          (failed) => failed.code,
          'code',
          CareSpaceFailureCode.permissionDenied,
        ),
      );
    });
  });
}
