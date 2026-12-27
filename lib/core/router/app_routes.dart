abstract final class AppRoutes {
  /// Root gate shown while the session is being restored.
  static const String root = '/';

  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String recipientSetup = '/setup/recipient';
  static const String inviteSetup = '/setup/invite';
  static const String acceptInvitation = '/accept-invitation';
  static const String dadsView = '/dads-view';

  static const String medicationNew = '/medications/new';
  static const String medicationDetailsPattern = '/medications/:id';
  static const String medicationEditPattern = '/medications/:id/edit';

  static String medicationDetailsPath(String medicationId) =>
      '/medications/${Uri.encodeComponent(medicationId)}';

  static String medicationEditPath(String medicationId) =>
      '/medications/${Uri.encodeComponent(medicationId)}/edit';

  static const String appointmentNew = '/appointments/new';
  static const String appointmentDetailsPattern = '/appointments/:id';

  static String appointmentDetailsPath(String appointmentId) =>
      '/appointments/${Uri.encodeComponent(appointmentId)}';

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
