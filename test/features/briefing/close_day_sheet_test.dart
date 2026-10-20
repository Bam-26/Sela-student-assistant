import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/expense.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/planned_notification.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/features/briefing/providers.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_data.dart';
import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';

const monday = LocalDate(2026, 10, 19);
const tuesday = LocalDate(2026, 10, 20);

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

Item task(
  String id, {
  DateTime? startAt,
  DateTime? dueAt,
  bool done = false,
  DateTime? doneAt,
}) => Item(
  id: id,
  type: ItemType.task,
  title: 'Task $id',
  startAt: startAt,
  endAt: startAt?.add(const Duration(hours: 1)),
  dueAt: dueAt,
  done: done,
  doneAt: doneAt,
  createdAt: DateTime(2026, 10, 18),
  updatedAt: DateTime(2026, 10, 18),
);

Future<FakeData> eveningData() async {
  final data = FakeData(
    settings: const AppSettings(name: 'Gartt', onboardingDone: true),
  );
  await data.items.save(task('a', dueAt: monday.toDateTime(23 * 60 + 59)));
  await data.items.save(task('b', startAt: monday.toDateTime(14 * 60)));
  await data.items.save(
    task(
      'c',
      dueAt: monday.toDateTime(12 * 60),
      done: true,
      doneAt: monday.toDateTime(11 * 60),
    ),
  );
  await data.items.save(task('later', dueAt: tuesday.toDateTime(23 * 60)));
  return data;
}

FakeClock evening() => FakeClock(monday.toDateTime(20 * 60));

