import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // The database opens lazily through `databaseProvider` on first query
  // (settings load right away). Firebase and notifications: later increments.
  runApp(const ProviderScope(child: SelaApp()));
}
