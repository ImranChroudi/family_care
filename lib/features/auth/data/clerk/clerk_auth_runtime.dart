import 'dart:async';

import 'package:app_medicament/features/auth/data/clerk/secure_clerk_persistor.dart';
import 'package:app_medicament/features/auth/domain/entities/auth_user.dart';
import 'package:clerk_auth/clerk_auth.dart' as clerk;
import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:flutter/widgets.dart' show Widget;

/// Owns Clerk's Flutter auth state for the lifetime of the app.
/// All `clerk_flutter` / `clerk_auth` types stay inside the data layer.
class ClerkAuthRuntime {
  ClerkAuthRuntime._(this._authState) : _lastUser = _mapUser(_authState.user) {
    _authState.addListener(_handleAuthStateChanged);
  }

  /// Creates and initializes Clerk before the widget tree is built so the
  /// Supabase `accessToken` callback can request a JWT without a BuildContext.
  static Future<ClerkAuthRuntime> initialize({
    required String publishableKey,
  }) async {
    final config = ClerkAuthConfig(
      publishableKey: publishableKey,
      persistor: SecureClerkPersistor(),
      // Email/password is the only v1 flow; passkeys/hardware keys are not used
      // and can fail on the iOS simulator.
      supportsHardwareSecurityKeys: false,
    );
    final authState = await ClerkAuthState.create(config: config);
    return ClerkAuthRuntime._(authState);
  }

  final ClerkAuthState _authState;
  final StreamController<AuthUser?> _userChanges =
      StreamController<AuthUser?>.broadcast();
  AuthUser? _lastUser;

  /// Exposed only for [ClerkAuthRoot]; not used outside the data layer.
  ClerkAuthState get authState => _authState;

  AuthUser? get currentUser => _mapUser(_authState.user);

  Stream<AuthUser?> get userChanges => _userChanges.stream;

  /// Builds the root Clerk control widget around the app.
  Widget buildAuthRoot({required Widget child}) {
    return ClerkAuth(authState: _authState, child: child);
  }

  /// Supplies the Clerk session JWT to Supabase for every request.
  /// Returns null when signed out so Supabase sends no Authorization header.
  Future<String?> accessToken() async {
    if (!_authState.isSignedIn) {
      return null;
    }
    try {
      final token = await _authState.sessionToken();
      return token.jwt;
    } on clerk.ClerkError catch (error) {
      if (error.code == clerk.ClerkErrorCode.noSessionTokenRetrieved) {
        return null;
      }
      rethrow;
    }
  }

  void _handleAuthStateChanged() {
    final user = currentUser;
    if (user == _lastUser) {
      return;
    }
    _lastUser = user;
    if (!_userChanges.isClosed) {
      _userChanges.add(user);
    }
  }

  static AuthUser? _mapUser(clerk.User? user) {
    if (user == null) {
      return null;
    }
    final name = user.name;
    return AuthUser(
      id: user.id,
      email: user.email,
      displayName: name.isEmpty ? null : name,
    );
  }

  Future<void> dispose() async {
    _authState.removeListener(_handleAuthStateChanged);
    _authState.terminate();
    await _userChanges.close();
  }
}
