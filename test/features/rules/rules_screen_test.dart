import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/rules_doc.dart';

import '../../helpers/fake_data.dart';
import '../../helpers/pump_app.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> openRules(WidgetTester tester) async {
  await tester.tap(
    find.text(tester.any(find.text('More')) ? 'More' : 'Lainnya'),
  );
  await settle(tester);
  await tester.tap(
    find.text(tester.any(find.text('My Rules')) ? 'My Rules' : 'Aturan Saya'),
  );
  await settle(tester);
}

void main() {
  testWidgets('first open prefills the SPEC examples with ✓ chips', (
    tester,
  ) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await pumpSelaApp(tester, data: data);
    await openRules(tester);

    expect(find.text('Min 2h for: paper, report'), findsOneWidget);
    expect(find.text('No meal ideas in gaps of 1h or less'), findsOneWidget);
    expect(find.text('No study suggestions after 22:00'), findsOneWidget);
    expect(find.text('Sela understood 3 of 3 lines'), findsOneWidget);
    final saved = await data.rules.load();
    expect(saved!.markdown, contains('at least 2 hours'));
  });

  testWidgets('editing saves; preview shows understood and plain lines', (
    tester,
  ) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.rules.save(
      RulesDoc(markdown: '- old rule', updatedAt: DateTime(2026, 10, 1)),
    );
    await pumpSelaApp(tester, data: data, locale: const Locale('id'));
    await openRules(tester);
    expect(find.text('Sela paham 0 dari 1 baris'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('rulesToggle')));
    await settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('rulesBody')),
      '- jangan suggest belajar setelah jam 10 malam\n- aku suka kopi',
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(
      (await data.rules.load())!.markdown,
      contains('setelah jam 10 malam'),
    );

    await tester.tap(find.byKey(const ValueKey('rulesToggle')));
    await settle(tester);
    expect(find.text('Tanpa saran belajar setelah 22:00'), findsOneWidget);
    expect(find.text('Sela paham 1 dari 2 baris'), findsOneWidget);
    expect(find.byKey(const ValueKey('ruleLine1')), findsOneWidget);
  });
}
