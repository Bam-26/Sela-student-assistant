import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/widgets/sela_mascot.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/suggestion_feedback.dart';
import 'package:sela/domain/entities/time_types.dart';

import '../helpers/fake_clock.dart';
import '../helpers/fake_data.dart';
import '../helpers/pump_app.dart';

Finder navLabel(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Future<void> settleRoute(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('app start drops suggestion feedback from earlier days', (
    tester,
  ) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    SuggestionFeedback fb(String id, LocalDate date) => SuggestionFeedback(
      id: id,
      date: date,
      slotStartMinutes: 600,
      action: SuggestionAction.dismissed,
    );
    await data.feedback.add(fb('old', const LocalDate(2026, 10, 18)));
    await data.feedback.add(fb('today', const LocalDate(2026, 10, 19)));
    await pumpSelaApp(tester, data: data); // clock: Mon 19 Oct 09:00
    expect((await data.feedback.getAll()).map((f) => f.id), ['today']);
  });

  testWidgets('boots to Today with 5 tabs', (tester) async {
    await pumpSelaApp(tester);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    for (final label in ['Today', 'Calendar', 'Wishlist', 'Money', 'More']) {
      expect(navLabel(label), findsOneWidget);
    }
    expect(find.text('Morning!'), findsOneWidget);
    expect(find.textContaining('A fresh start'), findsOneWidget);
  });

  testWidgets('tapping each tab shows its placeholder', (tester) async {
    await pumpSelaApp(tester);
    const expected = {
      'Calendar': 'October 2026',
      'Wishlist': 'Keep them all here',
      'Money': 'No spending logged',
      'More': 'My Rules',
      'Today': 'A fresh start',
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
      'Notes': 'Got a thought',
      'My Rules': 'Write one habit per line',
      'Timetable': 'No classes here yet',
      'Settings': 'Study days',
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
    expect(moods, {SelaMood.night, SelaMood.shy});
  });
}
