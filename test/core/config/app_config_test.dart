import 'package:app_medicament/core/config/app_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppConfig', () {
    test('defaults target the local demo project with emulators off', () {
      const config = AppConfig();

      expect(config.useFirebaseEmulators, isFalse);
      expect(config.firebaseProjectId, AppConfig.defaultProjectId);
      expect(config.firebaseStorageBucket, AppConfig.defaultStorageBucket);
      expect(config.isDemoProject, isTrue);
      expect(config.hasCompleteEmulatorConfig, isFalse);
    });

    test(
      'complete emulator config requires the flag, demo project, bucket',
      () {
        const valid = AppConfig(
          useFirebaseEmulators: true,
          firebaseStorageBucket: 'demo-familycare.firebasestorage.app',
        );
        const missingFlag = AppConfig(
          useFirebaseEmulators: false,
          firebaseStorageBucket: 'demo-familycare.firebasestorage.app',
        );
        const realProject = AppConfig(
          useFirebaseEmulators: true,
          firebaseProjectId: 'familycare-prod',
          firebaseStorageBucket: 'familycare-prod.firebasestorage.app',
        );
        const missingBucket = AppConfig(
          useFirebaseEmulators: true,
          firebaseStorageBucket: '',
        );

        expect(valid.hasCompleteEmulatorConfig, isTrue);
        expect(missingFlag.hasCompleteEmulatorConfig, isFalse);
        expect(realProject.hasCompleteEmulatorConfig, isFalse);
        expect(missingBucket.hasCompleteEmulatorConfig, isFalse);
      },
    );

    test('release builds never accept emulator configuration', () {
      const emulatorConfig = AppConfig(useFirebaseEmulators: true);

      expect(emulatorConfig.canUseEmulatorsIn(isReleaseMode: false), isTrue);
      expect(emulatorConfig.canUseEmulatorsIn(isReleaseMode: true), isFalse);
    });

    test(
      'resolves emulator host per platform unless explicitly overridden',
      () {
        const config = AppConfig();
        const overridden = AppConfig(emulatorHost: '192.168.1.10');

        expect(
          config.resolveEmulatorHost(
            isWeb: false,
            platform: TargetPlatform.android,
          ),
          '10.0.2.2',
        );
        expect(
          config.resolveEmulatorHost(
            isWeb: true,
            platform: TargetPlatform.android,
          ),
          '127.0.0.1',
        );
        expect(
          config.resolveEmulatorHost(
            isWeb: false,
            platform: TargetPlatform.iOS,
          ),
          '127.0.0.1',
        );
        expect(
          overridden.resolveEmulatorHost(
            isWeb: false,
            platform: TargetPlatform.android,
          ),
          '192.168.1.10',
        );
        expect(
          overridden.resolveEmulatorHost(
            isWeb: false,
            platform: TargetPlatform.iOS,
          ),
          '192.168.1.10',
        );
      },
    );

    test('fromEnvironment is a const config with expected defaults', () {
      expect(AppConfig.fromEnvironment.useFirebaseEmulators, isFalse);
      expect(AppConfig.fromEnvironment.firebaseProjectId, 'demo-familycare');
      expect(AppConfig.fromEnvironment.emulatorHost, isEmpty);
    });
  });
}
