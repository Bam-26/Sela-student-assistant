import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sela/core/widgets/segment_switch.dart';
import 'package:sela/core/widgets/sela_mascot.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/suggestion_feedback.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/features/inbox/screens/inbox_screen.dart';
import 'package:sela/features/items/widgets/item_editor_sheet.dart';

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
  testWidgets('Today keeps unsaved smart-input text across main tabs', (
    tester,
  ) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await pumpSelaApp(tester, data: data);
    const draft = 'tugas big data';
    await tester.enterText(
      find.byKey(const ValueKey('smartInputField')),
      draft,
    );
    await settleRoute(tester);
    for (final tab in ['Calendar', 'Tasks', 'Money']) {
      await tester.tap(navLabel(tab));
      await settleRoute(tester);
      await tester.tap(navLabel('Today'));
      await settleRoute(tester);
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('smartInputField')))
            .controller!
            .text,
        draft,
      );
    }
    expect(await data.items.getAll(), isEmpty);
  });

  testWidgets('secondary pages have an explicit route home', (tester) async {
    await pumpSelaApp(tester);
    for (final entry in [
      'Notes',
      'Wishlist',
      'Timetable',
      'My Rules',
      'Settings',
    ]) {
      await openTodayMenu(tester);
      await tester.tap(find.text(entry));
      await settleRoute(tester);
      await tester.tap(find.byKey(const ValueKey('goToday')));
      await settleRoute(tester);
      expect(find.textContaining('A fresh start'), findsOneWidget);
    }
  });
  testWidgets(
    'Search toolbar Back returns to Tasks or Today instead of Notes',
    (tester) async {
      await pumpSelaApp(tester);
      await tester.tap(navLabel('Tasks'));
      await settleRoute(tester);
      await tester.tap(find.byKey(const ValueKey('inboxSearch')));
      await settleRoute(tester);
      await tester.tap(find.byType(BackButton).last);
      await settleRoute(tester);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        1,
      );
      await tester.tap(navLabel('Today'));
      await settleRoute(tester);
      await tester.tap(find.byTooltip('Search'));
      await settleRoute(tester);
      await tester.tap(find.byType(BackButton).last);
      await settleRoute(tester);
      expect(find.textContaining('A fresh start'), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'Notes'), findsNothing);
    },
  );
  for (final type in ItemType.values) {
    testWidgets('switching tabs dismisses unsaved $type editor', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final now = DateTime(2026, 10, 19, 10);
      final item = Item(
        id: 'editing',
        type: type,
        title: 'Original title',
        createdAt: now,
        updatedAt: now,
        startAt: type == ItemType.event ? now : null,
        endAt: type == ItemType.event
            ? now.add(const Duration(hours: 1))
            : null,
      );
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      await data.items.save(item);
      await pumpSelaApp(tester, data: data);
      await tester.tap(navLabel('Tasks'));
      await settleRoute(tester);
      unawaited(
        showItemEditor(tester.element(find.byType(InboxScreen)), item: item),
      );
      await settleRoute(tester);
      await tester.enterText(
        find.byKey(const ValueKey('itemTitle')),
        'Unsaved change',
      );
      await tester.tap(navLabel('Today'));
      await settleRoute(tester);
      await tester.tap(navLabel('Tasks'));
      await settleRoute(tester);
      expect(find.byKey(const ValueKey('editorSave')), findsNothing);
      expect(await data.items.getById(item.id), item);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets(
    'legacy Inbox links select Tasks and preserve the undated filter',
    (tester) async {
      await pumpSelaApp(tester);
      GoRouter.of(tester.element(find.byType(NavigationBar)))
          .go('/more/inbox?filter=undated');
      await settleRoute(tester);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        1,
      );
      expect(
        tester
            .widget<SegmentButton>(
              find.byKey(const ValueKey('inboxFilter-undated')),
            )
            .selected,
        isTrue,
      );
      await tester.tap(navLabel('Calendar'));
      await settleRoute(tester);
      await tester.tap(navLabel('Tasks'));
      await settleRoute(tester);
      expect(
        tester
            .widget<SegmentButton>(
              find.byKey(const ValueKey('inboxFilter-undated')),
            )
            .selected,
        isTrue,
      );
      await openTodayMenu(tester);
      expect(find.text('Inbox'), findsNothing);
      expect(find.text('Notes'), findsOneWidget);
      expect(find.text('Wishlist'), findsOneWidget);
      await tester.tap(find.text('Notes'));
      await settleRoute(tester);
      await tester.tap(navLabel('Money'));
      await settleRoute(tester);
      await tester.tap(navLabel('Today'));
      await settleRoute(tester);
      expect(find.textContaining('A fresh start'), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'Notes'), findsNothing);
    },
  );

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

  testWidgets('boots to Today with four tabs in the approved order', (
    tester,
  ) async {
    await pumpSelaApp(tester);
    expect(
      tester
          .widgetList<NavigationDestination>(find.byType(NavigationDestination))
          .map((tab) => tab.label),
      ['Today', 'Tasks', 'Calendar', 'Money'],
    );
    for (final label in ['Today', 'Tasks', 'Calendar', 'Money']) {
      expect(navLabel(label), findsOneWidget);
    }
    expect(find.text('Morning!'), findsOneWidget);
    expect(find.textContaining('A fresh start'), findsOneWidget);
  });

  testWidgets('tapping each tab shows its placeholder', (tester) async {
    await pumpSelaApp(tester);
    const expected = {
      'Calendar': 'October 2026',
      'Tasks': 'No tasks here yet.',
      'Money': 'No spending logged',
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

  testWidgets('Today menu opens secondary pages', (tester) async {
    await pumpSelaApp(tester);
    const entries = {
      'Notes': 'Got a thought',
      'Wishlist': 'Keep them all here',
      'My Rules': 'Write one habit per line',
      'Timetable': 'No classes here yet',
      'Settings': 'Study days',
    };
    for (final entry in entries.entries) {
      await openTodayMenu(tester);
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
    expect(navLabel('Tugas'), findsOneWidget);
    expect(find.text('Malam-malam begini masih melek?'), findsOneWidget);
    final moods = tester
        .widgetList<SelaMascot>(find.byType(SelaMascot))
        .map((m) => m.mood)
        .toSet();
    expect(moods, {SelaMood.night, SelaMood.shy});
  });
}
