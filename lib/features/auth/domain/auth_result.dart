import 'package:app_medicament/features/auth/domain/failures/auth_failure.dart';

/// Typed result returned by auth operations. Repositories never throw raw
/// backend exceptions into the presentation layer.
sealed class AuthResult<T> {
  const AuthResult();
}

final class AuthSuccess<T> extends AuthResult<T> {
  const AuthSuccess(this.value);

  final T value;
}

final class AuthFailureResult<T> extends AuthResult<T> {
  const AuthFailureResult(this.failure);

  final AuthFailure failure;
}
