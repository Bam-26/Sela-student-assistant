import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/rules_doc.dart';
import 'package:sela/domain/entities/suggestion_feedback.dart';
import 'package:sela/domain/entities/time_types.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_data.dart';
import '../../helpers/pump_app.dart';

const monday = LocalDate(2026, 10, 19);
final clock = FakeClock(DateTime(2026, 10, 19, 9));

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Item item(
  String id,
  String title, {
  ItemType type = ItemType.task,
  int? estimate,
  DateTime? due,
  DateTime? startAt,
  DateTime? endAt,
}) => Item(
  id: id,
  type: type,
  title: title,
  estimateMinutes: estimate,
  dueAt: due,
  startAt: startAt,
  endAt: endAt,
  createdAt: DateTime(2026, 10, 1),
  updatedAt: DateTime(2026, 10, 1),
);

Finder cardText(String text) => find.descendant(
  of: find.byKey(const ValueKey('selaCard')),
  matching: find.text(text),
);

/// Free 09:00–11:00 and 15:00–23:00 (an event 11:00–15:00).
Future<FakeData> data({int eventEndHour = 15}) async {
  final d = FakeData(settings: const AppSettings(onboardingDone: true));
  await d.items.save(
    item(
      'ev',
      'Club meeting',
      type: ItemType.event,
      startAt: DateTime(2026, 10, 19, 11),
      endAt: DateTime(2026, 10, 19, eventEndHour),
    ),
  );
  return d;
}

void main() {
  testWidgets('card shows the top suggestion; Put it here moves the task', (
    tester,
  ) async {
    useTallScreen(tester);
    final d = await data();
    await d.items.save(
      item('p', 'FYP paper', estimate: 60, due: DateTime(2026, 10, 20, 23)),
    );
    await d.items.save(
      item('e', 'Email lecturer', estimate: 30, due: DateTime(2026, 10, 22)),
    );
    await pumpSelaApp(tester, clock: clock, data: d);
    await settle(tester);

    expect(find.byKey(const ValueKey('selaCard')), findsOneWidget);
    expect(cardText('Free 09:00–11:00 · 2h'), findsOneWidget);
    expect(cardText('How about working on FYP paper?'), findsOneWidget);
    expect(cardText('needs 1h ✓'), findsOneWidget);
    expect(cardText('Due tomorrow'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('selaCardPut')));
    await settle(tester);

    final moved = (await d.items.getById('p'))!;
    expect(moved.startAt, DateTime(2026, 10, 19, 9));
    expect(moved.endAt, DateTime(2026, 10, 19, 10));
    final fb = await d.feedback.getForDate(monday);
    expect(fb.single.action, SuggestionAction.accepted);
    expect(fb.single.itemId, 'p');
    // The card advances to the next suggestion in the remaining gap.
    expect(cardText('How about working on Email lecturer?'), findsOneWidget);
    expect(cardText('Free 10:00–11:00 · 1h'), findsOneWidget);
  });

  testWidgets('› cycles; Dismiss records feedback and hides it', (
    tester,
  ) async {
    useTallScreen(tester);
    final d = await data(eventEndHour: 22);
    await d.items.save(item('e', 'Email lecturer', estimate: 30));
    await d.items.save(item('r', 'Read notes', estimate: 30));
    await pumpSelaApp(tester, clock: clock, data: d);
    await settle(tester);

    expect(cardText('How about working on Email lecturer?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('selaCardNext')));
    await settle(tester);
    expect(cardText('How about working on Read notes?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('selaCardDismiss')));
    await settle(tester);
    expect(cardText('How about working on Read notes?'), findsNothing);
    expect(
      (await d.feedback.getForDate(monday)).single.action,
      SuggestionAction.dismissed,
    );

    await tester.tap(find.byKey(const ValueKey('selaCardDismiss')));
    await settle(tester);
    expect(find.byKey(const ValueKey('selaCard')), findsNothing);
  });

  testWidgets('rules apply: paper needing 2h is not offered in a 1h gap', (
    tester,
  ) async {
    useTallScreen(tester);
    final d = await data(eventEndHour: 22);
    await d.rules.save(
      RulesDoc(
        markdown: 'Paper writing needs at least 2 hours',
        updatedAt: DateTime(2026, 10, 1),
      ),
    );
    await d.items.save(item('p', 'Term paper', estimate: 30));
    await pumpSelaApp(tester, clock: clock, data: d);
    await settle(tester);
    // 09:00–11:00 fits; with Put it here it needs the whole 2h.
    expect(cardText('How about working on Term paper?'), findsOneWidget);
    expect(cardText('needs 2h ✓'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('selaCardLater')));
    await settle(tester);
    // Only 22:00–23:00 is left: too short for the rule → nothing to suggest.
    expect(find.byKey(const ValueKey('selaCard')), findsNothing);
  });
}
