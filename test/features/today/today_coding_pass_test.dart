import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/theme/tokens.dart';
import 'package:sela/core/widgets/sela_mascot.dart';
import 'package:sela/core/widgets/stempel.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/features/today/header_mood.dart';
import 'package:sela/features/today/providers.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_data.dart';
import '../../helpers/pump_app.dart';

void main() {
  final now = DateTime(2026, 10, 19, 9);
  const today = LocalDate(2026, 10, 19);

  Item task(String id, {bool done = false}) => Item(
    id: id,
    type: ItemType.task,
    title: id,
    dueAt: DateTime(2026, 10, 19, 23, 59),
    done: done,
    doneAt: done ? now : null,
    createdAt: now,
    updatedAt: now,
    source: ItemSource.manual,
  );

  DayTimelineData day(List<Item> items) =>
      DayTimelineData(date: today, entries: const [], items: items, now: now);

  group('headerMood', () {
    test('no data or nothing special: the time of day', () {
      expect(headerMood(null, SelaMood.day), SelaMood.day);
      expect(headerMood(day(const []), SelaMood.day), SelaMood.day);
    });

    test('tasks left: the time of day', () {
      final items = [task('a', done: true), task('b')];
      expect(headerMood(day(items), SelaMood.day), SelaMood.day);
    });

    test('all done: cheerful', () {
      final items = [task('a', done: true)];
      expect(headerMood(day(items), SelaMood.day), SelaMood.cheerful);
    });
  });

  testWidgets('tapping outside the input closes the keyboard', (tester) async {
    await pumpSelaApp(tester, clock: FakeClock(now));
    final field = find.byKey(const ValueKey('smartInputField'));
    await tester.tap(field);
    await tester.pump();
    bool focused() =>
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<TextField>() !=
        null;
    expect(focused(), isTrue);

    await tester.tapAt(const Offset(5, 200));
    await tester.pump();
    expect(focused(), isFalse);
  });

  testWidgets('Today shows the line', (tester) async {
    await pumpSelaApp(tester, clock: FakeClock(now));
    await tester.pump();
    expect(find.byKey(const ValueKey('inspirationText')), findsOneWidget);
  });

  testWidgets('suggested Rest uses paper without recoloring ordinary events', (
    tester,
  ) async {
    const restId = 'sela-2026-12-02-rest-1360';
    final start = DateTime(2026, 12, 2, 22, 40);
    final rest = Item(
      id: restId,
      type: ItemType.event,
      title: 'Rest',
      createdAt: start,
      updatedAt: start,
      startAt: start,
      endAt: DateTime(2026, 12, 2, 23),
    );
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.items.save(rest);
    await data.items.save(
      rest.copyWith(
        id: 'ordinary-event',
        title: 'Call',
        startAt: DateTime(2026, 12, 2, 22),
        endAt: DateTime(2026, 12, 2, 22, 30),
      ),
    );
    await pumpSelaApp(
      tester,
      data: data,
      clock: FakeClock(DateTime(2026, 12, 2, 22, 36)),
    );
    final restTicket = find.byKey(const ValueKey('item-$restId'));
    final eventTicket = find.byKey(const ValueKey('item-ordinary-event'));
    expect(tester.widget<Ticket>(restTicket).fill, SelaTokens.light.surface);
    expect(tester.widget<Ticket>(eventTicket).fill, SelaTokens.light.ink);
    expect(
      tester.widget<Text>(find.text('Rest')).style?.color,
      SelaTokens.light.ink,
    );
  });

  testWidgets('evening quote uses the page width below header actions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpSelaApp(tester, clock: FakeClock(DateTime(2026, 10, 19, 21)));
    await tester.pump();
    final quote = find.byKey(const ValueKey('inspirationText'));
    final line = find.byKey(const ValueKey('inspirationLine'));
    expect(find.byKey(const ValueKey('inspirationFrame')), findsOneWidget);
    final menu = tester.getCenter(find.byKey(const ValueKey('todayMenu')));
    final search = tester.getCenter(find.byKey(const ValueKey('todaySearch')));
    final night = tester.getCenter(
      find.byKey(const ValueKey('closeDayButton')),
    );
    final mascot = tester.getCenter(
      find.byKey(const ValueKey('todayHeaderMascot')),
    );
    expect(search.dy, menu.dy);
    expect(night.dy, menu.dy);
    expect(mascot.dy, menu.dy);
    expect(menu, mascot);
    expect(find.byIcon(Icons.menu), findsNothing);
    expect(search.dx, lessThan(night.dx));
    expect(night.dx, lessThan(mascot.dx));
    expect(tester.getSize(line).width, greaterThan(320));
    expect(
      tester.getTopLeft(quote).dy,
      greaterThan(
        tester.getBottomLeft(find.byKey(const ValueKey('weekLabel'))).dy,
      ),
    );
    expect(
      tester.getTopLeft(quote).dy,
      greaterThan(
        tester.getBottomLeft(find.byKey(const ValueKey('closeDayButton'))).dy,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Today shows no line when switched off', (tester) async {
    await pumpSelaApp(
      tester,
      clock: FakeClock(now),
      data: FakeData(
        settings: const AppSettings(
          onboardingDone: true,
          inspiration: InspirationMode.none,
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('inspirationText')), findsNothing);
  });
}
