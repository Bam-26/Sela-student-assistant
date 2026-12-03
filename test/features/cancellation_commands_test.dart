import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/event_recurrence.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/task_repeat.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/parsing/parse_outcome.dart';
import 'package:sela/domain/parsing/parse_result.dart';
import 'package:sela/features/input/providers.dart';

import '../helpers/fake_clock.dart';
import '../helpers/fake_data.dart';
import '../helpers/pump_app.dart';

final now = DateTime(2026, 12, 2, 11, 33);
Item party({String id = 'party', int day = 4, TaskRepeat? repeat}) => Item(
  id: id,
  type: ItemType.event,
  title: 'Party',
  startAt: DateTime(2026, 12, day, 22),
  endAt: DateTime(2026, 12, day + 1, 2),
  repeat: repeat,
  createdAt: now,
  updatedAt: now,
);
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<SmartInput> inputFor(WidgetTester tester, FakeData data) async {
  await pumpSelaApp(tester, data: data, clock: FakeClock(now));
  await settle(tester);
  return ProviderScope.containerOf(
    tester.element(find.byKey(const ValueKey('smartInputField'))),
  ).read(smartInputProvider);
}

void main() {
  testWidgets('cancelling a repeating task skips just its pending date', (
    tester,
  ) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    final task = Item(
      id: 'read',
      type: ItemType.task,
      title: 'Tugas baca',
      dueAt: DateTime(2026, 12, 4, 7),
      createdAt: now,
      updatedAt: now,
      repeat: const TaskRepeat(
        kind: RepeatKind.daily,
        anchor: LocalDate(2026, 12, 4),
      ),
    );
    await data.items.save(task);
    final input = await inputFor(tester, data);
    final result = await input.save(
      await input.parseLocal('tugas baca Jumat dibatalkan'),
    );
    expect(result, isA<ItemCancellationOutcome>());
    expect((await data.items.getById('read'))!.dueAt, DateTime(2026, 12, 5, 7));
    expect(
      await data.items.apply(
        (result as ItemCancellationOutcome).change.reversed,
      ),
      isTrue,
    );
    expect(await data.items.getById('read'), task);
  });

  testWidgets(
    'the reported cancellation requires confirmation and supports Undo',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      final event = party();
      await data.items.save(event);
      await inputFor(tester, data);
      await tester.enterText(
        find.byKey(const ValueKey('smartInputField')),
        'Party di hari jumat di cancel',
      );
      await settle(tester);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);
      expect(await data.items.getById('party'), event);
      expect(find.text('Confirm'), findsOneWidget);
      final save = find.byKey(const ValueKey('previewSave'));
      await tester.ensureVisible(save);
      await tester.pump();
      await tester.tap(save);
      await settle(tester);
      expect(await data.items.getAll(), isEmpty);
      expect(find.text('Cancelled'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(await data.items.getAll(), [event]);
    },
  );
  testWidgets(
    'date resolves same titles; missing, ambiguous and stale targets never create tasks',
    (tester) async {
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      final event = party();
      await data.items.save(event);
      await data.items.save(party(id: 'later', day: 11));
      final input = await inputFor(tester, data);
      for (final text in [
        'Party di hari jumat di cancel',
        'cancel Party on Friday',
        'Party Jumat dibatalkan',
        'Party Jumat dicancel',
      ]) {
        final parsed = await input.parseLocal(text);
        expect(parsed.cancelExisting, isTrue, reason: text);
        expect(parsed.type, ParseType.event, reason: text);
        expect(parsed.changeTarget, event, reason: text);
        expect(parsed.copyWith(title: parsed.title).cancelExisting, isTrue);
        expect(ParseResult.fromJson(parsed.toJson()).cancelExisting, isFalse);
      }
      for (final text in [
        'Party di cancel',
        'Party Sabtu di cancel',
        'Missing Jumat di cancel',
        'Party jangan di cancel',
      ]) {
        expect(
          await input.save(await input.parseLocal(text)),
          isA<ProblemOutcome>(),
          reason: text,
        );
      }
      final stale = await input.parseLocal('Party Jumat di cancel');
      await data.items.save(event.copyWith(location: 'New room'));
      expect(await input.save(stale), isA<ProblemOutcome>());
      await data.items.save(event);
      await data.items.save(party(id: 'duplicate'));
      expect(
        await input.save(await input.parseLocal('Party Jumat di cancel')),
        isA<ProblemOutcome>(),
      );
      expect(await data.items.getAll(), hasLength(3));
      expect(
        (await data.items.getAll()).every((i) => i.type == ItemType.event),
        isTrue,
      );
    },
  );
  testWidgets(
    'cancelling a repeated event preserves previous and following dates',
    (tester) async {
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      final event = party(
        repeat: const TaskRepeat(
          kind: RepeatKind.weekly,
          anchor: LocalDate(2026, 12, 4),
          weekdays: [5],
        ),
      );
      await data.items.save(event);
      final input = await inputFor(tester, data);
      final result = await input.save(
        await input.parseLocal('Party 11 Desember 2026 dibatalkan'),
      );
      expect(result, isA<ItemCancellationOutcome>());
      final instances = [
        for (final item in await data.items.getAll())
          for (final instance in eventInstances(
            item,
            const LocalDate(2026, 12, 4),
            const LocalDate(2026, 12, 19),
          ))
            instance.startAt,
      ]..sort((a, b) => a!.compareTo(b!));
      expect(instances, [
        DateTime(2026, 12, 4, 22),
        DateTime(2026, 12, 18, 22),
      ]);
      expect(
        await data.items.apply(
          (result as ItemCancellationOutcome).change.reversed,
        ),
        isTrue,
      );
      expect(await data.items.getAll(), [event]);
    },
  );
}
