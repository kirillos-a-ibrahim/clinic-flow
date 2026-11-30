import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';

class AppFirebase {
  static const useEmulators = bool.fromEnvironment('USE_FIREBASE_EMULATORS');
  static const demoProjectId = 'demo-clinicflow-local';
  static const emulatorHost = String.fromEnvironment(
    'FIREBASE_EMULATOR_HOST',
    defaultValue: '127.0.0.1',
  );

  static Future<void> initialize() async {
    if (!useEmulators) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      return;
    }
    if (!kDebugMode) {
      throw StateError(
        'Firebase emulators are supported only in debug builds.',
      );
    }
    // Native Google Services may already have initialized the production
    // default app. A named demo app isolates all test users and local caches.
    await Firebase.initializeApp(demoProjectId: demoProjectId);
    await auth.useAuthEmulator(emulatorHost, 9099, automaticHostMapping: false);
    firestore.settings = const Settings(persistenceEnabled: false);
    firestore.useFirestoreEmulator(
      emulatorHost,
      8080,
      automaticHostMapping: false,
    );
  }

  static FirebaseAuth get auth => useEmulators
      ? FirebaseAuth.instanceFor(app: Firebase.app(demoProjectId))
      : FirebaseAuth.instance;

  static FirebaseFirestore get firestore => useEmulators
      ? FirebaseFirestore.instanceFor(app: Firebase.app(demoProjectId))
      : FirebaseFirestore.instance;
}
