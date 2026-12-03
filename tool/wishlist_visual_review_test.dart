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
import 'package:sela/features/wishlist/screens/wishlist_screen.dart';

import '../test/helpers/fake_clock.dart';
import '../test/helpers/fake_data.dart';

void main() {
  testWidgets('render compact wishlist and narrow long-title layout', (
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
    for (final item in [
      Item(
        id: 'keyboard',
        type: ItemType.someday,
        title: 'Keyboard',
        wishKind: WishKind.thing,
        priceMinor: 35000,
        priceCurrency: 'MYR',
        createdAt: DateTime(2026, 12, 2),
        updatedAt: DateTime(2026, 12, 2),
      ),
      Item(
        id: 'cafe',
        type: ItemType.someday,
        title: 'Cafe Y',
        wishKind: WishKind.activity,
        createdAt: DateTime(2026, 12, 1),
        updatedAt: DateTime(2026, 12, 1),
      ),
    ]) {
      await data.items.save(item);
    }
    final router = GoRouter(
      initialLocation: '/wishlist',
      routes: [
        GoRoute(path: '/wishlist', builder: (_, _) => const WishlistScreen()),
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

    await capture('wishlist-search-approved');
    final cafe = (await data.items.getById('cafe'))!;
    await data.items.save(
      cafe.copyWith(title: 'Cafe Y dan tempat makan untuk akhir pekan'),
    );
    tester.view.physicalSize = const Size(320, 700);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await capture('wishlist-search-small');
  });
}
