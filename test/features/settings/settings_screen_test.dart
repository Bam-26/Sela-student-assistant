import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/domain/entities/app_settings.dart';

import '../../helpers/fake_data.dart';
import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

final _list = find.byType(Scrollable).first;

void main() {
  testWidgets(
    'denied permission leaves notifications off and cancels reminders',
    (tester) async {
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      final notifications = FakeNotificationScheduler(grantOnRequest: false);
      await pumpSelaApp(tester, data: data, notifications: notifications);
      await openSecondaryPage(tester, 'Settings');
      final toggle = find.byKey(const ValueKey('notifPermission'));
      await tester.scrollUntilVisible(toggle, 200, scrollable: _list);
      await Scrollable.ensureVisible(tester.element(toggle), alignment: .5);
      await tester.pump();
      await tester.tap(toggle);
      await _settle(tester);
      expect(notifications.permissionRequests, 1);
      expect((await data.settings.load()).notificationsEnabled, isFalse);
      expect(notifications.current, isEmpty);
      expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    },
  );

  testWidgets('edits name, study days and theme; no language choice', (
    tester,
  ) async {
    final data = FakeData(
      settings: const AppSettings(name: 'Bea', onboardingDone: true),
    );
    await data.schedule.saveSemester(Sample.semester());
    await pumpSelaApp(tester, data: data);
    await openTodayMenu(tester);
    await _settle(tester);
    await tester.ensureVisible(find.text('Settings'));
    await tester.pump();
    await tester.tap(find.text('Settings'));
    await _settle(tester);

    expect(find.text('Bea'), findsOneWidget);
    expect(find.text('Sept 2026'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('settingsName')));

    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('settingsName')));
    await _settle(tester);
    await tester.enterText(find.byKey(const ValueKey('nameField')), ' Gartt ');
    await tester.ensureVisible(find.byKey(const ValueKey('nameSave')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('nameSave')));
    await _settle(tester);
    expect((await data.settings.load()).name, 'Gartt');
    expect(find.text('Gartt'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('studyDay-6')));

    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('studyDay-6')));
    await tester.pump();
    expect((await data.settings.load()).studyDays, {1, 2, 3, 4, 5, 6});

    await tester.scrollUntilVisible(find.text('SGD'), 200, scrollable: _list);
    await tester.ensureVisible(find.text('SGD'));
    await tester.pump();
    await tester.tap(find.text('SGD'));
    await tester.pump();
    expect((await data.settings.load()).currency, 'SGD');

    await tester.scrollUntilVisible(find.text('Dark'), -200, scrollable: _list);
    await tester.ensureVisible(find.text('Dark'));
    await tester.pump();
    await tester.tap(find.text('Dark'));
    await _settle(tester);
    expect((await data.settings.load()).themeMode, AppThemeMode.dark);

    expect(
      find.byKey(const ValueKey('lang-id'), skipOffstage: false),
      findsNothing,
    );
  });

  Future<void> openAiSetting(WidgetTester tester) async {
    await openTodayMenu(tester);
    await _settle(tester);
    await tester.ensureVisible(find.text('Settings'));
    await tester.pump();
    await tester.tap(find.text('Settings'));
    await _settle(tester);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settingsAi')),
      200,
      scrollable: _list,
    );
  }

  testWidgets('AI not configured: status text, toggle still saves', (
    tester,
  ) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    // No text AI provider is configured in this test (DisabledAiService).
    await pumpSelaApp(tester, data: data);
    await openAiSetting(tester);
    expect(find.text('No AI yet — add a key in AI & Voice'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('settingsAi')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('settingsAi')));
    await _settle(tester);
    expect((await data.settings.load()).aiEnabled, isFalse);
    expect(find.text('No AI yet — add a key in AI & Voice'), findsOneWidget);
  });

  testWidgets('AI configured: ready ↔ off', (tester) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await pumpSelaApp(
      tester,
      data: data,
      overrides: [aiServiceProvider.overrideWithValue(FakeAiService())],
    );
    await openAiSetting(tester);
    expect(find.text('Ready — AI helps with tricky lines'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('settingsAi')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('settingsAi')));
    await _settle(tester);
    expect(
      find.text('Off — Sela only uses the offline parser'),
      findsOneWidget,
    );
    expect((await data.settings.load()).aiEnabled, isFalse);
  });

  testWidgets('notifications: permission, briefing times, class reminder', (
    tester,
  ) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    final notifications = FakeNotificationScheduler();
    await pumpSelaApp(tester, data: data, notifications: notifications);
    await openTodayMenu(tester);
    await _settle(tester);
    await tester.ensureVisible(find.text('Settings'));
    await tester.pump();
    await tester.tap(find.text('Settings'));
    await _settle(tester);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('notifPermission')),
      200,
      scrollable: _list,
    );
    expect(find.text('Notifications are off'), findsOneWidget);
    await Scrollable.ensureVisible(
      tester.element(find.byKey(const ValueKey('notifPermission'))),
      alignment: .5,
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('notifPermission')));
    await _settle(tester);
    expect(notifications.permissionRequests, 1);
    expect(find.text('Notifications are on'), findsOneWidget);
    expect((await data.settings.load()).notificationsEnabled, isTrue);
    expect(notifications.current, isNotEmpty);
    final notificationToggle = find.byKey(const ValueKey('notifPermission'));
    await tester.tap(notificationToggle);
    await _settle(tester);
    expect((await data.settings.load()).notificationsEnabled, isFalse);
    expect(notifications.current, isEmpty);
    await tester.tap(notificationToggle);
    await _settle(tester);
    expect((await data.settings.load()).notificationsEnabled, isTrue);
    expect(notifications.permissionRequests, 1);
    expect(notifications.current, isNotEmpty);

    expect(find.text('Morning briefing'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('settingsMorning')),
        matching: find.text('07:00'),
      ),
      findsOneWidget,
    );
    expect(find.text('22:00'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('reminder-30')),
      200,
      scrollable: _list,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('reminder-30')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('reminder-30')));
    await _settle(tester);
    expect((await data.settings.load()).classReminderMinutes, 30);
    await tester.ensureVisible(find.byKey(const ValueKey('reminder-0')));
    await _settle(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('reminder-0')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('reminder-0')));
    await _settle(tester);
    expect((await data.settings.load()).classReminderMinutes, 0);
  });
}
