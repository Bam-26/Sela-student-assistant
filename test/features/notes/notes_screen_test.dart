import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/item.dart';

import '../../helpers/fake_data.dart';
import '../../helpers/pump_app.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> openNotes(WidgetTester tester) async {
  await openSecondaryPage(tester, 'Notes');
  await settle(tester);
}

Future<void> writeNote(
  WidgetTester tester, {
  required String title,
  required String tags,
  required String body,
}) async {
  await tester.enterText(find.byKey(const ValueKey('noteTitle')), title);
  await tester.enterText(find.byKey(const ValueKey('noteTags')), tags);
  await tester.enterText(find.byKey(const ValueKey('noteBody')), body);
  await tester.ensureVisible(find.byKey(const ValueKey('noteSave')));
  await settle(tester);
  await tester.tap(find.byKey(const ValueKey('noteSave')));
  await settle(tester);
}

void main() {
  testWidgets('Back saves the current note before returning to Notes', (
    tester,
  ) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await pumpSelaApp(tester, data: data);
    await openNotes(tester);
    await tester.tap(find.byKey(const ValueKey('notesBack')));
    await settle(tester);
    expect(find.byKey(const ValueKey('smartInputField')), findsOneWidget);
    await openNotes(tester);
    await tester.tap(find.byKey(const ValueKey('noteAddEmpty')));
    await settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('noteTitle')),
      'Keep this',
    );
    await tester.enterText(
      find.byKey(const ValueKey('noteBody')),
      'My thoughts',
    );
    expect(find.byKey(const ValueKey('goToday')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('noteBack')));
    await settle(tester);
    expect(find.byKey(const ValueKey('notesSearch')), findsOneWidget);
    final saved = (await data.items.getAll()).single;
    expect(saved.title, 'Keep this');
    expect(saved.body, 'My thoughts');
  });

  testWidgets('create notes, then search by text and #tag', (tester) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await pumpSelaApp(tester, data: data);
    await openNotes(tester);
    expect(find.textContaining('Got a thought'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('noteAddEmpty')));
    await settle(tester);
    await writeNote(
      tester,
      title: 'Docker tips',
      tags: 'dev, #docker',
      body: '# Builds\nUse **multi-stage** builds',
    );
    expect(find.text('Docker tips'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('noteAdd')));
    await settle(tester);
    // Back (not ✓) also saves.
    await tester.enterText(
      find.byKey(const ValueKey('noteTitle')),
      'Groceries',
    );
    await tester.enterText(
      find.byKey(const ValueKey('noteBody')),
      'milk, eggs',
    );
    await tester.tap(find.byKey(const ValueKey('noteBack')));
    await settle(tester);

    final notes = await data.items.getAll();
    expect(notes, hasLength(2));
    expect(notes.every((n) => n.type == ItemType.note), isTrue);
    final docker = notes.firstWhere((n) => n.title == 'Docker tips');
    expect(docker.tags, ['dev', 'docker']);
    expect(docker.body, '# Builds\nUse **multi-stage** builds');

    await tester.enterText(find.byKey(const ValueKey('notesSearch')), 'milk');
    await tester.pump();
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Docker tips'), findsNothing);

    await tester.enterText(find.byKey(const ValueKey('notesSearch')), '#dev');
    await tester.pump();
    expect(find.text('Docker tips'), findsOneWidget);
    expect(find.text('Groceries'), findsNothing);

    await tester.enterText(find.byKey(const ValueKey('notesSearch')), 'zzz');
    await tester.pump();
    expect(
      find.text('Hmm, no matching notes. Try another search?'),
      findsOneWidget,
    );
  });

  testWidgets('delete on a new note confirms before discarding the draft', (
    tester,
  ) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await pumpSelaApp(tester, data: data);
    await openNotes(tester);
    await tester.tap(find.byKey(const ValueKey('noteAddEmpty')));
    await settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('noteTitle')),
      'Discard this draft',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('noteDelete')));
    await tester.tap(find.byKey(const ValueKey('noteDelete')));
    await settle(tester);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(find.byKey(const ValueKey('noteTitle')), findsOneWidget);
    expect(await data.items.getAll(), isEmpty);
    await tester.tap(find.byKey(const ValueKey('noteDelete')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('noteDeleteConfirm')));
    await settle(tester);
    expect(find.byKey(const ValueKey('noteTitle')), findsNothing);
    expect(await data.items.getAll(), isEmpty);
  });

  testWidgets('note tickets show tags or a NOTE stamp and at most 3 lines', (
    tester,
  ) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    final at = DateTime(2026, 10, 1, 9);
    await data.items.save(
      Item(
        id: 'list',
        type: ItemType.note,
        title: 'Bahan masak',
        body: List.generate(10, (i) => 'item ${i + 1}').join('\n'),
        createdAt: at,
        updatedAt: at,
      ),
    );
    await data.items.save(
      Item(
        id: 'tagged',
        type: ItemType.note,
        title: 'Ide tugas',
        body: 'tomat\nwortel\nbrokoli',
        tags: const ['kuliah'],
        createdAt: at,
        updatedAt: at,
      ),
    );
    await pumpSelaApp(tester, data: data);
    await openNotes(tester);

    Finder inCard(String id, Finder f) =>
        find.descendant(of: find.byKey(ValueKey('note-$id')), matching: f);
    // No tags: a NOTE stamp; ten lines: the first three, then "+7 more".
    expect(inCard('list', find.text('Note')), findsOneWidget);
    expect(inCard('list', find.text('item 1\nitem 2\nitem 3')), findsOneWidget);
    expect(inCard('list', find.text('+7 more')), findsOneWidget);
    // Tags replace the stamp; three lines fit, so nothing is hidden.
    expect(inCard('tagged', find.text('#kuliah')), findsOneWidget);
    expect(inCard('tagged', find.text('Note')), findsNothing);
    expect(
      inCard('tagged', find.text('tomat\nwortel\nbrokoli')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('noteMore-tagged')), findsNothing);
  });

  testWidgets('existing note opens in preview; toggle to edit', (tester) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.items.save(
      Item(
        id: 'n1',
        type: ItemType.note,
        title: 'Recap',
        body: '## Week 5\n- **joins**',
        createdAt: DateTime(2026, 10, 1),
        updatedAt: DateTime(2026, 10, 1),
      ),
    );
    await pumpSelaApp(tester, data: data);
    await openNotes(tester);
    await tester.tap(find.text('Recap'));
    await settle(tester);

    expect(find.byType(MarkdownBody), findsOneWidget);
    expect(find.byKey(const ValueKey('noteBody')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('notePreviewToggle')));
    await tester.pump();
    expect(find.byType(MarkdownBody), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('noteBody')), 'updated');
    await tester.ensureVisible(find.byKey(const ValueKey('noteSave')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('noteSave')));
    await settle(tester);
    expect((await data.items.getById('n1'))!.body, 'updated');
    await tester.tap(find.text('Recap'));
    await settle(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('noteDelete')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('noteDelete')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('noteDeleteConfirm')));
    await settle(tester);
    expect(await data.items.getById('n1'), isNull);
  });
}
