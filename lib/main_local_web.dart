import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'main.dart' show MyApp;

// Browser-only local entry point. Native platforms retain the team's existing
// Google Services setup; this entry point must never initialize that setup.
Future<void> main() async {
  if (!kIsWeb) {
    throw UnsupportedError('Run main_local_web.dart with -d chrome.');
  }
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'demo-api-key',
      appId: '1:1234567890:web:1234567890abcdef',
      messagingSenderId: '1234567890',
      projectId: 'demo-clinicflow-local',
      authDomain: 'demo-clinicflow-local.firebaseapp.com',
    ),
  );
  await FirebaseAuth.instance.useAuthEmulator('127.0.0.1', 9099);
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: false,
  );
  FirebaseFirestore.instance.useFirestoreEmulator('127.0.0.1', 8080);
  runApp(const MyApp());
}
