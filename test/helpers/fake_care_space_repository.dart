import 'dart:async';

import 'package:app_medicament/features/care_space/domain/entities/care_recipient.dart';
import 'package:app_medicament/features/care_space/domain/repositories/care_space_repository.dart';

class FakeCareSpaceRepository implements CareSpaceRepository {
  FakeCareSpaceRepository({this.recipient});

  CareRecipient? recipient;
  CreateFamilySpaceResult createResult = const CreateFamilySpaceSuccess(
    spaceId: 'test-space',
    recipientId: 'test-recipient',
  );
  CareSpaceFailureCode? createFailureCode;
  CareSpaceFailureCode? recipientFailureCode;
  Completer<void>? createPending;
  Completer<void>? recipientPending;

  int createCalls = 0;
  int recipientCalls = 0;
  String? lastSpaceName;
  String? lastRecipientName;
  String? lastRelationshipLabel;
  String? lastFullName;
  String? lastSpaceId;
  String? lastUid;

  @override
  Future<CreateFamilySpaceResult> createFamilySpace({
    required String spaceName,
    required String recipientName,
    required String relationshipLabel,
    required String fullName,
  }) async {
    createCalls++;
    lastSpaceName = spaceName;
    lastRecipientName = recipientName;
    lastRelationshipLabel = relationshipLabel;
    lastFullName = fullName;
    final pending = createPending;
    if (pending != null) {
      await pending.future;
    }
    final failure = createFailureCode;
    if (failure != null) {
      return CreateFamilySpaceFailure(failure);
    }
    return createResult;
  }

  @override
  Future<RecipientResult> fetchPrimaryRecipient({
    required String spaceId,
    required String uid,
  }) async {
    recipientCalls++;
    lastSpaceId = spaceId;
    lastUid = uid;
    final pending = recipientPending;
    if (pending != null) {
      await pending.future;
    }
    final failure = recipientFailureCode;
    if (failure != null) {
      return RecipientFailed(failure);
    }
    return RecipientLoaded(recipient);
  }
}
