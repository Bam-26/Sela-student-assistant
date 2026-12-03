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
import 'package:sela/features/notes/screens/note_editor_screen.dart';
import 'package:sela/features/notes/screens/notes_screen.dart';

import '../test/helpers/fake_clock.dart';
import '../test/helpers/fake_data.dart';

void main() {
  testWidgets('render approved Notes list and note ticket', (tester) async {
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
    for (final note in [
      Item(
        id: 'shopping',
        type: ItemType.note,
        title: 'Daftar belanja',
        body: 'Sayur\nTomat\nTelur',
        tags: const ['bahan', 'masak'],
        createdAt: DateTime(2026, 12, 2),
        updatedAt: DateTime(2026, 12, 2),
      ),
      Item(
        id: 'ideas',
        type: ItemType.note,
        title: 'Ide project semester depan',
        body: 'Hal-hal kecil yang ingin dicoba.',
        tags: const ['project'],
        createdAt: DateTime(2026, 12, 1),
        updatedAt: DateTime(2026, 12, 1),
      ),
    ]) {
      await data.items.save(note);
    }
    final router = GoRouter(
      initialLocation: AppRoutes.notes,
      routes: [
        GoRoute(
          path: AppRoutes.notes,
          builder: (_, _) => const NotesScreen(),
          routes: [
            GoRoute(
              path: 'notes/new',
              builder: (_, _) => const NoteEditorScreen(),
            ),
            GoRoute(
              path: 'notes/:id',
              builder: (_, state) =>
                  NoteEditorScreen(noteId: state.pathParameters['id']),
            ),
          ],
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

    await capture('notes-list-approved');
    expect(find.text('NOTE'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('noteAdd')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('noteTitle')),
      'Daftar belanja',
    );
    await tester.enterText(
      find.byKey(const ValueKey('noteTags')),
      'bahan, masak',
    );
    await tester.enterText(
      find.byKey(const ValueKey('noteBody')),
      'Sayur\nTomat\nTelur',
    );
    await capture('new-note-approved');
    tester.view.physicalSize = const Size(320, 700);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await capture('new-note-small');
  });
}
