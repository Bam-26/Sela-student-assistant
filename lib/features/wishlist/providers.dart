import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/providers.dart';
import '../../data/services/json_backup_service.dart' show TransactionRunner;
import '../../domain/entities/expense.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/item_change.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/repositories/item_repository.dart';

final wishPurchaseActionsProvider = Provider<WishPurchaseActions>(
  (ref) => WishPurchaseActions(
    ref.watch(itemRepositoryProvider),
    ref.watch(expenseRepositoryProvider),
    ref.watch(clockProvider),
    ref.watch(idGeneratorProvider),
    ref.watch(settingsProvider).value?.currency ?? 'MYR',
    transaction: ref.watch(transactionRunnerProvider),
  ),
);

class WishPurchase {
  const WishPurchase(this.wish, this.expense);
  final Item wish;
  final Expense? expense;
}

class WishPurchaseActions {
  WishPurchaseActions(
    this.items,
    this.expenses,
    this.clock,
    this.newId,
    this.currency, {
    required this.transaction,
  });

  final ItemRepository items;
  final ExpenseRepository expenses;
  final Clock clock;
  final String Function() newId;
  final String currency;
  final TransactionRunner transaction;
  final _pending = <String>{};

  Future<WishPurchase?> buy(Item wish) async {
    if (!_pending.add(wish.id)) return null;
    try {
      final now = DateTime.fromMillisecondsSinceEpoch(
        clock.now().millisecondsSinceEpoch,
      );
      final price = wish.priceMinor;
      final expense = price != null && price > 0
          ? Expense(
              id: newId(),
              amountMinor: price,
              currency: wish.priceCurrency ?? currency,
              category: ExpenseCategory.shopping,
              note: wish.title,
              spentAt: now,
              createdAt: now,
            )
          : null;
      await transaction(() async {
        if (wish.type != ItemType.someday ||
            !wish.isThing ||
            !await items.apply(ItemChange(before: [wish], after: const []))) {
          throw StateError('Wish changed before purchase');
        }
        if (expense != null) {
          if (await expenses.getById(expense.id) != null) {
            throw StateError('Expense id already exists');
          }
          await expenses.save(expense);
        }
      });
      return WishPurchase(wish, expense);
    } finally {
      _pending.remove(wish.id);
    }
  }

  Future<bool> undo(WishPurchase purchase) async {
    var restored = false;
    await transaction(() async {
      final expense = purchase.expense;
      if (expense != null && await expenses.getById(expense.id) != expense) {
        return;
      }
      if (!await items.apply(
        ItemChange(before: const [], after: [purchase.wish]),
      )) {
        return;
      }
      if (expense != null) await expenses.delete(expense.id);
      restored = true;
    });
    return restored;
  }
}
