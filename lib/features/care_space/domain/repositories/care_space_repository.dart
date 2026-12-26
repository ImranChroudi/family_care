import 'package:app_medicament/features/care_space/domain/entities/care_recipient.dart';

/// Result of creating the family space through the `createFamilySpace`
/// callable function.
sealed class CreateFamilySpaceResult {
  const CreateFamilySpaceResult();
}

final class CreateFamilySpaceSuccess extends CreateFamilySpaceResult {
  const CreateFamilySpaceSuccess({
    required this.spaceId,
    required this.recipientId,
  });

  final String spaceId;
  final String recipientId;
}

final class CreateFamilySpaceFailure extends CreateFamilySpaceResult {
  const CreateFamilySpaceFailure(this.code);

  final CareSpaceFailureCode code;
}

/// Result of reading the space's primary care recipient.
sealed class RecipientResult {
  const RecipientResult();
}

final class RecipientLoaded extends RecipientResult {
  const RecipientLoaded(this.recipient);

  /// Null when the space has no recipient document yet.
  final CareRecipient? recipient;
}

final class RecipientFailed extends RecipientResult {
  const RecipientFailed(this.code);

  final CareSpaceFailureCode code;
}

/// Friendly failure categories mapped from Firebase and callable errors.
enum CareSpaceFailureCode {
  alreadyHasSpace,
  invalidInput,
  unauthenticated,
  permissionDenied,
  unavailable,
  invalidData,
  unknown,
}

abstract interface class CareSpaceRepository {
  Future<CreateFamilySpaceResult> createFamilySpace({
    required String spaceName,
    required String recipientName,
    required String relationshipLabel,
    required String fullName,
  });

  Future<RecipientResult> fetchPrimaryRecipient({
    required String spaceId,
    required String uid,
  });
}
