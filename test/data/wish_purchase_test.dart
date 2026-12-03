@Tags(['db'])
library;

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/data/db/database.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/features/wishlist/providers.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer scope;
  final now = DateTime(2026, 12, 1, 10);
  Item wish({int? price}) => Item(
    id: 'wish',
    type: ItemType.someday,
    title: 'Keyboard',
    wishKind: WishKind.thing,
    priceMinor: price,
    priceCurrency: 'MYR',
    createdAt: now,
    updatedAt: now,
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    var id = 0;
    scope = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        idGeneratorProvider.overrideWithValue(() => 'purchase-${id++}'),
      ],
    );
    addTearDown(() async {
      scope.dispose();
      await db.close();
    });
  });

  for (final price in <int?>[null, 8500]) {
    test('purchase and Undo are atomic with price $price', () async {
      final items = scope.read(itemRepositoryProvider);
      final expenses = scope.read(expenseRepositoryProvider);
      final original = wish(price: price);
      await items.save(original);
      final actions = scope.read(wishPurchaseActionsProvider);
      final purchases = await Future.wait([
        actions.buy(original),
        actions.buy(original),
      ]);
      final purchase = purchases.whereType<WishPurchase>().single;
      expect(await items.getById(original.id), isNull);
      final entries = await expenses.getAll();
      expect(entries, hasLength(price == null ? 0 : 1));
      if (price != null) {
        expect(entries.single.amountMinor, price);
        expect(entries.single.currency, 'MYR');
      }
      expect(await actions.undo(purchase), isTrue);
      expect(await items.getById(original.id), original);
      expect(await expenses.getAll(), isEmpty);
      expect(await actions.undo(purchase), isFalse);
    });
  }

  test('expense write failure rolls back removal and permits retry', () async {
    final original = wish(price: 5000);
    final items = scope.read(itemRepositoryProvider);
    await items.save(original);
    await db.customStatement(
      "CREATE TRIGGER fail_purchase BEFORE INSERT ON expenses BEGIN SELECT RAISE(ABORT, 'purchase failure'); END",
    );
    final actions = scope.read(wishPurchaseActionsProvider);
    await expectLater(
      actions.buy(original),
      throwsA(
        predicate<Object>((e) => e.toString().contains('purchase failure')),
      ),
    );
    expect(await items.getById(original.id), original);
    expect(await scope.read(expenseRepositoryProvider).getAll(), isEmpty);
    await db.customStatement('DROP TRIGGER fail_purchase');
    expect(await actions.buy(original), isNotNull);
  });

  test('stale purchase and Undo preserve newer edits', () async {
    final original = wish(price: 5000);
    final items = scope.read(itemRepositoryProvider);
    final expenses = scope.read(expenseRepositoryProvider);
    final actions = scope.read(wishPurchaseActionsProvider);
    final edited = original.copyWith(title: 'Edited');
    await items.save(edited);
    await expectLater(actions.buy(original), throwsStateError);
    expect(await items.getById(original.id), edited);
    expect(await expenses.getAll(), isEmpty);
    final purchase = (await actions.buy(edited))!;
    final expense = purchase.expense!;
    final changed = expense.copyWith(note: 'Edited expense');
    await expenses.save(changed);
    expect(await actions.undo(purchase), isFalse);
    expect(await items.getById(original.id), isNull);
    expect(await expenses.getById(expense.id), changed);
  });
}
