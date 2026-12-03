import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/money_summary.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/expense.dart';
import 'package:sela/domain/entities/time_types.dart';

Expense _e(
  String id,
  DateTime at,
  int minor, {
  ExpenseCategory category = ExpenseCategory.food,
  String currency = 'MYR',
}) => Expense(
  id: id,
  amountMinor: minor,
  currency: currency,
  category: category,
  spentAt: at,
  createdAt: at,
);

void main() {
  // Wed 21 Oct 2026; its week is Mon 19 – Sun 25 Oct.
  const today = LocalDate(2026, 10, 21);

  test(
    'history respects a year boundary and keeps other currencies visible',
    () {
      const newYear = LocalDate(2027, 1, 1);
      final expenses = [
        _e('previous-week', DateTime(2026, 12, 27, 23, 59), 100),
        _e('dec', DateTime(2026, 12, 28), 200),
        _e('jan', DateTime(2027, 1, 1), 300),
        _e('foreign', DateTime(2027, 1, 2), 400, currency: 'USD'),
        _e(
          'pay',
          DateTime(2027, 1, 3, 23, 59),
          500,
        ).copyWith(kind: MoneyKind.income),
        _e('next-week', DateTime(2027, 1, 4), 600),
      ];
      final week = moneyHistory(expenses, newYear, MoneyPeriod.week, 0, 'MYR');
      expect(week.start, const LocalDate(2026, 12, 28));
      expect(week.last, const LocalDate(2027, 1, 3));
      expect((week.spent, week.income), (500, 500));
      expect(week.days.expand((day) => day.expenses).map((e) => e.id), [
        'pay',
        'foreign',
        'jan',
        'dec',
      ]);
      final month = moneyHistory(
        expenses,
        newYear,
        MoneyPeriod.month,
        -1,
        'MYR',
      );
      expect(month.start, const LocalDate(2026, 12, 1));
      expect(month.last, const LocalDate(2026, 12, 31));
      expect((month.spent, month.income), (300, 0));
      expect(month.categories.single.amountMinor, 300);
    },
  );

  group('moneyTotals', () {
    test('day / week / month boundaries', () {
      final list = [
        _e('a', DateTime(2026, 10, 21, 0, 0), 100), // today, first minute
        _e('b', DateTime(2026, 10, 21, 23, 59), 200), // today, last minute
        _e('c', DateTime(2026, 10, 20, 23, 59), 400), // yesterday
        _e('d', DateTime(2026, 10, 19, 0, 0), 800), // Monday, week start
        _e('e', DateTime(2026, 10, 18, 23, 59), 1600), // Sunday before
        _e('f', DateTime(2026, 10, 25, 12), 3200), // Sunday, week end
        _e('g', DateTime(2026, 10, 26), 6400), // next Monday
        _e('h', DateTime(2026, 10, 1), 12800), // first of month
        _e('i', DateTime(2026, 9, 30, 23, 59), 25600), // last month
        _e('j', DateTime(2025, 10, 21), 51200), // same day, last year
      ];
      final t = moneyTotals(list, today, 'MYR');
      expect(t.today, 300);
      expect(t.week, 100 + 200 + 400 + 800 + 3200);
      expect(t.month, 100 + 200 + 400 + 800 + 1600 + 3200 + 6400 + 12800);
    });

    test('a week spanning two months', () {
      // Thu 1 Oct 2026: week = Mon 28 Sep – Sun 4 Oct.
      const oct1 = LocalDate(2026, 10, 1);
      final list = [
        _e('a', DateTime(2026, 9, 28, 9), 500),
        _e('b', DateTime(2026, 10, 1, 9), 300),
        _e('c', DateTime(2026, 9, 27, 9), 999),
      ];
      final t = moneyTotals(list, oct1, 'MYR');
      expect(t.today, 300);
      expect(t.week, 800);
      expect(t.month, 300);
    });

    test('only the main currency counts (case-insensitive)', () {
      final list = [
        _e('a', DateTime(2026, 10, 21, 9), 500, currency: 'myr'),
        _e('b', DateTime(2026, 10, 21, 9), 15000, currency: 'IDR'),
      ];
      final t = moneyTotals(list, today, 'MYR');
      expect([t.today, t.week, t.month], [500, 500, 500]);
    });

    test('nothing logged → zeros', () {
      final t = moneyTotals(const [], today, 'MYR');
      expect([t.today, t.week, t.month], [0, 0, 0]);
    });
  });

  group('monthByCategory', () {
    test('sums this month per category, largest first, skips empty', () {
      final list = [
        _e('a', DateTime(2026, 10, 2), 500),
        _e('b', DateTime(2026, 10, 5), 700),
        _e(
          'c',
          DateTime(2026, 10, 6),
          900,
          category: ExpenseCategory.transport,
        ),
        _e('d', DateTime(2026, 10, 7), 300, category: ExpenseCategory.bills),
        _e('e', DateTime(2026, 9, 7), 9999, category: ExpenseCategory.bills),
        _e(
          'f',
          DateTime(2026, 10, 7),
          9999,
          category: ExpenseCategory.shopping,
          currency: 'USD',
        ),
      ];
      final cats = monthByCategory(list, today, 'MYR');
      expect(
        [for (final c in cats) (c.category, c.amountMinor)],
        [
          (ExpenseCategory.food, 1200),
          (ExpenseCategory.transport, 900),
          (ExpenseCategory.bills, 300),
        ],
      );
    });

    test('ties keep category order', () {
      final list = [
        _e('a', DateTime(2026, 10, 2), 500, category: ExpenseCategory.other),
        _e('b', DateTime(2026, 10, 2), 500, category: ExpenseCategory.food),
      ];
      expect(monthByCategory(list, today, 'MYR').map((c) => c.category), [
        ExpenseCategory.food,
        ExpenseCategory.other,
      ]);
    });
  });

  group('groupByDay', () {
    test('newest day first, newest expense first, day totals', () {
      final list = [
        _e('a', DateTime(2026, 10, 20, 8), 100),
        _e('b', DateTime(2026, 10, 21, 8), 200),
        _e('c', DateTime(2026, 10, 21, 19), 300),
        _e('d', DateTime(2026, 10, 21, 12), 5000, currency: 'IDR'),
      ];
      final days = groupByDay(list, 'MYR');
      expect(days.map((d) => d.date), [today, const LocalDate(2026, 10, 20)]);
      expect(days.first.expenses.map((e) => e.id), ['c', 'd', 'b']);
      expect(days.first.totalMinor, 500);
      expect(days.last.totalMinor, 100);
    });
  });

  test('category days list one category of one month, newest first', () {
    final shopping = ExpenseCategory.shopping;
    final expenses = [
      _e('baju', DateTime(2026, 10, 3, 10), 5000, category: shopping),
      _e('teko', DateTime(2026, 10, 21, 9), 3000, category: shopping),
      _e(
        'usd',
        DateTime(2026, 10, 21, 8),
        700,
        category: shopping,
        currency: 'USD',
      ),
      _e('lunch', DateTime(2026, 10, 21, 12), 1200),
      _e('sept', DateTime(2026, 9, 30, 23), 900, category: shopping),
      _e(
        'refund',
        DateTime(2026, 10, 5),
        400,
        category: shopping,
      ).copyWith(kind: MoneyKind.income),
    ];
    final days = categoryDays(expenses, today, shopping, 'MYR');
    expect(days.map((d) => d.date), [
      const LocalDate(2026, 10, 21),
      const LocalDate(2026, 10, 3),
    ]);
    expect(days.expand((d) => d.expenses).map((e) => e.id), [
      'teko',
      'usd',
      'baju',
    ]);
    // Other currencies are listed but not added to the total.
    expect(days.first.totalMinor, 3000);
    expect(
      categoryDays(expenses, today, ExpenseCategory.bills, 'MYR'),
      isEmpty,
    );
  });
}
