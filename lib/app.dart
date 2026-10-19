import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/app_localizations.dart';
import 'core/providers.dart';
import 'core/router.dart';
import 'core/theme/app_theme.dart';
import 'domain/entities/app_settings.dart';

class SelaApp extends ConsumerWidget {
  const SelaApp({super.key, this.locale});

  /// Forced locale (tests). Null = the user's setting, else the device.
  final Locale? locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Defaults are used while settings load (a few ms from the local DB).
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    final settingsLocale = settings.locale;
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
      locale:
          locale ?? (settingsLocale == null ? null : Locale(settingsLocale)),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
