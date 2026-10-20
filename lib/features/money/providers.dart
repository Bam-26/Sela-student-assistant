import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/engines/money_summary.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/time_types.dart';
import '../briefing/providers.dart';

/// Everything the Money tab shows, in the settings currency.
class MoneyView {
  const MoneyView({
    required this.today,
    required this.currency,
    required this.totals,
    required this.categories,
    required this.days,
  });

  final LocalDate today;
  final String currency;
  final MoneyTotals totals;
  final List<CategoryTotal> categories;
  final List<ExpenseDay> days;

  bool get isEmpty => days.isEmpty;
}

/// Totals, category bars and the day-grouped list; recomputes when
/// expenses or settings change and at midnight (via [nowProvider]).
final moneyViewProvider = Provider<AsyncValue<MoneyView>>((ref) {
  final expenses = ref.watch(expensesProvider);
  final settings = ref.watch(settingsProvider);
  final today = LocalDate.fromDateTime(ref.watch(nowProvider));
  if (expenses.hasError && !expenses.hasValue) {
    return AsyncValue.error(expenses.error!, expenses.stackTrace!);
  }
  if (settings.hasError && !settings.hasValue) {
    return AsyncValue.error(settings.error!, settings.stackTrace!);
  }
  final list = expenses.value;
  final s = settings.value;
  if (list == null || s == null) return const AsyncValue.loading();
  return AsyncValue.data(
    MoneyView(
      today: today,
      currency: s.currency,
      totals: moneyTotals(list, today, s.currency),
      categories: monthByCategory(list, today, s.currency),
      days: groupByDay(list, s.currency),
    ),
  );
});

/// Saves and deletes expenses.
final moneyActionsProvider = Provider<MoneyActions>((ref) => MoneyActions(ref));

class MoneyActions {
  MoneyActions(this._ref);

  final Ref _ref;

  Future<void> save(Expense expense) =>
      _ref.read(expenseRepositoryProvider).save(expense);

  Future<void> delete(String id) =>
      _ref.read(expenseRepositoryProvider).delete(id);
}