void main() {
  testWidgets('Close the day moves unfinished tasks to tomorrow', (
    tester,
  ) async {
    useTallScreen(tester);
    final data = await eveningData();
    await pumpSelaApp(tester, data: data, clock: evening());
    await settle(tester);

    await tester.tap(find.byKey(const ValueKey('closeDayButton')));
    await settle(tester);
    expect(find.text('Close the day'), findsOneWidget);
    expect(find.byKey(const ValueKey('closeDayTask-a')), findsOneWidget);
    expect(find.byKey(const ValueKey('closeDayTask-b')), findsOneWidget);
    expect(find.byKey(const ValueKey('closeDayTask-c')), findsOneWidget);
    expect(find.byKey(const ValueKey('closeDayTask-later')), findsNothing);
    expect(
      find.text(
        '1 of 3 tasks done — the rest can move to tomorrow. '
        'No spending logged today.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('closeDayMoveAll')));
    await settle(tester);

    final a = (await data.items.getById('a'))!;
    final b = (await data.items.getById('b'))!;
    final c = (await data.items.getById('c'))!;
    expect(LocalDate.fromDateTime(a.dueAt!), tuesday);
    expect(b.startAt, tuesday.toDateTime(14 * 60));
    expect(c.dueAt, monday.toDateTime(12 * 60)); // done: untouched
    expect(find.text('Moved 2 tasks to tomorrow'), findsOneWidget);
    expect(find.byKey(const ValueKey('closeDayTask-a')), findsNothing);
    expect(find.byKey(const ValueKey('closeDayMoveAll')), findsNothing);
    // Tomorrow's preview now lists them as deadlines.
    expect(find.textContaining('Task a due tomorrow'), findsOneWidget);
  });

  testWidgets('quick expense, tick a task, tomorrow preview', (tester) async {
    useTallScreen(tester);
    final data = await eveningData();
    await pumpSelaApp(tester, data: data, clock: evening());
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('closeDayButton')));
    await settle(tester);

    await tester.enterText(find.byKey(const ValueKey('closeDaySpend')), 'kopi');
    await tester.tap(find.byKey(const ValueKey('closeDaySpendAdd')));
    await settle(tester);
    expect(find.text('How much was it?'), findsOneWidget);
    expect(await data.expenses.getAll(), isEmpty);

    await tester.enterText(
      find.byKey(const ValueKey('closeDaySpend')),
      'kopi 8.5',
    );
    await tester.tap(find.byKey(const ValueKey('closeDaySpendAdd')));
    await settle(tester);
    final expenses = await data.expenses.getAll();
    expect(expenses.single.amountMinor, 850);
    expect(expenses.single.category, ExpenseCategory.food);
    expect(expenses.single.note, 'kopi');
    expect(find.text('Logged MYR 8.50'), findsOneWidget);
    expect(find.textContaining('Spent today: MYR 8.50.'), findsNWidgets(2));

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('closeDayTask-a')),
        matching: find.byType(Checkbox),
      ),
    );
    await settle(tester);
    expect((await data.items.getById('a'))!.done, isTrue);
    expect(find.byKey(const ValueKey('closeDayTomorrow')), findsOneWidget);
  });

  testWidgets('no Close-the-day button before 18:00', (tester) async {
    final data = await eveningData();
    await pumpSelaApp(
      tester,
      data: data,
      clock: FakeClock(monday.toDateTime(17 * 60 + 59)),
    );
    await settle(tester);
    expect(find.byKey(const ValueKey('closeDayButton')), findsNothing);
  });

  testWidgets('tapping the evening notification opens the sheet', (
    tester,
  ) async {
    useTallScreen(tester);
    final notifications = FakeNotificationScheduler();
    await pumpSelaApp(
      tester,
      data: await eveningData(),
      clock: FakeClock(monday.toDateTime(9 * 60)),
      notifications: notifications,
    );
    await settle(tester);
    await tester.tap(find.text('More'));
    await settle(tester);

    notifications.tap(NotificationPayload.today);
    await settle(tester);
    expect(find.byKey(const ValueKey('weekLabel')), findsOneWidget);
    expect(find.text('Close the day'), findsNothing);

    notifications.tap(NotificationPayload.closeDay);
    await settle(tester);
    expect(find.text('Close the day'), findsOneWidget);
  });

  testWidgets('a launch from the evening notification opens the sheet', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpSelaApp(
      tester,
      data: await eveningData(),
      clock: evening(),
      notifications: FakeNotificationScheduler(
        launch: NotificationPayload.closeDay,
      ),
    );
    await settle(tester);
    expect(find.text('Close the day'), findsOneWidget);
  });

  testWidgets('plans on start and re-plans 2 s after a change', (tester) async {
    final notifications = FakeNotificationScheduler();
    final data = await eveningData();
    await pumpSelaApp(
      tester,
      data: data,
      clock: FakeClock(monday.toDateTime(9 * 60)),
      notifications: notifications,
    );
    await settle(tester);
    expect(notifications.plans, hasLength(1));
    final first = notifications.current;
    // Task b at 14:00 today; tomorrow summary tonight at 22:00.
    expect(
      first.where((n) => n.channel == NotificationChannel.tasks).first.at,
      monday.toDateTime(14 * 60),
    );
    expect(
      first.any(
        (n) =>
            n.at == monday.toDateTime(22 * 60) &&
            n.payload == NotificationPayload.closeDay,
      ),
      isTrue,
    );

    await data.items.save(task('new', startAt: monday.toDateTime(16 * 60)));
    await data.items.save(task('new2', startAt: monday.toDateTime(17 * 60)));
    await tester.pump(const Duration(seconds: 1));
    expect(notifications.plans, hasLength(1));
    await tester.pump(ReminderSync.debounce);
    expect(notifications.plans, hasLength(2));
    expect(
      notifications.current.where(
        (n) => n.channel == NotificationChannel.tasks,
      ),
      hasLength(3),
    );
  });

  testWidgets('nothing is scheduled before onboarding is done', (tester) async {
    final notifications = FakeNotificationScheduler();
    await pumpSelaApp(tester, data: FakeData(), notifications: notifications);
    await settle(tester);
    expect(notifications.plans.single, isEmpty);
  });
}
