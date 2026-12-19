/// Build-time configuration read from `--dart-define`.
/// Only publishable keys are allowed in the app; secrets never belong here.
class AppConfig {
  const AppConfig({
    this.supabaseUrl = const String.fromEnvironment('SUPABASE_URL'),
    this.supabasePublishableKey = const String.fromEnvironment(
      'SUPABASE_PUBLISHABLE_KEY',
    ),
    this.clerkPublishableKey = const String.fromEnvironment(
      'CLERK_PUBLISHABLE_KEY',
    ),
  });

  final String supabaseUrl;
  final String supabasePublishableKey;
  final String clerkPublishableKey;

  bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;

  bool get hasClerkConfig => clerkPublishableKey.isNotEmpty;

  static const AppConfig fromEnvironment = AppConfig();
}
