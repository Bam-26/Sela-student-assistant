import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/app.dart';
import 'package:sela/core/ai_providers.dart';
import 'package:sela/core/clock.dart';
import 'package:sela/core/l10n/app_localizations.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/core/router.dart';
import 'package:sela/data/services/ai_http.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/features/inspiration/providers.dart';

import 'fake_clock.dart';
import 'fake_data.dart';
import 'fake_inspiration.dart';
import 'fake_services.dart';

/// Pumps the full app with a fake clock, in-memory repositories ([data])
/// and a fresh (onboarding-gated) router. The real database is never
/// opened. Without [data], onboarding counts as done.
Future<void> pumpSelaApp(
  WidgetTester tester, {
  Clock? clock,
  FakeData? data,
  Locale locale = const Locale('en'),
  List<Override> overrides = const [],
  FakeNotificationScheduler? notifications,
  FakeBackupFileService? backupFiles,
  FakeAiKeyStore? aiKeys,
  AiTransport? aiTransport,
  FakeVoiceInput? voice,
  FakeAudioRecorder? recorder,
  AiUpload? aiUpload,
  AiGet? aiGet,
}) async {
  var n = 0;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...(data ?? FakeData(settings: const AppSettings(onboardingDone: true)))
            .overrides,
        idGeneratorProvider.overrideWithValue(() => 'id-${n++}'),
        aiKeyStoreProvider.overrideWithValue(aiKeys ?? FakeAiKeyStore()),
        phoneVoiceProvider.overrideWithValue(voice ?? FakeVoiceInput()),
        audioRecorderProvider.overrideWithValue(
          recorder ?? FakeAudioRecorder(),
        ),
        aiUploadProvider.overrideWithValue(
          aiUpload ??
              (_, _, _, _) => throw StateError('Tests must fake AI uploads'),
        ),
        aiGetProvider.overrideWithValue(
          aiGet ?? (_, _) => throw StateError('Tests must fake AI gets'),
        ),
        // Tests never reach a real AI: pass [aiTransport] to answer.
        aiTransportProvider.overrideWithValue(
          aiTransport ??
              (_, _, _) => throw StateError('Tests must fake the AI transport'),
        ),
        notificationSchedulerProvider.overrideWithValue(
          notifications ?? FakeNotificationScheduler(),
        ),
        backupFileServiceProvider.overrideWithValue(
          backupFiles ?? FakeBackupFileService(),
        ),
        appVersionProvider.overrideWithValue(const AsyncData('0.1.0 (1)')),
        inspirationSourceProvider.overrideWithValue(FakeInspirationSource()),
        inspirationStoreProvider.overrideWithValue(FakeInspirationStore()),
        ...overrides,
        databaseProvider.overrideWith(
          (ref) => throw StateError('Tests must use fake repositories'),
        ),
        clockProvider.overrideWithValue(
          clock ?? FakeClock(DateTime(2026, 10, 19, 9)),
        ),
        routerProvider.overrideWith(buildAppRouter),
      ],
      child: SelaApp(locale: locale),
    ),
  );
  // Settings load → the onboarding gate redirects away from the splash.
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

/// Opens the Today menu from any bottom-navigation branch.
Future<void> openTodayMenu(WidgetTester tester) async {
  await tester.tap(find.byType(NavigationDestination).first);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.tap(find.byKey(const ValueKey('todayMenu')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

/// Opens a secondary page through the Today mascot menu.
Future<void> openSecondaryPage(WidgetTester tester, String label) async {
  await openTodayMenu(tester);
  await tester.tap(find.text(label));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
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
