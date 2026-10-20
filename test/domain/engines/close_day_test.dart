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

  group('parseQuickExpense', () {
    test('plain number with a note', () {
      final e = parseQuickExpense('kopi 8.5', 'MYR')!;
      expect(e.amountMinor, 850);
      expect(e.currency, 'MYR');
      expect(e.category, ExpenseCategory.food);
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
