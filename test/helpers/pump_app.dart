import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/app.dart';
import 'package:sela/core/clock.dart';
import 'package:sela/core/l10n/app_localizations.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/core/router.dart';

import 'fake_clock.dart';
import 'fake_data.dart';

/// Pumps the full app with a fake clock, in-memory repositories ([data])
/// and a fresh router. The real database is never opened.
Future<void> pumpSelaApp(
  WidgetTester tester, {
  Clock? clock,
  FakeData? data,
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...(data ?? FakeData()).overrides,
        databaseProvider.overrideWith(
          (ref) => throw StateError('Tests must use fake repositories'),
        ),
        clockProvider.overrideWithValue(
          clock ?? FakeClock(DateTime(2026, 10, 19, 9)),
        ),
        routerProvider.overrideWith((ref) {
          final router = createRouter();
          ref.onDispose(router.dispose);
          return router;
        }),
      ],
      child: SelaApp(locale: locale),
    ),
  );
  await tester.pump();
}

/// Wraps [child] in a MaterialApp with Sela's localizations.
Widget localizedTestApp(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: child),
  );
}
