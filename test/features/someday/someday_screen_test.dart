import 'package:flutter/material.dart';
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

void main() {
  testWidgets('add an idea, then promote it to a task', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await pumpSelaApp(tester, data: data);
    await tester.tap(navLabel('Someday'));
    await settle(tester);
    expect(find.textContaining('No someday plans yet'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('somedayAddEmpty')));
    await settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('itemTitle')),
      'Learn Docker',
    );
    await tester.tap(find.byKey(const ValueKey('estimate-60')));
    await tester.tap(find.byKey(const ValueKey('editorSave')));
    await settle(tester);

    final idea = (await data.items.getAll()).single;
    expect(idea.type, ItemType.someday);
    expect(idea.estimateMinutes, 60);
    expect(idea.dueAt, isNull);
    expect(find.text('Learn Docker'), findsOneWidget);
    expect(find.text('1h'), findsOneWidget);

    await tester.tap(find.byKey(ValueKey('ideaMenu-${idea.id}')));
    await settle(tester);
    await tester.tap(find.text('Make it a task…'));
    await settle(tester);
    // Date picker opens on tomorrow (Tue 20 Oct 2026).
    await tester.tap(find.text('OK'));
    await settle(tester);

    final task = (await data.items.getById(idea.id))!;
    expect(task.type, ItemType.task);
    expect(task.dueAt, DateTime(2026, 10, 20, 23, 59));
    expect(find.text('Learn Docker'), findsNothing);
    expect(find.textContaining('Now a task for'), findsOneWidget);
    expect(find.textContaining('No someday plans yet'), findsOneWidget);
  });

  testWidgets('delete an idea from its menu', (tester) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.items.save(
      Item(
        id: 'cafe',
        type: ItemType.someday,
        title: 'Try café Y',
        createdAt: DateTime(2026, 10, 1),
        updatedAt: DateTime(2026, 10, 1),
      ),
    );
    await pumpSelaApp(tester, data: data);
    await tester.tap(navLabel('Someday'));
    await settle(tester);
    expect(find.text('Try café Y'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('ideaMenu-cafe')));
    await settle(tester);
    await tester.tap(find.text('Delete'));
    await settle(tester);
    expect(await data.items.getAll(), isEmpty);
    expect(find.text('Try café Y'), findsNothing);
  });
}
