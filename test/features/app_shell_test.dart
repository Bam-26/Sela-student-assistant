import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/widgets/sela_mascot.dart';

import '../helpers/fake_clock.dart';
import '../helpers/pump_app.dart';

Finder navLabel(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Future<void> settleRoute(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('boots to Today with 5 tabs', (tester) async {
    await pumpSelaApp(tester);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    for (final label in ['Today', 'Calendar', 'Someday', 'Money', 'More']) {
      expect(navLabel(label), findsOneWidget);
    }
    expect(find.text('Morning!'), findsOneWidget);
    expect(find.textContaining('Nothing planned yet'), findsOneWidget);
  });

  testWidgets('tapping each tab shows its placeholder', (tester) async {
    await pumpSelaApp(tester);
    const expected = {
      'Calendar': 'Your weeks will show up here',
      'Someday': 'No someday plans yet',
      'Money': 'No spending logged',
      'More': 'My Rules',
      'Today': 'Nothing planned yet',
    };
    for (final entry in expected.entries) {
      await tester.tap(navLabel(entry.key));
      await settleRoute(tester);
      expect(
        find.textContaining(entry.value),
        findsOneWidget,
        reason: entry.key,
      );
    }
  });

  testWidgets('More lists entries that open placeholders', (tester) async {
    await pumpSelaApp(tester);
    await tester.tap(navLabel('More'));
    await settleRoute(tester);
    const entries = {
      'Notes': 'No notes yet',
      'My Rules': 'Write your habits here',
      'Timetable': 'No classes yet',
      'Settings': 'Settings are coming soon',
    };
    for (final entry in entries.entries) {
      await tester.tap(find.text(entry.key));
      await settleRoute(tester);
      expect(
        find.textContaining(entry.value),
        findsOneWidget,
        reason: entry.key,
      );
      await tester.pageBack();
      await settleRoute(tester);
    }
  });

  testWidgets('Indonesian locale and night mood', (tester) async {
    await pumpSelaApp(
      tester,
      clock: FakeClock(DateTime(2026, 10, 19, 21)),
      locale: const Locale('id'),
    );
    expect(navLabel('Hari Ini'), findsOneWidget);
    expect(navLabel('Lainnya'), findsOneWidget);
    expect(find.text('Malam-malam begini masih melek?'), findsOneWidget);
    final moods = tester
        .widgetList<SelaMascot>(find.byType(SelaMascot))
        .map((m) => m.mood)
        .toSet();
    expect(moods, {SelaMood.night});
  });
}
