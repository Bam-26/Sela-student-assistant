import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/event_recurrence.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/task_repeat.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/features/items/widgets/item_editor_sheet.dart';
import 'package:sela/features/wishlist/widgets/wish_editor_sheet.dart';

import '../helpers/fake_clock.dart';
import '../helpers/fake_data.dart';
import '../helpers/pump_app.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  for (final fromMenu in [false, true]) {
    for (final only in [false, true]) {
      testWidgets(
        'event scope only=$only menu=$fromMenu uses selected occurrence and Undo',
        (tester) async {
          tester.view.physicalSize = const Size(360, 1000);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final now = DateTime(2026, 12, 2, 10);
          final item = Item(
            id: 'event',
            type: ItemType.event,
            title: 'Meeting',
            createdAt: now,
            updatedAt: now,
            startAt: now,
            endAt: now.add(const Duration(hours: 1)),
            repeat: const TaskRepeat(
              kind: RepeatKind.daily,
              anchor: LocalDate(2026, 12, 2),
              until: LocalDate(2026, 12, 6),
            ),
          );
          final selected = eventInstances(
            item,
            const LocalDate(2026, 12, 4),
            const LocalDate(2026, 12, 5),
          ).single;
          final data = FakeData(
            settings: const AppSettings(onboardingDone: true),
          );
          await data.items.save(item);
          await pumpSelaApp(
            tester,
            data: data,
            clock: FakeClock(DateTime(2026, 12, 4, 9)),
          );
          final context = tester.element(
            find.byKey(const ValueKey('smartInputField')),
          );
          if (fromMenu) {
            await tester.longPress(find.text('Meeting').first);
            await settle(tester);
            await tester.tap(find.byKey(const ValueKey('menu-delete')));
          } else {
            unawaited(showItemEditor(context, item: selected));
            await settle(tester);
            final delete = find.byKey(const ValueKey('itemDelete'));
            await tester.ensureVisible(delete);
            await tester.tap(delete);
          }
          await settle(tester);
          expect(find.text('Delete repeating event?'), findsOneWidget);
          await tester.tap(
            find.byKey(ValueKey(only ? 'deleteOccurrence' : 'deleteFollowing')),
          );
          await settle(tester);
          final dates = [
            for (final saved in await data.items.getAll())
              for (final occurrence in eventInstances(
                saved,
                const LocalDate(2026, 12, 2),
                const LocalDate(2026, 12, 8),
              ))
                occurrence.startAt!.day,
          ]..sort();
          expect(dates, only ? [2, 3, 5, 6] : [2, 3]);
          await tester.tap(find.text('Undo'));
          await settle(tester);
          expect(await data.items.getAll(), [item]);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  for (final type in ItemType.values) {
    testWidgets('$type has editor Delete and Undo', (tester) async {
      tester.view.physicalSize = const Size(360, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final now = DateTime(2026, 12, 2, 10);
      final item = Item(
        id: 'delete',
        type: type,
        title: 'Delete this item',
        createdAt: now,
        updatedAt: now,
        startAt: type == ItemType.event ? now : null,
        endAt: type == ItemType.event
            ? now.add(const Duration(hours: 1))
            : null,
        repeat: type == ItemType.event
            ? const TaskRepeat(
                kind: RepeatKind.daily,
                anchor: LocalDate(2026, 12, 2),
              )
            : null,
      );
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      await data.items.save(item);
      await pumpSelaApp(tester, data: data);
      final context = tester.element(
        find.byKey(const ValueKey('smartInputField')),
      );
      if (type == ItemType.someday) {
        unawaited(showWishEditor(context, item: item));
      } else {
        unawaited(showItemEditor(context, item: item));
      }
      await settle(tester);
      final delete = find.byKey(const ValueKey('itemDelete'));
      await tester.ensureVisible(delete);
      await tester.tap(delete);
      await settle(tester);
      if (type == ItemType.event) {
        await tester.tap(find.byKey(const ValueKey('deleteFollowing')));
        await settle(tester);
      }
      if (type == ItemType.someday) {
        await tester.tap(find.byKey(const ValueKey('wishDeleteConfirm')));
        await settle(tester);
      }
      expect(await data.items.getById(item.id), isNull);
      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(await data.items.getById(item.id), item);
      expect(tester.takeException(), isNull);
    });
  }
}
