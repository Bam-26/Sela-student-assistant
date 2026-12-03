import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/parsing/local_parser.dart';
import 'package:sela/domain/parsing/parse_result.dart';

import '../../helpers/fake_clock.dart';

void main() {
  final parser = LocalParser(
    clock: FakeClock(DateTime(2026, 11, 17, 10)),
    settings: const AppSettings(currency: 'IDR'),
  );

  for (final (input, start, end) in [
    ('rapat besok jam tujuh', 19 * 60, null),
    ('rapat besok jam setengah delapan pagi', 7 * 60 + 30, null),
    ('rapat besok setengah satu siang', 12 * 60 + 30, null),
    ('meeting tomorrow at half past seven pm', 19 * 60 + 30, null),
    ('rapat besok jam tujuh tiga puluh malam', 19 * 60 + 30, null),
    ('kelas besok jam dua sampai empat', 14 * 60, 16 * 60),
    ('meeting tomorrow at twenty-one', 21 * 60, null),
  ]) {
    test('spoken time: $input', () {
      final result = parser.parse(input);
      expect(result.type, ParseType.event);
      expect(result.start, start);
      expect(result.end, end);
    });
  }

  for (final (input, amount, currency) in [
    ('kopi dua puluh lima ribu', 25000, 'IDR'),
    ('bayar seratus dua puluh lima ribu lima ratus rupiah', 125500, 'IDR'),
    ('kopi delapan koma lima ringgit', 850, 'MYR'),
    ('coffee twelve point five zero ringgit', 1250, 'MYR'),
    ('lunch twenty-five ringgit', 2500, 'MYR'),
    ('bayar sejuta', 1000000, 'IDR'),
  ]) {
    test('spoken amount: $input', () {
      final result = parser.parse(input);
      expect(result.type, ParseType.expense);
      expect(result.amountMinor, amount);
      expect(result.currency, currency);
    });
  }

  test('a spoken wish price is unspent and removed from the title', () {
    final result = parser.parse('pengen beli keyboard dua ratus ribu');
    expect(result.type, ParseType.someday);
    expect(result.priceMinor, 200000);
    expect(result.title, 'keyboard');
    expect(result.amountMinor, isNull);
  });

  test('number words in an intended purchase stay in the original title', () {
    final result = parser.parse('harus beli kopi dua puluh lima ribu');
    expect(result.type, ParseType.task);
    expect(result.title, 'beli kopi dua puluh lima ribu');
    expect(result.amountMinor, isNull);
  });

  test('durations and matched spans refer to the original words', () {
    const input = 'belajar selama dua jam besok';
    final result = parser.parse(input);
    expect(result.estimateMinutes, isNull);
    expect(result.title, 'belajar');
    final duration = result.matchedSpans.singleWhere(
      (s) => s.kind == SpanKind.duration,
    );
    expect(input.substring(duration.start, duration.end), 'selama dua jam');
    expect(parser.parse('belajar setengah jam besok').estimateMinutes, isNull);
  });

  test('money and time source spans stay aligned after different-length replacements', () {
    const input = 'kopi dua puluh lima ribu besok';
    final result = parser.parse(input);
    final money = result.matchedSpans.singleWhere(
      (s) => s.kind == SpanKind.money,
    );
    final date = result.matchedSpans.singleWhere(
      (s) => s.kind == SpanKind.date,
    );
    expect(input.substring(money.start, money.end), 'dua puluh lima ribu');
    expect(input.substring(date.start, date.end), 'besok');
    expect(result.title, 'kopi');
  });

  for (final input in [
    'beli dua buku',
    'baca bab tujuh',
    'one hundred ideas',
    'read one thousand pages',
    'baca seribu halaman',
    'makan siang dengan dua teman',
    'note: kopi dua puluh lima ribu jam tujuh',
    'catat jam tujuh',
    'baca https://example.com/at/seven',
    'baca #jam-tujuh',
  ]) {
    test('keep prose, notes, links and tags: $input', () {
      final result = parser.parse(input);
      expect(result.amountMinor, isNull);
      expect(result.start, isNull);
      if (result.type == ParseType.note) {
        expect(
          result.title,
          input.replaceFirst(RegExp(r'^(note:|catat)\s*'), ''),
        );
      }
    });
  }
}
