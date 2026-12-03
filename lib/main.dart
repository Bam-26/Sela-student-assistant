import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // The database opens lazily through `databaseProvider` on first query
  // (settings load right away); notifications initialize on first use.
  LicenseRegistry.addLicense(_fontLicense);
  runApp(const ProviderScope(child: SelaApp()));
}

/// The bundled fonts' OFL texts, for the licenses page.
Stream<LicenseEntry> _fontLicense() async* {
  final barlow = await rootBundle.loadString('assets/fonts/OFL-Barlow.txt');
  yield LicenseEntryWithLineBreaks(['Barlow', 'Barlow Condensed'], barlow);
  final mono = await rootBundle.loadString('assets/fonts/OFL-DMMono.txt');
  yield LicenseEntryWithLineBreaks(['DM Mono'], mono);
}
