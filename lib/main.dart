import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Database, Firebase and notifications are initialised in later increments.
  runApp(const ProviderScope(child: SelaApp()));
}
