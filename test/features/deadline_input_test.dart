import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/parsing/parse_outcome.dart';
import 'package:sela/features/input/providers.dart';

import '../helpers/fake_clock.dart';
import '../helpers/fake_data.dart';
import '../helpers/pump_app.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  testWidgets(
    'comma deadline appears in preview, saves and postpones the same task',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      await pumpSelaApp(
        tester,
        data: data,
        clock: FakeClock(DateTime(2026, 12, 2, 12)),
      );
      Future<void> enter(String text) async {
        await tester.enterText(
          find.byKey(const ValueKey('smartInputField')),
          text,
        );
        await settle(tester);
      }

      Future<void> save() async {
        final button = find.byKey(const ValueKey('previewSave'));
        await tester.ensureVisible(button);
        await tester.pump();
        await tester.tap(button);
        await settle(tester);
      }

      await enter('tugas laporan, deadline besok jam 7 pagi');
      final preview = find.byKey(const ValueKey('previewCard'));
      expect(
        find.descendant(of: preview, matching: find.text('tugas laporan')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: preview, matching: find.text('07:00')),
        findsOneWidget,
      );
      await save();
      final original = (await data.items.getAll()).single;
      expect(original.dueAt, DateTime(2026, 12, 3, 7));
      expect(original.startAt, isNull);
      await enter('tugas laporan, deadline diundur jam 9 pagi');
      await save();
      expect(
        (await data.items.getById(original.id))!.dueAt,
        DateTime(2026, 12, 3, 9),
      );
      await enter('tugas laporan deadline diundur lusa jam 5 sore');
      await save();
      final updated = (await data.items.getAll()).single;
      expect(updated.id, original.id);
      expect(updated.title, 'tugas laporan');
      expect(updated.dueAt, DateTime(2026, 12, 4, 17));
      expect(updated.startAt, isNull);
    },
  );
  testWidgets(
    'legacy trailing deadline titles match safely and ambiguous ones are rejected',
    (tester) async {
      final now = DateTime(2026, 12, 2, 12);
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      final item = Item(
        id: 'old',
        type: ItemType.task,
        title: 'Tugas laporan deadline',
        dueAt: DateTime(2026, 12, 3, 7),
        createdAt: now,
        updatedAt: now,
      );
      await data.items.save(item);
      await pumpSelaApp(tester, data: data, clock: FakeClock(now));
      await settle(tester);
      final input = ProviderScope.containerOf(
        tester.element(find.byKey(const ValueKey('smartInputField'))),
      ).read(smartInputProvider);
      expect(
        await input.save(
          await input.parseLocal('tugas laporan, deadline diundur jam 9 pagi'),
        ),
        isA<ItemOutcome>(),
      );
      expect(
        (await data.items.getAll()).single.dueAt,
        DateTime(2026, 12, 3, 9),
      );
      await data.items.save(item.copyWith(id: 'other', title: 'Tugas laporan'));
      expect(
        await input.save(
          await input.parseLocal('tugas laporan deadline diundur jam 10 pagi'),
        ),
        isA<ProblemOutcome>(),
      );
      expect(await data.items.getAll(), hasLength(2));
    },
  );
}
