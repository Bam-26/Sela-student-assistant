import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/providers.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The database opens lazily through `databaseProvider` on first query
  // (settings load right away). Notifications: a later increment.
  final firebaseReady = await _initFirebase();
  runApp(
    ProviderScope(
      overrides: [firebaseReadyProvider.overrideWithValue(firebaseReady)],
      child: const SelaApp(),
    ),
  );
}

/// Firebase is configured by the user later (`flutterfire configure`);
/// until then the placeholder options throw and AI stays off.
Future<bool> _initFirebase() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return true;
  } on Object catch (e) {
    debugPrint('Firebase not configured, AI disabled: $e');
    return false;
  }
}
