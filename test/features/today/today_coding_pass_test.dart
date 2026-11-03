import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/widgets/sela_mascot.dart';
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

  DayTimelineData day(List<Item> items) => DayTimelineData(
    date: today,
    entries: const [],
    items: items,
    now: now,
  );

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
