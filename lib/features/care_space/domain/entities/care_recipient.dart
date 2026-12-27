import 'package:app_medicament/core/time/recipient_time.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'care_recipient.freezed.dart';

/// The primary care recipient shown in the family space.
@freezed
abstract class CareRecipient with _$CareRecipient {
  const factory CareRecipient({
    required String id,
    required String fullName,
    required String relationshipLabel,
    @Default(defaultRecipientTimeZone) String timeZone,
  }) = _CareRecipient;
}
