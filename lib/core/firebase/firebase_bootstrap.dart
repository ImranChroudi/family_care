import 'package:app_medicament/core/config/app_config.dart';
import 'package:app_medicament/core/firebase/firebase_services.dart';
import 'package:app_medicament/core/firebase/firebase_startup_result.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

/// Initializes Firebase and connects the local emulators in debug builds only.
class FirebaseBootstrap {
  const FirebaseBootstrap._();

  static Future<FirebaseStartupResult> initialize(
    AppConfig config, {
    bool isReleaseMode = kReleaseMode,
  }) async {
    if (!config.canUseEmulatorsIn(isReleaseMode: isReleaseMode)) {
      return const FirebaseStartupFailure(
        FirebaseStartupFailureKind.notConfigured,
      );
    }

    try {
      // Keep the default app name so FlutterFire plugins that resolve the
      // default app internally work with the emulator-only configuration.
      final app = await Firebase.initializeApp(
        name: defaultFirebaseAppName,
        demoProjectId: config.firebaseProjectId.trim(),
      );
      final host = config.resolveEmulatorHost(
        isWeb: kIsWeb,
        platform: defaultTargetPlatform,
      );

      final auth = FirebaseAuth.instanceFor(app: app);
      await auth.useAuthEmulator(
        host,
        AppConfig.authEmulatorPort,
        automaticHostMapping: false,
      );

      final firestore = FirebaseFirestore.instanceFor(app: app);
      firestore.useFirestoreEmulator(
        host,
        AppConfig.firestoreEmulatorPort,
        automaticHostMapping: false,
      );

      final functions = FirebaseFunctions.instanceFor(app: app);
      functions.useFunctionsEmulator(
        host,
        AppConfig.functionsEmulatorPort,
        automaticHostMapping: false,
      );

      final storage = FirebaseStorage.instanceFor(
        app: app,
        bucket: config.firebaseStorageBucket.trim(),
      );
      await storage.useStorageEmulator(
        host,
        AppConfig.storageEmulatorPort,
        automaticHostMapping: false,
      );

      FirebaseServices.current = FirebaseServices(
        app: app,
        auth: auth,
        firestore: firestore,
        functions: functions,
        storage: storage,
      );
      return const FirebaseStartupReady();
    } on Object catch (error) {
      if (kDebugMode) {
        debugPrint('Firebase initialization failed: $error');
      }
      return const FirebaseStartupFailure(
        FirebaseStartupFailureKind.initializationFailed,
      );
    }
  }
}
