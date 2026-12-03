import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sela/core/l10n/app_localizations.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/core/router.dart';
import 'package:sela/core/theme/app_theme.dart';
import 'package:sela/features/schedule/screens/timetable_screen.dart';

import '../test/helpers/fake_clock.dart';
import '../test/helpers/fake_data.dart';
import '../test/helpers/sample_data.dart';

void main() {
  testWidgets('render Timetable and semester tickets', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await (FontLoader(
        'MaterialIcons',
      )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
      for (final family in {
        'Barlow': [
          'Barlow-Regular.ttf',
          'Barlow-Medium.ttf',
          'Barlow-SemiBold.ttf',
        ],
        'BarlowCondensed': [
          'BarlowCondensed-Medium.ttf',
          'BarlowCondensed-SemiBold.ttf',
          'BarlowCondensed-Bold.ttf',
        ],
        'DMMono': ['DMMono-Regular.ttf'],
      }.entries) {
        final loader = FontLoader(family.key);
        for (final file in family.value) {
          loader.addFont(rootBundle.load('assets/fonts/$file'));
        }
        await loader.load();
      }
    });
    final data = FakeData();
    await data.schedule.saveSemester(Sample.semester());
    final router = GoRouter(
      initialLocation: '/wishlist',
      routes: [
        GoRoute(path: '/wishlist', builder: (_, _) => const TimetableScreen()),
        GoRoute(path: AppRoutes.today, builder: (_, _) => const Scaffold()),
      ],
    );
    addTearDown(router.dispose);
    final boundary = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...data.overrides,
          clockProvider.overrideWithValue(FakeClock(DateTime(2026, 12, 2))),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (_, child) => RepaintBoundary(key: boundary, child: child),
        ),
      ),
    );
    Future<void> capture(String name) async {
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.runAsync(() async {
        final image =
            await (boundary.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await Directory('build/review').create(recursive: true);
        await File('build/review/$name.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    await capture('timetable-empty-approved');
    await tester.tap(find.byKey(const ValueKey('editSemester')));
    await capture('semester-form-approved');
    tester.view.physicalSize = const Size(320, 700);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await capture('semester-form-small');
    await tester.tap(find.text('Cancel'));
    tester.view.physicalSize = const Size(390, 844);
    tester.platformDispatcher.textScaleFactorTestValue = 1;
    await data.schedule.saveCourse(Sample.course());
    await data.schedule.saveSession(Sample.session());
    await capture('timetable-courses-approved');
  });
}
