import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/features/calendar/screens/day_screen.dart';
import 'package:sela/features/onboarding/screens/onboarding_screen.dart';

import '../helpers/fake_clock.dart';
import '../helpers/fake_data.dart';
import '../helpers/fake_services.dart';
import '../helpers/pump_app.dart';

final _fixture = File('test/fixtures/xmum_timetable_202609.html')
    .readAsStringSync();

final _field = find.byKey(const ValueKey('smartInputField'));

Finder _navLabel(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Finder _inCard(String text) => find.descendant(
  of: find.byKey(const ValueKey('selaCard')),
  matching: find.text(text),
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('onboardingNext')));
  await _settle(tester);
}

Future<void> _typeAndSave(WidgetTester tester, String text) async {
  await tester.enterText(_field, text);
  await _settle(tester);
  expect(find.byKey(const ValueKey('previewCard')), findsOneWidget);
  await tester.tap(find.byKey(const ValueKey('previewSave')));
  await _settle(tester);
}

void main() {
  testWidgets('journey: onboarding → Saturday Today → input → Day page → '
      'Put it here', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Saturday 24 Oct 2026, 07:30 — before SWE407 (09:00–15:00).
    final clock = FakeClock(DateTime(2026, 10, 24, 7, 30));
    final data = FakeData(); // fresh install: nothing saved yet
    await pumpSelaApp(
      tester,
      clock: clock,
      data: data,
      overrides: [
        timetableFilePickerProvider.overrideWithValue(
          FakeTimetableFilePicker(_fixture),
        ),
      ],
    );

    // 1. Onboarding with the fixture timetable.
    expect(find.byType(OnboardingScreen), findsOneWidget);
    await _next(tester); // welcome
    await tester.enterText(
      find.byKey(const ValueKey('onboardingName')),
      'Gartt',
    );
    await _next(tester); // name
    await _next(tester); // study days (Mon–Fri)
    await _next(tester); // active hours
    await _next(tester); // semester (week 1 = this week's Monday)
    await tester.tap(find.byKey(const ValueKey('importXmum')));
    await _settle(tester);
    await tester.tap(find.text('Import'));
    await _settle(tester);
    expect(
      find.text('Saturday classes found — added Saturday to your study days'),
      findsOneWidget,
    );
    await _next(tester); // timetable
    await _next(tester); // briefing times
    await tester.tap(find.text("Let's go!"));
    await _settle(tester);
    expect(find.byType(OnboardingScreen), findsNothing);

    // 2. Today on a Saturday shows SWE407.
    expect(find.text('Morning, Gartt!'), findsOneWidget);
    expect(find.text('Week 1 · Sat'), findsOneWidget);
    expect(find.textContaining('SWE407'), findsWidgets);

    // 3. Smart input: an event tomorrow at 14:00 in A3-204.
    await _typeAndSave(tester, 'besok jam 2 rapat di A3-204');
    final event = (await data.items.getAll()).single;
    expect(event.type, ItemType.event);
    expect(event.title, 'rapat');
    expect(event.startAt, DateTime(2026, 10, 25, 14));
    expect(event.location, 'A3-204');

    // 4. It appears on tomorrow's Day page.
    await tester.tap(_navLabel('Calendar'));
    await _settle(tester);
    await tester.tap(find.text('Month'));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('month-day-2026-10-25')));
    await _settle(tester);
    expect(find.byType(DayScreen), findsOneWidget);
    expect(find.text('October 25'), findsOneWidget);
    expect(find.textContaining('rapat'), findsOneWidget);
    expect(find.textContaining('A3-204'), findsOneWidget);
    await tester.pageBack();
    await _settle(tester);
    await tester.tap(_navLabel('Today'));
    await _settle(tester);

    // 5. A task due tomorrow → Sela suggests today's free gap → Put it here.
    await _typeAndSave(tester, 'kumpul laporan besok 1 jam');
    final task = (await data.items.getAll()).singleWhere(
      (i) => i.type == ItemType.task,
    );
    expect(task.title, 'kumpul laporan');
    expect(task.startAt, isNull);
    expect(task.estimateMinutes, 60);

    expect(find.byKey(const ValueKey('selaCard')), findsOneWidget);
    // The card keeps showing the suggestion it already had (the 15:00
    // meal); "›" cycles to the new task in the 07:30 gap.
    for (
      var i = 0;
      i < 3 && _inCard('Work on kumpul laporan?').evaluate().isEmpty;
      i++
    ) {
      await tester.tap(find.byKey(const ValueKey('selaCardNext')));
      await _settle(tester);
    }
    expect(_inCard('Free 07:30–09:00 · 1h 30m'), findsOneWidget);
    expect(_inCard('Work on kumpul laporan?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('selaCardPut')));
    await _settle(tester);

    final moved = await data.items.getById(task.id);
    expect(moved!.startAt, DateTime(2026, 10, 24, 7, 30));
    expect(moved.endAt, DateTime(2026, 10, 24, 8, 30));
  });
}
