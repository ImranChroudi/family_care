import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_user.freezed.dart';

/// Signed-in user details exposed to the rest of the app.
@freezed
abstract class AuthUser with _$AuthUser {
  const factory AuthUser({
    required String uid,
    required String email,
    required String fullName,
    required bool emailVerified,
  }) = _AuthUser;
}
