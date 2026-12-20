import 'package:app_medicament/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Overridden at app startup with the real Clerk implementation, and in tests
/// with a fake repository.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  throw UnimplementedError('authRepositoryProvider must be overridden.');
});
