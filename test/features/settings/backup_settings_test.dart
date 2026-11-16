import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/features/onboarding/screens/onboarding_screen.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_data.dart';
import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<FakeData> _data() async {
  final data = FakeData(
    settings: const AppSettings(name: 'Bea', onboardingDone: true),
  );
  await data.items.save(Sample.task());
  await data.expenses.save(Sample.expense());
  return data;
}

Future<void> _openSettingsAt(WidgetTester tester, String key) async {
  await tester.tap(find.text('More'));
  await _settle(tester);
  await tester.tap(find.text('Settings'));
  await _settle(tester);
  await tester.scrollUntilVisible(
    find.byKey(ValueKey(key)),
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await _settle(tester);
}

void main() {
  testWidgets('export shares a dated JSON backup of everything', (
    tester,
  ) async {
    final data = await _data();
    final files = FakeBackupFileService();
    await pumpSelaApp(tester, data: data, backupFiles: files);
    await _openSettingsAt(tester, 'backupExport');

    await tester.tap(find.byKey(const ValueKey('backupExport')));
    await _settle(tester);

    final (name, json) = files.shared.single;
    expect(name, 'sela-backup-2026-10-19.json');
    final doc = jsonDecode(json) as Map<String, Object?>;
    expect(doc['format'], 'sela-backup');
    expect((doc['items']! as List).single, containsPair('id', 'task-1'));
    expect((doc['expenses']! as List).single, containsPair('id', 'exp-1'));
    expect(find.text('Backup ready'), findsOneWidget);
  });

  testWidgets('import replaces all data after confirming', (tester) async {
    final source = FakeData(
      settings: const AppSettings(name: 'Imported', onboardingDone: true),
    );
    await source.expenses.save(Sample.expense(id: 'exp-2', amountMinor: 99));
    final backup = await source
        .backupService(FakeClock(DateTime(2026, 10, 1)))
        .exportJson();

    final data = await _data();
    final files = FakeBackupFileService(picked: backup);
    await pumpSelaApp(tester, data: data, backupFiles: files);
    await _openSettingsAt(tester, 'backupImport');

    // Cancel first: nothing changes.
    await tester.tap(find.byKey(const ValueKey('backupImport')));
    await _settle(tester);
    expect(find.text('Replace all data?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await _settle(tester);
    expect((await data.items.getAll()), hasLength(1));

    await tester.tap(find.byKey(const ValueKey('backupImport')));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('importConfirm-ok')));
    await _settle(tester);

    expect(await data.items.getAll(), isEmpty);
    expect((await data.expenses.getAll()).single.id, 'exp-2');
    expect((await data.settings.load()).name, 'Imported');
    expect(find.text('Backup restored'), findsOneWidget);

    // The screen shows the imported settings (settings were reloaded).
    await tester.scrollUntilVisible(
      find.text('Imported'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Imported'), findsOneWidget);
  });

  testWidgets('an invalid file is rejected and data stays', (tester) async {
    final data = await _data();
    final files = FakeBackupFileService(picked: '{"hello": "world"}');
    await pumpSelaApp(tester, data: data, backupFiles: files);
    await _openSettingsAt(tester, 'backupImport');

    await tester.tap(find.byKey(const ValueKey('backupImport')));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('importConfirm-ok')));
    await _settle(tester);

    expect(
      find.text("This file doesn't look like a Sela backup."),
      findsOneWidget,
    );
    expect(await data.items.getAll(), hasLength(1));
    expect((await data.settings.load()).name, 'Bea');
  });

  testWidgets('picking nothing does nothing', (tester) async {
    final data = await _data();
    await pumpSelaApp(tester, data: data, backupFiles: FakeBackupFileService());
    await _openSettingsAt(tester, 'backupImport');
    await tester.tap(find.byKey(const ValueKey('backupImport')));
    await _settle(tester);
    expect(find.text('Replace all data?'), findsNothing);
  });

  testWidgets('reset needs two confirmations, then onboarding starts', (
    tester,
  ) async {
    final data = await _data();
    await pumpSelaApp(tester, data: data);
    await _openSettingsAt(tester, 'resetData');

    // Backing out at the second step keeps everything.
    await tester.tap(find.byKey(const ValueKey('resetData')));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('resetConfirm1-ok')));
    await _settle(tester);
    expect(find.text('Are you really sure?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await _settle(tester);
    expect(await data.items.getAll(), hasLength(1));

    await tester.tap(find.byKey(const ValueKey('resetData')));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('resetConfirm1-ok')));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('resetConfirm2-ok')));
    await _settle(tester);

    expect(await data.items.getAll(), isEmpty);
    expect(await data.expenses.getAll(), isEmpty);
    expect(await data.settings.load(), const AppSettings());
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('about shows the version and opens the licenses', (tester) async {
    await pumpSelaApp(tester);
    await _openSettingsAt(tester, 'aboutLicenses');
    expect(find.textContaining('Version 0.1.0 (1)'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('aboutLicenses')));
    await _settle(tester);
    expect(find.byType(LicensePage), findsOneWidget);
  });
}
