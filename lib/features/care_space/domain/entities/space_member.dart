import 'package:app_medicament/features/care_space/domain/entities/space_membership.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'space_member.freezed.dart';

/// Membership status from docs/DATABASE.md.
enum MemberStatus {
  active,
  suspended,
  removed,
  unknown;

  static MemberStatus fromWireValue(Object? value) => switch (value) {
    'active' => MemberStatus.active,
    'suspended' => MemberStatus.suspended,
    'removed' => MemberStatus.removed,
    _ => MemberStatus.unknown,
  };

  String toWireValue() => switch (this) {
    MemberStatus.active => 'active',
    MemberStatus.suspended => 'suspended',
    MemberStatus.removed => 'removed',
    MemberStatus.unknown => 'removed',
  };
}

/// A member of the care space as shown to other active members.
@freezed
abstract class SpaceMember with _$SpaceMember {
  const factory SpaceMember({
    required String uid,
    required SpaceRole role,
    required MemberStatus status,
    required String displayName,
  }) = _SpaceMember;
}
