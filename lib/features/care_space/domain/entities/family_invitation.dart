import 'package:freezed_annotation/freezed_annotation.dart';

part 'family_invitation.freezed.dart';

/// Wire status of an invitation document.
enum InvitationStatus { pending, accepted, expired, revoked, unknown }

/// A family invitation as shown to a space admin.
@freezed
abstract class FamilyInvitation with _$FamilyInvitation {
  const factory FamilyInvitation({
    required String id,
    required String email,
    required String role,
    required InvitationStatus status,
    DateTime? expiresAt,
    DateTime? createdAt,
  }) = _FamilyInvitation;
}
