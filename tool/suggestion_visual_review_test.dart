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
import 'package:sela/domain/entities/item.dart';
import 'package:sela/features/suggestions/widgets/sela_card.dart';
import 'package:sela/features/suggestions/providers.dart';
import 'package:sela/domain/engines/suggestion_engine.dart';
import 'package:sela/domain/engines/free_slot_finder.dart';

import '../test/helpers/fake_clock.dart';
import '../test/helpers/fake_data.dart';

void main() {
  testWidgets('render approved suggestion layout and large text', (
    tester,
  ) async {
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
    final samples = [
      const Suggestion(
        slot: MinuteRange(1080, 1200),
        window: MinuteRange(1080, 1140),
        startMinutes: 1080,
        kind: SuggestionKind.meal,
        reason: SuggestionReason.mealTime,
        needsMinutes: 30,
        meal: MealType.dinner,
      ),
      Suggestion(
        slot: const MinuteRange(840, 960),
        window: const MinuteRange(840, 960),
        startMinutes: 840,
        kind: SuggestionKind.doTask,
        reason: SuggestionReason.dueToday,
        needsMinutes: 30,
        item: Item(
          id: 'task',
          type: ItemType.task,
          title: 'Tugas big data untuk presentasi kelompok',
          createdAt: DateTime(2026, 12, 2),
          updatedAt: DateTime(2026, 12, 2),
        ),
      ),
      const Suggestion(
        slot: MinuteRange(960, 980),
        window: MinuteRange(960, 980),
        startMinutes: 960,
        kind: SuggestionKind.rest,
        reason: SuggestionReason.breather,
        needsMinutes: 20,
      ),
    ];
    final router = GoRouter(
      initialLocation: '/wishlist',
      routes: [
        GoRoute(
          path: '/wishlist',
          builder: (_, _) => const Scaffold(
            body: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [SelaCard()],
            ),
          ),
        ),
        GoRoute(path: AppRoutes.today, builder: (_, _) => const Scaffold()),
      ],
    );
    addTearDown(router.dispose);
    final boundary = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...data.overrides,
          suggestionsProvider.overrideWithValue(AsyncData(samples)),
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
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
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

    await capture('suggestion-meal-approved');
    expect(find.textContaining('Free '), findsNothing);
    final time = tester.getCenter(find.byKey(const ValueKey('selaCardSlot')));
    final button = tester.getCenter(find.byKey(const ValueKey('selaCardPut')));
    expect((time.dy - button.dy).abs(), lessThan(2));
    await tester.tap(find.byKey(const ValueKey('selaCardNext')));
    await capture('suggestion-task-approved');
    tester.view.physicalSize = const Size(320, 700);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await capture('suggestion-task-small');
    await tester.tap(find.byKey(const ValueKey('selaCardNext')));
    await capture('suggestion-rest-small');
  });
}

