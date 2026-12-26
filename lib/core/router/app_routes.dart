abstract final class AppRoutes {
  /// Root gate shown while the session is being restored.
  static const String root = '/';

  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String recipientSetup = '/setup/recipient';
  static const String inviteSetup = '/setup/invite';
  static const String dadsView = '/dads-view';

  /// Debug-only temporary route for the Task 3a emulator check.
  static const String emulatorCheck = '/debug/emulator-check';
}
