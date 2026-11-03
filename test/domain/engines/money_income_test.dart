import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/close_day.dart';
import 'package:sela/domain/engines/money_summary.dart';
import 'package:sela/domain/entities/expense.dart';
import 'package:sela/domain/entities/time_types.dart';

Expense _e(String id, int minor, {MoneyKind kind = MoneyKind.expense}) {
  final at = DateTime(2026, 10, 21, 12);
  return Expense(
    id: id,
    amountMinor: minor,
    currency: 'MYR',
    spentAt: at,
    createdAt: at,
    kind: kind,
  );
}

void main() {
  const today = LocalDate(2026, 10, 21);
  final list = [_e('out', 1000), _e('in', 50000, kind: MoneyKind.income)];

  test('income is counted apart from spending', () {
    final t = moneyTotals(list, today, 'MYR');
    expect(t.today, 1000);
    expect(t.week, 1000);
    expect(t.month, 1000);
    expect(t.monthIncome, 50000);
  });

  test('income stays out of categories and day totals, but is listed', () {
    expect(monthByCategory(list, today, 'MYR').single.amountMinor, 1000);
    final day = groupByDay(list, 'MYR').single;
    expect(day.totalMinor, 1000);
    expect(day.expenses, hasLength(2));
  });

  test('Close the day shows spending only', () {
    expect(expensesOn(list, today).single.id, 'out');
  });

  test('backups from before income load as spending', () {
    final json = _e('old', 100).toJson()..remove('kind');
    expect(Expense.fromJson(json).kind, MoneyKind.expense);
  });

  test('kind survives JSON', () {
    final income = _e('in', 5, kind: MoneyKind.income);
    expect(Expense.fromJson(income.toJson()), income);
  });
}
