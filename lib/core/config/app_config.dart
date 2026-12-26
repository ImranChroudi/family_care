import 'package:flutter/foundation.dart';

/// Build-time configuration read from `--dart-define`.
/// Only publishable configuration is allowed in the app; secrets never belong
/// here.
class AppConfig {
  const AppConfig({
    this.useFirebaseEmulators = const bool.fromEnvironment(
      'USE_FIREBASE_EMULATORS',
    ),
    this.emulatorHost = const String.fromEnvironment('FIREBASE_EMULATOR_HOST'),
    this.firebaseProjectId = const String.fromEnvironment(
      'FIREBASE_PROJECT_ID',
      defaultValue: defaultProjectId,
    ),
    this.firebaseStorageBucket = const String.fromEnvironment(
      'FIREBASE_STORAGE_BUCKET',
      defaultValue: defaultStorageBucket,
    ),
  });

  static const String defaultProjectId = 'demo-familycare';
  static const String defaultStorageBucket =
      'demo-familycare.firebasestorage.app';

  static const int authEmulatorPort = 9099;
  static const int firestoreEmulatorPort = 8080;
  static const int functionsEmulatorPort = 5001;
  static const int storageEmulatorPort = 9199;
  static const int emulatorUiPort = 4000;

  final bool useFirebaseEmulators;
  final String emulatorHost;
  final String firebaseProjectId;
  final String firebaseStorageBucket;

  bool get isDemoProject => firebaseProjectId.trim().startsWith('demo-');

  /// True when the local emulator configuration is complete and safe to use.
  bool get hasCompleteEmulatorConfig =>
      useFirebaseEmulators &&
      isDemoProject &&
      firebaseStorageBucket.trim().isNotEmpty;

  /// Release builds must never connect to emulators, even if the build flag is
  /// accidentally passed.
  bool canUseEmulatorsIn({required bool isReleaseMode}) =>
      !isReleaseMode && hasCompleteEmulatorConfig;

  /// Resolves the host the app uses to reach the emulators.
  ///
  /// An explicit [emulatorHost] wins (for example a real phone using the Mac's
  /// LAN IP). Otherwise the Android emulator uses its host loopback alias and
  /// all other targets use localhost.
  String resolveEmulatorHost({
    required bool isWeb,
    required TargetPlatform platform,
  }) {
    final explicitHost = emulatorHost.trim();
    if (explicitHost.isNotEmpty) {
      return explicitHost;
    }
    if (!isWeb && platform == TargetPlatform.android) {
      return '10.0.2.2';
    }
    return '127.0.0.1';
  }

  static const AppConfig fromEnvironment = AppConfig();
}
