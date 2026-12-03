import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/engines/money_summary.dart';
import '../../domain/engines/month_remaining.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/time_types.dart';
import '../../domain/repositories/expense_repository.dart';
import '../briefing/providers.dart';

/// Everything the Money tab shows, in the settings currency.
class MoneyView {
  const MoneyView({
    required this.today,
    required this.currency,
    required this.totals,
    required this.categories,
    required this.expenses,
    required this.period,
    required this.todayExpenses,
    required this.remaining,
  });

  final LocalDate today;
  final String currency;
  final MoneyTotals totals;
  final List<CategoryTotal> categories;
  final List<Expense> expenses;
  final MoneyPeriod period;

  /// Spending logged today, newest first (every currency).
  final List<Expense> todayExpenses;

  /// This month's income minus this month's spending.
  final MonthRemaining remaining;

  bool get isEmpty => expenses.isEmpty;
}

/// Totals, category bars and the day-grouped list; recomputes when
/// expenses or settings change and at midnight (via [todayProvider]).
final moneyViewProvider = Provider<AsyncValue<MoneyView>>((ref) {
  final expenses = ref.watch(expensesProvider);
  final settings = ref.watch(settingsProvider);
  final today = ref.watch(todayProvider);
  if (expenses.hasError && !expenses.hasValue) {
    return AsyncValue.error(expenses.error!, expenses.stackTrace!);
  }
  if (settings.hasError && !settings.hasValue) {
    return AsyncValue.error(settings.error!, settings.stackTrace!);
  }
  final list = expenses.value;
  final s = settings.value;
  if (list == null || s == null) return const AsyncValue.loading();
  final totals = moneyTotals(list, today, s.currency);
  return AsyncValue.data(
    MoneyView(
      today: today,
      currency: s.currency,
      totals: totals,
      categories: monthByCategory(list, today, s.currency),
      expenses: list,
      period: s.moneyPeriod,
      todayExpenses: todaySpending(list, today),
      remaining: monthRemaining(totals),
    ),
  );
});

/// Saves and deletes expenses.
final moneyActionsProvider = Provider<MoneyActions>((ref) => MoneyActions(ref));

class MoneyActions {
  MoneyActions(this._ref);

  final Ref _ref;

  /// A new entry, including an undo, requires the ID to be absent. An edit
  /// requires the version originally loaded by the editor.
  Future<bool> save(Expense expense, {Expense? previous}) =>
      _whenCurrent(expense.id, previous, (repo) => repo.save(expense));

  Future<bool> delete(Expense expense) =>
      _whenCurrent(expense.id, expense, (repo) => repo.delete(expense.id));

  Future<bool> _whenCurrent(
    String id,
    Expense? expected,
    Future<void> Function(ExpenseRepository repo) update,
  ) async {
    final repo = _ref.read(expenseRepositoryProvider);
    var applied = false;
    await _ref.read(transactionRunnerProvider)(() async {
      if (await repo.getById(id) != expected) return;
      await update(repo);
      applied = true;
    });
    return applied;
  }
}
