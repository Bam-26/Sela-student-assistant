import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/l10n/app_localizations.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/core/theme/app_theme.dart';
import 'package:sela/core/widgets/sela_date_picker.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/features/items/widgets/item_editor_sheet.dart';
import 'package:sela/features/items/widgets/work_session_sheet.dart';

import '../test/helpers/fake_clock.dart';
import '../test/helpers/fake_data.dart';

void main() {
  testWidgets('render approved task, work session and clean stamp for review', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await (FontLoader(
        'MaterialIcons',
      )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
      for (final pair in [
        ['Barlow', 'Barlow-Regular.ttf'],
        ['BarlowCondensed', 'BarlowCondensed-Bold.ttf'],
        ['DMMono', 'DMMono-Regular.ttf'],
      ]) {
        await (FontLoader(
          pair[0],
        )..addFont(rootBundle.load('assets/fonts/${pair[1]}'))).load();
      }
    });
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    final now = DateTime(2026, 12, 2, 12);
    final task = Item(
      id: 'review',
      type: ItemType.task,
      title: 'Tugas big data',
      dueAt: DateTime(2026, 12, 20, 22),
      createdAt: now,
      updatedAt: now,
    );
    final boundary = GlobalKey();
    late BuildContext home;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...data.overrides,
          clockProvider.overrideWithValue(FakeClock(now)),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (_, child) => RepaintBoundary(key: boundary, child: child),
          home: Builder(
            builder: (context) {
              home = context;
              return const Scaffold();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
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

    if (!home.mounted) return;
    unawaited(
      showSelaDatePicker(
        context: home,
        initialDate: DateTime(2026, 12, 17),
        firstDate: DateTime(2024),
        lastDate: DateTime(2030),
        currentDate: now,
      ),
    );
    await capture('clean-stamp-date');
    if (!home.mounted) return;
    Navigator.of(home).pop();
    await tester.pumpAndSettle();
    if (!home.mounted) return;
    unawaited(
      showWorkSessionEditor(
        home,
        task: task,
        date: const LocalDate(2026, 12, 17),
        startMinutes: 840,
        durationMinutes: 120,
      ),
    );
    await capture('work-session');
    await tester.tap(find.byKey(const ValueKey('workCustomDuration')));
    await capture('work-session-custom');
    if (!home.mounted) return;
    Navigator.of(home).pop();
    await tester.pumpAndSettle();
    if (!home.mounted) return;
    unawaited(showItemEditor(home, item: task));
    await capture('task-deadline-editor');
  });
}
