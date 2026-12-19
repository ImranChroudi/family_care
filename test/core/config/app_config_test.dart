import 'package:app_medicament/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppConfig', () {
    test('hasSupabaseConfig requires URL and publishable key', () {
      const config = AppConfig(
        supabaseUrl: 'http://127.0.0.1:54321',
        supabasePublishableKey: 'fake-publishable-key',
      );

      expect(config.hasSupabaseConfig, isTrue);
      expect(config.hasClerkConfig, isFalse);
    });

    test('hasClerkConfig requires the Clerk publishable key', () {
      const config = AppConfig(clerkPublishableKey: 'pk_test_fake');

      expect(config.hasClerkConfig, isTrue);
      expect(config.hasSupabaseConfig, isFalse);
    });

    test('empty values are reported as not configured', () {
      const config = AppConfig(
        supabaseUrl: '',
        supabasePublishableKey: '',
        clerkPublishableKey: '',
      );

      expect(config.hasSupabaseConfig, isFalse);
      expect(config.hasClerkConfig, isFalse);
    });

    test('fromEnvironment is a const config with string values', () {
      expect(AppConfig.fromEnvironment.supabaseUrl, isA<String>());
      expect(AppConfig.fromEnvironment.supabasePublishableKey, isA<String>());
      expect(AppConfig.fromEnvironment.clerkPublishableKey, isA<String>());
    });
  });
}
