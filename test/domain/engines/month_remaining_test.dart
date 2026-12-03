import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/money_summary.dart';
import 'package:sela/domain/engines/month_remaining.dart';
import 'package:sela/domain/entities/expense.dart';
import 'package:sela/domain/entities/time_types.dart';

MonthRemaining _r(int income, int spent) =>
    MonthRemaining(income: income, spent: spent);

Expense _e(String id, DateTime at, int minor, {bool income = false}) => Expense(
  id: id,
  amountMinor: minor,
  currency: 'MYR',
  spentAt: at,
  createdAt: at,
  kind: income ? MoneyKind.income : MoneyKind.expense,
);

void main() {
  group('MonthRemaining', () {
    test('left is income minus spending, and the bar shows what is left', () {
      final r = _r(10296, 2700);
      expect(r.left, 7596);
      expect(r.percent, 74);
      expect(r.level, RemainingLevel.healthy);
    });

    test('nothing spent fills the bar', () {
      final r = _r(10000, 0);
      expect(r.fraction, 1);
      expect(r.percent, 100);
      expect(r.level, RemainingLevel.healthy);
    });

    test('levels switch at 40% and 15% left', () {
      expect(_r(10000, 5999).level, RemainingLevel.healthy); // 40.01% left
      expect(_r(10000, 6000).level, RemainingLevel.low); // 40% left
      expect(_r(10000, 8499).level, RemainingLevel.low); // 15.01% left
      expect(_r(10000, 8500).level, RemainingLevel.critical); // 15% left
      expect(_r(10000, 10000).level, RemainingLevel.critical); // 0% left
    });

    test('spending past income is over, with an empty bar', () {
      final r = _r(10000, 11800);
      expect(r.left, -1800);
      expect(r.fraction, 0);
      expect(r.percent, 0);
      expect(r.level, RemainingLevel.over);
    });

    test('no income this month has nothing to measure', () {
      expect(_r(0, 0).level, RemainingLevel.noIncome);
      expect(_r(0, 500).level, RemainingLevel.noIncome);
      expect(_r(0, 500).fraction, 0);
    });

    test('monthRemaining reads the month totals', () {
      final r = monthRemaining(
        const MoneyTotals(today: 0, week: 0, month: 2700, monthIncome: 10296),
      );
      expect(r.income, 10296);
      expect(r.spent, 2700);
    });
  });

  group('todaySpending', () {
    const today = LocalDate(2026, 12, 3);

    test('lists only today\'s spending, newest first', () {
      final list = todaySpending([
        _e('morning', DateTime(2026, 12, 3, 8), 300),
        _e('pay', DateTime(2026, 12, 3, 17, 50), 10296, income: true),
        _e('evening', DateTime(2026, 12, 3, 18, 1), 1200),
        _e('yesterday', DateTime(2026, 12, 2, 23, 59), 500),
      ], today);
      expect(list.map((e) => e.id), ['evening', 'morning']);
    });

    test('is empty when nothing was spent today', () {
      expect(
        todaySpending([_e('old', DateTime(2026, 12, 1), 100)], today),
        isEmpty,
      );
    });
  });
}
