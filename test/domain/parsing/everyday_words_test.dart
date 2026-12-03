import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/expense.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/parsing/local_parser.dart';
import 'package:sela/domain/parsing/parse_outcome.dart';
import 'package:sela/domain/parsing/parse_result.dart';

import '../../helpers/fake_clock.dart';

void main() {
  final now = DateTime(2026, 10, 19, 10);
  final parser = LocalParser(
    clock: FakeClock(now),
    settings: const AppSettings(currency: 'MYR'),
  );

  group('income', () {
    test('dpt uang jajan 1000rm', () {
      final r = parser.parse('dpt uang jajan 1000rm');
      expect(r.type, ParseType.income);
      expect(r.title, 'uang jajan');
      expect(r.amountMinor, 100000);
      expect(r.currency, 'MYR');
      expect(r.confidence, greaterThanOrEqualTo(LocalParser.autoSaveThreshold));
    });

    for (final text in [
      'dapet gaji 500',
      'gajian RM1200',
      'beasiswa 300',
      'got paid 250',
      'received allowance 100',
      'uang saku 50',
    ]) {
      test(text, () {
        final r = parser.parse(text);
        expect(r.type, ParseType.income);
        expect(r.amountMinor, isNotNull);
      });
    }

    test('a spend word wins', () {
      final r = parser.parse('uang jajan habis 20');
      expect(r.type, ParseType.expense);
    });

    test('no amount: income, asks for it on save', () {
      final r = parser.parse('dapat gaji');
      expect(r.type, ParseType.income);
      expect(r.amountMinor, isNull);
      final outcome = outcomeOf(r, now: now, id: 'x');
      expect(
        (outcome as ProblemOutcome).problem,
        ParseProblem.needsIncomeAmount,
      );
    });

    test('saves as income, without a category', () {
      final r = parser.parse('dpt uang jajan 1000rm besok');
      final outcome = outcomeOf(r, now: now, id: 'x');
      final saved = (outcome as ExpenseOutcome).expense;
      expect(saved.kind, MoneyKind.income);
      expect(saved.isIncome, isTrue);
      expect(saved.category, ExpenseCategory.other);
      expect(saved.note, 'uang jajan');
      expect(
        LocalDate.fromDateTime(saved.spentAt),
        const LocalDate(2026, 10, 20),
      );
    });
  });

  group('still to do', () {
    test('mau makan is a task named makan, understood', () {
      final r = parser.parse('mau makan');
      expect(r.type, ParseType.task);
      expect(r.title, 'makan');
      expect(r.confidence, greaterThanOrEqualTo(LocalParser.aiThreshold));
    });

    test('a time makes it an event', () {
      final r = parser.parse('mau makan jam 7 malam');
      expect(r.type, ParseType.event);
      expect(r.title, 'makan');
      expect(r.start, 19 * 60);
    });

    test('an amount is not money spent yet', () {
      final r = parser.parse('harus bayar kos 500rb');
      expect(r.type, ParseType.task);
      expect(r.amountMinor, isNull);
      expect(r.title, 'bayar kos 500rb');
    });

    test('wishes keep working', () {
      expect(parser.parse('mau beli iphone 15').type, ParseType.someday);
      expect(parser.parse('mau coba cafe Y').type, ParseType.someday);
    });
  });

  group('casual words', () {
    test('1000rm and 50 rm read as money', () {
      expect(parser.parse('kopi 8rm').amountMinor, 800);
      expect(parser.parse('makan 50 rm').amountMinor, 5000);
    });

    test('bsk is tomorrow', () {
      final r = parser.parse('kumpul laporan bsk');
      expect(r.type, ParseType.task);
      expect(r.date, const LocalDate(2026, 10, 20));
    });

    test('everyday spending has a category', () {
      expect(parser.parse('ngopi 12').category, ExpenseCategory.drink);
      expect(parser.parse('kuota 30').category, ExpenseCategory.bills);
    });
  });
}
