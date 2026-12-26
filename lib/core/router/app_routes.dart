abstract final class AppRoutes {
  /// Root gate shown while the session is being restored.
  static const String root = '/';

  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String recipientSetup = '/setup/recipient';
  static const String inviteSetup = '/setup/invite';
  static const String acceptInvitation = '/accept-invitation';
  static const String dadsView = '/dads-view';

  /// Builds [route] with an optional internal continuation path.
  static String withFrom(String route, String? from) {
    final value = from?.trim();
    if (value == null || value.isEmpty) {
      return route;
    }
    return Uri(path: route, queryParameters: {'from': value}).toString();
  }

  /// Debug-only temporary route for the Task 3a emulator check.
  static const String emulatorCheck = '/debug/emulator-check';
}
