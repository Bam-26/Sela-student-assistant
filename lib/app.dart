import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/app_localizations.dart';
import 'core/providers.dart';
import 'core/router.dart';
import 'core/theme/app_theme.dart';
import 'domain/entities/app_settings.dart';
import 'domain/entities/time_types.dart';
import 'features/briefing/providers.dart';

class SelaApp extends ConsumerStatefulWidget {
  const SelaApp({super.key, this.locale});

  /// Forced locale (tests). Null = the user's setting, else the device.
  final Locale? locale;

  @override
  ConsumerState<SelaApp> createState() => _SelaAppState();
}

class _SelaAppState extends ConsumerState<SelaApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Re-plan notifications when the app comes back (the clock moved on;
    // the permission may have changed in system settings).
    _lifecycle = AppLifecycleListener(
      onResume: () {
        ref.read(reminderSyncProvider.notifier).replanNow();
        ref.invalidate(notificationPermissionProvider);
      },
    );
    _dropOldSuggestionFeedback();
  }

  /// Suggestion feedback only matters on its own day (Dismiss/Later are
  /// "for today"), so older rows are housekeeping. Failures are harmless.
  void _dropOldSuggestionFeedback() {
    final today = LocalDate.fromDateTime(ref.read(clockProvider).now());
    ref
        .read(suggestionFeedbackRepositoryProvider)
        .deleteBefore(today)
        .catchError((Object e) => debugPrint('Feedback cleanup failed: $e'));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Notifications: keep the plan in sync and route taps.
    ref.watch(reminderSyncProvider);
    ref.watch(notificationTapsProvider);
    final locale = widget.locale;
    // Defaults are used while settings load (a few ms from the local DB).
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: switch (settings.themeMode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
      // English only for now, on every phone (see DECISIONS).
      locale: locale ?? const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: ref.watch(routerProvider),
      // Tapping outside any text field closes the keyboard, app-wide. Parts
      // of a field's own UI opt out with a TextFieldTapRegion.
      builder: (context, child) => Actions(
        actions: {
          EditableTextTapOutsideIntent:
              CallbackAction<EditableTextTapOutsideIntent>(
                onInvoke: (intent) {
                  intent.focusNode.unfocus();
                  return null;
                },
              ),
        },
        child: child!,
      ),
    );
  }
}
