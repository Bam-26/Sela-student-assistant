import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';

import '../../helpers/fake_data.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

final _list = find.byType(Scrollable).first;

void main() {
  testWidgets('edits name, study days, theme and language', (tester) async {
    final data = FakeData(
      settings: const AppSettings(name: 'Bea', onboardingDone: true),
    );
    await data.schedule.saveSemester(Sample.semester());
    await pumpSelaApp(tester, data: data);
    await tester.tap(find.text('More'));
    await _settle(tester);
    await tester.tap(find.text('Settings'));
    await _settle(tester);

    expect(find.text('Bea'), findsOneWidget);
    expect(find.text('Sept 2026'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settingsName')));
    await _settle(tester);
    await tester.enterText(find.byKey(const ValueKey('nameField')), ' Gartt ');
    await tester.tap(find.byKey(const ValueKey('nameSave')));
    await _settle(tester);
    expect((await data.settings.load()).name, 'Gartt');
    expect(find.text('Gartt'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('studyDay-6')));
    await tester.pump();
    expect((await data.settings.load()).studyDays, {1, 2, 3, 4, 5, 6});

    await tester.scrollUntilVisible(find.text('USD'), 200, scrollable: _list);
    await tester.tap(find.text('USD'));
    await tester.pump();
    expect((await data.settings.load()).currency, 'USD');

    await tester.scrollUntilVisible(find.text('Dark'), 200, scrollable: _list);
    await tester.tap(find.text('Dark'));
    await _settle(tester);
    expect((await data.settings.load()).themeMode, AppThemeMode.dark);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('lang-id')),
      200,
      scrollable: _list,
    );
    await tester.tap(find.byKey(const ValueKey('lang-id')));
    await _settle(tester);
    expect((await data.settings.load()).locale, 'id');
  });
}
