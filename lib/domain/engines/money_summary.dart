import '../entities/expense.dart';
import '../entities/time_types.dart';

/// Spending totals for the Money tab (SPEC F11), in one currency.
class MoneyTotals {
  const MoneyTotals({
    required this.today,
    required this.week,
    required this.month,
    this.monthIncome = 0,
  });

  /// Minor units spent on the current day.
  final int today;

  /// Minor units spent this week (Monday–Sunday containing today).
  final int week;

  /// Minor units spent this calendar month.
  final int month;

  /// Minor units received this calendar month.
  final int monthIncome;
}

/// One category's share of a period's spending.
class CategoryTotal {
  const CategoryTotal(this.category, this.amountMinor);

  final ExpenseCategory category;
  final int amountMinor;
}

/// The expenses of one day (newest first) with the day's total in the
/// main currency.
class ExpenseDay {
  const ExpenseDay({
    required this.date,
    required this.expenses,
    required this.totalMinor,
  });

  final LocalDate date;
  final List<Expense> expenses;
  final int totalMinor;
}

bool _sameCurrency(Expense e, String currency) =>
    e.currency.toUpperCase() == currency.toUpperCase();

int _sum(Iterable<Expense> list) =>
    list.fold(0, (sum, e) => sum + e.amountMinor);

/// Today / this week / this month spending relative to [today], plus this
/// month's income. Only entries in [currency] count (other currencies cannot
/// be added up).
MoneyTotals moneyTotals(
  List<Expense> expenses,
  LocalDate today,
  String currency,
) {
  final monday = today.mondayOfWeek;
  final mine = [
    for (final e in expenses)
      if (_sameCurrency(e, currency) && !e.isIncome)
        (LocalDate.fromDateTime(e.spentAt), e),
  ];
  final monthIncome = _sum([
    for (final e in expenses)
      if (e.isIncome &&
          _sameCurrency(e, currency) &&
          e.spentAt.year == today.year &&
          e.spentAt.month == today.month)
        e,
  ]);
  return MoneyTotals(
    monthIncome: monthIncome,
    today: _sum([
      for (final (d, e) in mine)
        if (d == today) e,
    ]),
    week: _sum([
      for (final (d, e) in mine)
        if (d.differenceInDays(monday) >= 0 && d.differenceInDays(monday) < 7)
          e,
    ]),
    month: _sum([
      for (final (d, e) in mine)
        if (d.year == today.year && d.month == today.month) e,
    ]),
  );
}

/// Spending per category in [today]'s month (main currency only), largest
/// first; categories with nothing spent are left out. Ties keep the enum
/// order.
List<CategoryTotal> monthByCategory(
  List<Expense> expenses,
  LocalDate today,
  String currency,
) {
  final totals = <ExpenseCategory, int>{};
  for (final e in expenses) {
    final d = LocalDate.fromDateTime(e.spentAt);
    if (e.isIncome || !_sameCurrency(e, currency)) continue;
    if (d.year != today.year || d.month != today.month) continue;
    totals.update(
      e.category,
      (v) => v + e.amountMinor,
      ifAbsent: () => e.amountMinor,
    );
  }
  final list = [
    for (final c in ExpenseCategory.values)
      if ((totals[c] ?? 0) > 0) CategoryTotal(c, totals[c]!),
  ];
  // List.sort is not stable; break ties by enum index explicitly.
  list.sort((a, b) {
    final byAmount = b.amountMinor.compareTo(a.amountMinor);
    return byAmount != 0 ? byAmount : a.category.index - b.category.index;
  });
  return list;
}

/// Expenses grouped by local day, newest day first, newest expense first
/// inside a day. Day totals count only spending in [currency].
List<ExpenseDay> groupByDay(List<Expense> expenses, String currency) {
  final byDay = <LocalDate, List<Expense>>{};
  for (final e in expenses) {
    byDay.putIfAbsent(LocalDate.fromDateTime(e.spentAt), () => []).add(e);
  }
  final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
  return [
    for (final d in days)
      ExpenseDay(
        date: d,
        expenses: byDay[d]!..sort(_newestFirst),
        totalMinor: _sum(
          byDay[d]!.where((e) => !e.isIncome && _sameCurrency(e, currency)),
        ),
      ),
  ];
}

int _newestFirst(Expense a, Expense b) {
  final bySpent = b.spentAt.compareTo(a.spentAt);
  return bySpent != 0 ? bySpent : b.createdAt.compareTo(a.createdAt);
}
