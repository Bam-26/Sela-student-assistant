import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/class_exception.dart';
import 'package:sela/domain/entities/expense.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/planned_notification.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/features/briefing/providers.dart';
import 'package:sela/features/calendar/screens/day_screen.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_data.dart';
import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';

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

/// Tuesday 20 Oct: SWE403 at 08:00, cancelled that day.
Future<FakeData> tuesdaySchedule() async {
  final data = FakeData(settings: const AppSettings(onboardingDone: true));
  final s = data.schedule;
  await s.saveSemester(Sample.semester());
  await s.saveCourse(Sample.course());
  await s.saveSession(Sample.session(weekday: 2));
  await s.saveException(
    const ClassException(
      id: 'x-1',
      sessionId: 'session-1',
      courseId: 'course-swe403',
      date: tuesday,
      kind: ClassExceptionKind.cancelled,
    ),
  );
  return data;
}

FakeClock evening() => FakeClock(monday.toDateTime(20 * 60));

void main() {
  Future<void> openSheet(WidgetTester tester, FakeData data) async {
    await pumpSelaApp(tester, data: data, clock: evening());
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('closeDayButton')));
    await settle(tester);
  }

  String? textOf(WidgetTester tester, String key) =>
      tester.widget<Text>(find.byKey(ValueKey(key))).data;

  testWidgets('Close the day moves unfinished tasks to tomorrow', (
    tester,
  ) async {
    useTallScreen(tester);
    final data = await eveningData();
    await openSheet(tester, data);
    expect(find.text('Close the day'), findsOneWidget);
    expect(textOf(tester, 'closeDayDate'), 'Mon, Oct 19');
    expect(find.byKey(const ValueKey('closeDayTask-a')), findsOneWidget);
    expect(find.byKey(const ValueKey('closeDayTask-b')), findsOneWidget);
    expect(find.byKey(const ValueKey('closeDayTask-c')), findsOneWidget);
    expect(find.byKey(const ValueKey('closeDayTask-later')), findsNothing);
    expect(find.textContaining('No spending logged'), findsNothing);
    expect(find.textContaining('tasks done'), findsNothing);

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
    // The list of tomorrow now has them as separate rows.
    expect(find.byKey(const ValueKey('closeDayRow-a')), findsOneWidget);
    expect(find.byKey(const ValueKey('closeDayRow-b')), findsOneWidget);
    expect(find.text('Due tomorrow'), findsWidgets);
  });

  testWidgets('quick expense adds a row and keeps the keyboard', (
    tester,
  ) async {
    useTallScreen(tester);
    final data = await eveningData();
    await openSheet(tester, data);
    expect(textOf(tester, 'closeDaySpendTotal'), 'RM0.00');
    final field = find.byKey(const ValueKey('closeDaySpend'));

    await tester.enterText(field, 'kopi');
    await tester.tap(find.byKey(const ValueKey('closeDaySpendAdd')));
    await settle(tester);
    expect(find.text('How much did you spend?'), findsOneWidget);
    expect(await data.expenses.getAll(), isEmpty);

    await tester.enterText(field, 'kopi 8.5');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    final expenses = await data.expenses.getAll();
    expect(expenses.single.amountMinor, 850);
    expect(expenses.single.category, ExpenseCategory.food);
    expect(expenses.single.note, 'kopi');
    expect(textOf(tester, 'closeDaySpendTotal'), 'RM8.50');
    expect(
      find.byKey(ValueKey('closeDaySpend-${expenses.single.id}')),
      findsOneWidget,
    );
    expect(find.text('How much did you spend?'), findsNothing);
    final input = tester.widget<TextField>(field);
    expect(input.controller!.text, isEmpty);
    expect(input.focusNode!.hasFocus, isTrue);
  });

  testWidgets('spending shows 3 rows, then "+n more"', (tester) async {
    useTallScreen(tester);
    final data = await eveningData();
    for (var i = 0; i < 5; i++) {
      await data.expenses.save(
        Sample.expense(
          id: 'e$i',
          amountMinor: 100,
          spentAt: monday.toDateTime(9 * 60 + i),
        ),
      );
    }
    await data.expenses.save(
      Sample.expense(id: 'old', spentAt: monday.addDays(-1).toDateTime()),
    );
    await openSheet(tester, data);
    expect(find.byKey(const ValueKey('closeDaySpend-e4')), findsOneWidget);
    expect(find.byKey(const ValueKey('closeDaySpend-e2')), findsOneWidget);
    expect(find.byKey(const ValueKey('closeDaySpend-e1')), findsNothing);
    expect(textOf(tester, 'closeDaySpendMore'), '+2 more');
    expect(textOf(tester, 'closeDaySpendTotal'), 'RM5.00');
  });

  testWidgets('an empty evening reads light', (tester) async {
    useTallScreen(tester);
    await openSheet(
      tester,
      FakeData(settings: const AppSettings(onboardingDone: true)),
    );
    expect(find.byKey(const ValueKey('closeDayNoTasks')), findsOneWidget);
    expect(
      find.text('Nothing on your list today. Enjoy the quiet!'),
      findsOneWidget,
    );
    expect(find.text('Free day tomorrow. Rest up!'), findsOneWidget);
    expect(find.byKey(const ValueKey('closeDayMoveAll')), findsNothing);
    expect(find.byKey(const ValueKey('closeDaySeeTomorrow')), findsNothing);
  });

  testWidgets('tomorrow lists classes and events, and fits 360 dp at 1.3', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final data = await tuesdaySchedule();
    await data.items.save(
      Item(
        id: 'ev',
        type: ItemType.event,
        title: 'Club meeting',
        location: 'Hall B',
        startAt: tuesday.toDateTime(9 * 60),
        createdAt: DateTime(2026, 10, 18),
        updatedAt: DateTime(2026, 10, 18),
      ),
    );
    await openSheet(tester, data);

    expect(find.text('SWE403 · Data Mining'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);
    expect(find.text('Club meeting'), findsOneWidget);
    expect(find.text('Hall B'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tomorrow stops at 6 rows; "See tomorrow" opens that day', (
    tester,
  ) async {
    useTallScreen(tester);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    for (var i = 0; i < 8; i++) {
      await data.items.save(
        task('t$i', startAt: tuesday.toDateTime((9 + i) * 60)),
      );
    }
    await openSheet(tester, data);
    expect(find.byKey(const ValueKey('closeDayRow-t5')), findsOneWidget);
    expect(find.byKey(const ValueKey('closeDayRow-t6')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('closeDaySeeTomorrow')));
    await settle(tester);
    expect(find.text('Close the day'), findsNothing);
    expect(find.byType(DayScreen), findsOneWidget);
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
