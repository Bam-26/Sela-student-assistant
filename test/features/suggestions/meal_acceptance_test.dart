import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/domain/engines/free_slot_finder.dart';
import 'package:sela/domain/engines/suggestion_engine.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/features/suggestions/providers.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_data.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'Settings switches meal/rest suggestions off and on while retaining tasks',
    (tester) async {
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      final now = DateTime(2026, 12, 2, 11, 30);
      await data.items.save(
        Item(
          id: 'meeting',
          type: ItemType.event,
          title: 'Meeting',
          startAt: DateTime(2026, 12, 2, 11, 50),
          endAt: DateTime(2026, 12, 2, 12),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await data.items.save(
        Item(
          id: 'task',
          type: ItemType.task,
          title: 'Read',
          createdAt: now,
          updatedAt: now,
        ),
      );
      await pumpSelaApp(tester, data: data, clock: FakeClock(now));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      final container = ProviderScope.containerOf(
        tester.element(find.byKey(const ValueKey('smartInputField'))),
      );
      List<Suggestion> suggestions() =>
          container.read(suggestionsProvider).requireValue;
      expect(suggestions().any((s) => s.kind == SuggestionKind.meal), isTrue);
      expect(suggestions().any((s) => s.kind == SuggestionKind.rest), isTrue);
      await openSecondaryPage(tester, 'Settings');
      final toggle = find.byKey(const ValueKey('settingsGotIt'));
      await tester.scrollUntilVisible(
        toggle,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(tester.element(toggle), alignment: .5);
      await tester.pump();
      await tester.tap(toggle);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect((await data.settings.load()).mealRestSuggestionsEnabled, isFalse);
      expect(
        suggestions().every((s) => s.kind == SuggestionKind.doTask),
        isTrue,
      );
      expect(suggestions().any((s) => s.item?.id == 'task'), isTrue);
      await tester.tap(toggle);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect((await data.settings.load()).mealRestSuggestionsEnabled, isTrue);
      expect(suggestions().any((s) => s.kind == SuggestionKind.meal), isTrue);
      expect(suggestions().any((s) => s.kind == SuggestionKind.rest), isTrue);
      expect(await data.items.getAll(), hasLength(2));
    },
  );

  testWidgets(
    'Got it schedules lunch and repeated acceptance cannot duplicate it',
    (tester) async {
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      final clock = FakeClock(DateTime(2026, 12, 2, 12));
      await pumpSelaApp(tester, data: data, clock: clock);
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      final container = ProviderScope.containerOf(
        tester.element(find.byKey(const ValueKey('smartInputField'))),
      );
      final s = container
          .read(suggestionsProvider)
          .requireValue
          .firstWhere((s) => s.kind == SuggestionKind.meal);
      final action = find.byKey(const ValueKey('selaCardPut'));
      await tester.ensureVisible(action);
      await tester.pump();
      await tester.tap(action);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      final first = (await data.items.getAll()).single;
      expect(first.type, ItemType.event);
      expect(first.title, 'Lunch');
      expect(
        first.startAt,
        DateTime(2026, 12, 2, s.startMinutes ~/ 60, s.startMinutes % 60),
      );
      expect(first.endAt!.difference(first.startAt!).inMinutes, s.needsMinutes);
      final again = await container.read(suggestionActionsProvider).putHere(s);
      expect(again, first);
      expect(await data.items.getAll(), [first]);
      expect(
        container
            .read(suggestionsProvider)
            .requireValue
            .where((s) => s.meal == MealType.lunch),
        isEmpty,
      );
      final shifted = Suggestion(
        slot: MinuteRange(s.startMinutes + 30, 840),
        window: MinuteRange(s.startMinutes + 30, 840),
        startMinutes: s.startMinutes + 30,
        kind: SuggestionKind.meal,
        reason: SuggestionReason.mealTime,
        needsMinutes: 30,
        meal: MealType.lunch,
      );
      expect(
        await container.read(suggestionActionsProvider).putHere(shifted),
        first,
      );
      expect(await data.items.getAll(), [first]);
      expect(await data.feedback.getAll(), hasLength(1));
      clock.set(DateTime(2026, 12, 2, 18));
      container.read(nowProvider.notifier).refresh();
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(
        container
            .read(suggestionsProvider)
            .requireValue
            .any((s) => s.meal == MealType.dinner),
        isTrue,
      );
      clock.set(DateTime(2026, 12, 3, 12));
      container.read(nowProvider.notifier).refresh();
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(
        container
            .read(suggestionsProvider)
            .requireValue
            .any((s) => s.meal == MealType.lunch),
        isTrue,
      );
    },
  );

  testWidgets('legacy Lunch events prevent a further Lunch suggestion', (
    tester,
  ) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    for (final start in [760, 790]) {
      final at = DateTime(2026, 12, 2, start ~/ 60, start % 60);
      await data.items.save(
        Item(
          id: 'sela-2026-12-02-meal-$start',
          type: ItemType.event,
          title: 'Renamed meal',
          startAt: at,
          endAt: at.add(const Duration(minutes: 30)),
          createdAt: at,
          updatedAt: at,
        ),
      );
    }
    await pumpSelaApp(
      tester,
      data: data,
      clock: FakeClock(DateTime(2026, 12, 2, 12, 11)),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    final container = ProviderScope.containerOf(
      tester.element(find.byKey(const ValueKey('smartInputField'))),
    );
    expect(
      container
          .read(suggestionsProvider)
          .requireValue
          .where((s) => s.meal == MealType.lunch),
      isEmpty,
    );
    expect(await data.items.getAll(), hasLength(2));
    final moved = (await data.items.getAll()).first.copyWith(
      startAt: DateTime(2026, 12, 3, 12),
    );
    expect(scheduledMealType(moved, const LocalDate(2026, 12, 2)), isNull);
    expect(
      scheduledMealType(moved, const LocalDate(2026, 12, 3)),
      MealType.lunch,
    );
  });
}
