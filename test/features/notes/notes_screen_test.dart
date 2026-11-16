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

Finder navLabel(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Future<void> openNotes(WidgetTester tester) async {
  await tester.tap(navLabel('More'));
  await settle(tester);
  await tester.tap(find.text('Notes'));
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
  await tester.tap(find.byKey(const ValueKey('noteSave')));
  await settle(tester);
}

void main() {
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
    await tester.pageBack();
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
    await tester.tap(find.byKey(const ValueKey('noteSave')));
    await settle(tester);
    expect((await data.items.getById('n1'))!.body, 'updated');
  });
}
