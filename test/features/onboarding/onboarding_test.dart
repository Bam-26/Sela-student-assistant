import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/core/router.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/features/briefing/providers.dart';
import 'package:sela/features/onboarding/screens/onboarding_screen.dart';

import '../../helpers/fake_data.dart';
import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';

final _fixture = File('test/fixtures/xmum_timetable_202609.html')
    .readAsStringSync();

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('onboardingNext')));
  await _settle(tester);
}

void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  test('gate: unknown stays, not done → onboarding, done leaves the gate', () {
    expect(onboardingRedirect(null, AppRoutes.splash), isNull);
    expect(onboardingRedirect(false, AppRoutes.today), AppRoutes.onboarding);
    expect(onboardingRedirect(false, AppRoutes.onboarding), isNull);
    expect(onboardingRedirect(true, AppRoutes.splash), AppRoutes.today);
    expect(onboardingRedirect(true, AppRoutes.onboarding), AppRoutes.today);
    expect(onboardingRedirect(true, AppRoutes.money), isNull);
  });

  testWidgets('finished onboarding boots straight to Today', (tester) async {
    await pumpSelaApp(tester);
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.text('Morning!'), findsOneWidget);
  });

  testWidgets('happy path: import fixture, Saturday added, saved', (
    tester,
  ) async {
    _useTallScreen(tester);
    final data = FakeData();
    final picker = FakeTimetableFilePicker(_fixture);
    final notifications = FakeNotificationScheduler();
    await pumpSelaApp(
      tester,
      data: data,
      notifications: notifications,
      overrides: [timetableFilePickerProvider.overrideWithValue(picker)],
    );
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text("Hi, I'm Sela, your personal assistant!"), findsOneWidget);

    await _next(tester); // welcome
    await tester.enterText(
      find.byKey(const ValueKey('onboardingName')),
      'Gartt',
    );
    expect(find.text('A bit about you'), findsOneWidget);
    expect(find.byKey(const ValueKey('studyDay-6')), findsOneWidget);
    await _next(tester); // about you

    expect(find.text('Your semester'), findsOneWidget);
    final mondayLabel = find.text('Monday of week 1');
    final weeksLabel = find.text('Number of weeks');
    final dateBox = find.byKey(const ValueKey('semesterWeek1'));
    final weeksBox = find.byKey(const ValueKey('semesterWeekCount'));
    expect(tester.getSize(dateBox), tester.getSize(weeksBox));
    expect(tester.getCenter(mondayLabel).dy, tester.getCenter(weeksLabel).dy);
    expect(tester.getCenter(mondayLabel).dx, tester.getCenter(dateBox).dx);
    expect(tester.getCenter(weeksLabel).dx, tester.getCenter(weeksBox).dx);
    await tester.tap(find.text('More'));
    await _settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('semesterName')),
      'Sept 2026',
    );
    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('importXmum')));
    await _settle(tester);
    expect(picker.calls, 1);
    expect(find.text('Found 8 classes'), findsOneWidget);
    expect(find.textContaining('SWE403 · Technology'), findsWidgets);
    await tester.scrollUntilVisible(
      find.textContaining('SWE407'),
      200,
      scrollable: find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.textContaining('SWE407'), findsOneWidget);
    expect(find.textContaining('Sat 09:00–15:00 · Venue TBC'), findsOneWidget);
    await tester.tap(find.text('Import'));
    await _settle(tester);
    expect(
      find.text('Saturday classes found — added Saturday to your study days'),
      findsOneWidget,
    );
    expect(find.text('5 courses, 8 classes'), findsOneWidget);

    await _next(tester); // semester + timetable
    // The last step: briefings, inspiration, currency and notifications.
    expect(find.text('Step 4 of 4'), findsOneWidget);
    expect(find.text('Last touches'), findsOneWidget);
    expect(find.text('Morning briefing'), findsOneWidget);
    final switchTile = find.byKey(const ValueKey('onboardingNotifications'));
    expect(tester.widget<SwitchListTile>(switchTile).value, isFalse);
    expect(notifications.permissionRequests, 0);
    await tester.tap(switchTile);
    await _settle(tester);
    expect(notifications.permissionRequests, 1);
    expect(tester.widget<SwitchListTile>(switchTile).value, isTrue);
    expect(find.text('Currency'), findsOneWidget);
    expect(find.text('USD'), findsNothing);
    await tester.ensureVisible(find.text('SGD'));
    await tester.tap(find.text('SGD'));
    await _settle(tester);
    expect(await data.expenses.getAll(), isEmpty);
    await tester.tap(find.text("Let's go!"));
    await _settle(tester);
    await _settle(tester);

    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.text('Morning, Gartt!'), findsOneWidget);

    final settings = await data.settings.load();
    expect(settings.onboardingDone, isTrue);
    expect(settings.notificationsEnabled, isTrue);
    expect(settings.name, 'Gartt');
    // Finishing only applies the plan. The permission was requested above.
    expect(notifications.permissionRequests, 1);
    await tester.pump(ReminderSync.debounce);
    expect(notifications.current, isNotEmpty);
    expect(settings.studyDays, {1, 2, 3, 4, 5, 6});
    expect(settings.currency, 'SGD');
    // Not asked in onboarding any more: Money's own switch sets it.
    expect(settings.moneyPeriod, MoneyPeriod.week);
    expect(settings.activeStartMinutes, const AppSettings().activeStartMinutes);

    final semester = (await data.schedule.getActiveSemester())!;
    expect(semester.name, 'Sept 2026');
    expect(semester.week1Monday, const LocalDate(2026, 10, 19));
    expect(semester.weekCount, 14);
    expect(await data.schedule.getCourses(), hasLength(5));
    final sessions = await data.schedule.getSessions(semesterId: semester.id);
    expect(sessions, hasLength(8));
    expect(sessions.where((s) => s.weekday == 6).single.startMinutes, 9 * 60);
  });

  for (final enable in [false, true]) {
    testWidgets(
      enable
          ? 'denying notification permission completes setup with notifications off'
          : 'choosing notifications off survives Back and skips system permission',
      (tester) async {
        _useTallScreen(tester);
        final data = FakeData();
        final notifications = FakeNotificationScheduler(grantOnRequest: false);
        await pumpSelaApp(tester, data: data, notifications: notifications);
        for (var i = 0; i < 3; i++) {
          await _next(tester);
        }
        final toggle = find.byKey(const ValueKey('onboardingNotifications'));
        expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
        expect(notifications.permissionRequests, 0);
        if (enable) {
          await tester.tap(toggle);
          await _settle(tester);
        }
        expect(notifications.permissionRequests, enable ? 1 : 0);
        // Back to the semester and forward again: the switch stays off.
        await tester.tap(find.byKey(const ValueKey('onboardingBack')));
        await _settle(tester);
        await _next(tester); // back to Last touches
        expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
        await _next(tester); // finish
        await _settle(tester);
        await tester.pump(ReminderSync.debounce);

        final settings = await data.settings.load();
        expect(settings.onboardingDone, isTrue);
        expect(settings.notificationsEnabled, isFalse);
        expect(notifications.permissionRequests, enable ? 1 : 0);
        expect(notifications.current, isEmpty);
        expect(find.byType(OnboardingScreen), findsNothing);
      },
    );
  }

  testWidgets('skip timetable, back works, file with no classes is reported', (
    tester,
  ) async {
    _useTallScreen(tester);
    final data = FakeData();
    await pumpSelaApp(
      tester,
      data: data,
      overrides: [
        timetableFilePickerProvider.overrideWithValue(
          FakeTimetableFilePicker('<p>nothing</p>'),
        ),
      ],
    );
    for (var i = 0; i < 3; i++) {
      await _next(tester);
    }
    await tester.tap(find.text('Back'));
    await _settle(tester);
    expect(find.text('Your semester'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('importXmum')));
    await _settle(tester);
    expect(
      find.text("I couldn't find any classes in this file."),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('onboardingSkip')));
    await _settle(tester);
    await _next(tester); // Last touches → finish
    await _settle(tester);
    final settings = await data.settings.load();
    expect(settings.onboardingDone, isTrue);
    expect(settings.moneyPeriod, MoneyPeriod.week);
    expect(settings.studyDays, AppSettings.defaultStudyDays);
    expect(await data.schedule.getCourses(), isEmpty);
    expect((await data.schedule.getActiveSemester())!.name, 'This semester');
  });
}
