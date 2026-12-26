import 'package:freezed_annotation/freezed_annotation.dart';

part 'space_membership.freezed.dart';

/// Family space role from the `users/{uid}/spaces/{spaceId}` mirror.
enum SpaceRole {
  admin,
  caregiver,
  careRecipient,
  unknown;

  static SpaceRole fromWireValue(Object? value) => switch (value) {
    'admin' => SpaceRole.admin,
    'caregiver' => SpaceRole.caregiver,
    'care_recipient' => SpaceRole.careRecipient,
    _ => SpaceRole.unknown,
  };
}

/// The signed-in user's mirrored membership in their family space.
@freezed
abstract class SpaceMembership with _$SpaceMembership {
  const factory SpaceMembership({
    required String spaceId,
    required String spaceName,
    required SpaceRole role,
  }) = _SpaceMembership;
}
