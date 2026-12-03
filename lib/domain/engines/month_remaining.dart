import 'money_summary.dart';

/// How much of this month's income is still left, as Money shows it.
enum RemainingLevel {
  /// No income logged this month, so nothing to measure against.
  noIncome,

  /// More than [MonthRemaining.lowShare] of income left.
  healthy,

  /// Between [MonthRemaining.criticalShare] and [MonthRemaining.lowShare].
  low,

  /// [MonthRemaining.criticalShare] or less left.
  critical,

  /// Spent more than was earned.
  over,
}

/// This month's income minus this month's spending (main currency only).
class MonthRemaining {
  const MonthRemaining({required this.income, required this.spent});

  /// Share of income left at or below which the bar turns "getting low".
  static const lowShare = 0.40;

  /// Share of income left at or below which the bar turns "almost gone".
  static const criticalShare = 0.15;

  /// Minor units received this month.
  final int income;

  /// Minor units spent this month.
  final int spent;

  /// Minor units left; negative when spending passed income.
  int get left => income - spent;

  /// Share of income still left, 0..1. The bar is full at 1.
  double get fraction {
    if (income <= 0) return 0;
    return (left / income).clamp(0.0, 1.0);
  }

  /// [fraction] as a whole percent, 0..100.
  int get percent => (fraction * 100).round();

  RemainingLevel get level {
    if (income <= 0) return RemainingLevel.noIncome;
    if (left < 0) return RemainingLevel.over;
    final share = left / income;
    if (share <= criticalShare) return RemainingLevel.critical;
    if (share <= lowShare) return RemainingLevel.low;
    return RemainingLevel.healthy;
  }
}

/// What is left of this month's income after this month's spending.
MonthRemaining monthRemaining(MoneyTotals totals) =>
    MonthRemaining(income: totals.monthIncome, spent: totals.month);
