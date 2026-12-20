import 'package:app_medicament/core/config/app_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Initializes Supabase as a pure consumer of Clerk session tokens.
/// Never uses Supabase Auth (no `supabase.auth.*` calls).
Future<void> initializeSupabase({
  required AppConfig config,
  required Future<String?> Function() accessToken,
}) async {
  if (!config.hasSupabaseConfig) {
    throw StateError('Missing Supabase configuration.');
  }
  await Supabase.initialize(
    url: config.supabaseUrl,
    publishableKey: config.supabasePublishableKey,
    accessToken: accessToken,
  );
}
