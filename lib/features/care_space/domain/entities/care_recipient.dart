import 'package:freezed_annotation/freezed_annotation.dart';

part 'care_recipient.freezed.dart';

/// The primary care recipient shown in the family space.
@freezed
abstract class CareRecipient with _$CareRecipient {
  const factory CareRecipient({
    required String id,
    required String fullName,
    required String relationshipLabel,
  }) = _CareRecipient;
}
