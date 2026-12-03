import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/close_day.dart';
import 'package:sela/domain/entities/expense.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/parsing/quick_expense.dart';

final _created = DateTime(2026, 10, 1);

Item _item(
  String id, {
  ItemType type = ItemType.task,
  DateTime? start,
  DateTime? due,
  bool done = false,
  DateTime? doneAt,
}) => Item(
  id: id,
  type: type,
  title: id,
  startAt: start,
  dueAt: due,
  done: done,
  doneAt: doneAt,
  createdAt: _created,
  updatedAt: _created,
);

void main() {
  const today = LocalDate(2026, 10, 19);

  test('closeDayTasks picks today\'s, finished-today and overdue tasks', () {
    final tasks = closeDayTasks([
      _item('scheduled', start: today.toDateTime(14 * 60)),
      _item('due', due: today.toDateTime(23 * 60 + 59)),
      _item('overdue', due: today.addDays(-2).toDateTime(12 * 60)),
      _item(
        'doneToday',
        due: today.addDays(3).toDateTime(),
        done: true,
        doneAt: today.toDateTime(10 * 60),
      ),
      _item('tomorrow', due: today.addDays(1).toDateTime(12 * 60)),
      _item('oldDone', due: today.addDays(-2).toDateTime(), done: true),
      _item('event', type: ItemType.event, start: today.toDateTime(9 * 60)),
      _item('undated'),
    ], today);
    expect(tasks.map((t) => t.id), [
      'overdue',
      'scheduled',
      'due',
      'doneToday',
    ]);
    expect(unfinished(tasks).map((t) => t.id), ['overdue', 'scheduled', 'due']);
  });

  group('tomorrowRows', () {
    final tomorrow = today.addDays(1);
    final now = today.toDateTime(20 * 60);

    test('sorts by time, with no-time deadlines last and overdue first', () {
      final rows = tomorrowRows(
        tomorrow: tomorrow,
        occurrences: const [],
        now: now,
        items: [
          _item('dueNoTime', due: tomorrow.toDateTime(23 * 60 + 59)),
          _item('overdue', due: today.toDateTime(12 * 60)),
          _item('dueAt10', due: tomorrow.toDateTime(10 * 60)),
          _item(
            'event',
            type: ItemType.event,
            start: tomorrow.toDateTime(9 * 60),
          ),
          _item('scheduled', start: tomorrow.toDateTime(14 * 60)),
        ],
      );
      String idOf(TomorrowRow r) => switch (r) {
        TomorrowEvent(:final item) => item.id,
        TomorrowTask(:final item) => item.id,
        TomorrowClass() => 'class',
      };
      expect(rows.map(idOf), [
        'event',
        'dueAt10',
        'scheduled',
        'overdue',
        'dueNoTime',
      ]);
      expect(rows.map((r) => r.minutes), [
        9 * 60,
        10 * 60,
        14 * 60,
        null,
        null,
      ]);
      expect(rows.whereType<TomorrowTask>().map((r) => r.overdue), [
        false,
        false,
        true,
        false,
      ]);
    });

    test('leaves out done tasks, today\'s open tasks and later days', () {
      final rows = tomorrowRows(
        tomorrow: tomorrow,
        occurrences: const [],
        now: now,
        items: [
          _item('done', due: tomorrow.toDateTime(9 * 60), done: true),
          _item('tonight', due: today.toDateTime(23 * 60 + 59)),
          _item('later', due: today.addDays(2).toDateTime(9 * 60)),
          _item('undated'),
          _item(
            'todayEvent',
            type: ItemType.event,
            start: today.toDateTime(21 * 60),
          ),
        ],
      );
      expect(rows, isEmpty);
    });
  });

  test('expensesOn and totalIn: that day, latest first, one currency', () {
    Expense spent(String id, DateTime at, int minor, [String code = 'MYR']) =>
        Expense(
          id: id,
          amountMinor: minor,
          currency: code,
          category: ExpenseCategory.food,
          spentAt: at,
          createdAt: at,
        );
    final all = [
      spent('morning', today.toDateTime(9 * 60), 100),
      spent('night', today.toDateTime(20 * 60), 250),
      spent('usd', today.toDateTime(12 * 60), 900, 'USD'),
      spent('yesterday', today.addDays(-1).toDateTime(20 * 60), 700),
    ];
    final todays = expensesOn(all, today);
    expect(todays.map((e) => e.id), ['night', 'usd', 'morning']);
    expect(totalIn(todays, 'myr'), 350);
  });

  group('parseQuickExpense', () {
    test('plain number with a note', () {
      final e = parseQuickExpense('kopi 8.5', 'MYR')!;
      expect(e.amountMinor, 850);
      expect(e.currency, 'MYR');
      expect(e.category, ExpenseCategory.drink);
      expect(e.note, 'kopi');
    });

    test('explicit currency and multiplier', () {
      expect(parseQuickExpense('RM12 grab', 'IDR')!.currency, 'MYR');
      final rb = parseQuickExpense('15rb makan', 'IDR')!;
      expect(rb.amountMinor, 15000);
      expect(rb.note, 'makan');
      expect(parseQuickExpense('12', 'MYR')!.note, isNull);
    });

    test('no amount → null', () {
      expect(parseQuickExpense('coffee', 'MYR'), isNull);
      expect(parseQuickExpense('', 'MYR'), isNull);
    });
  });
}
