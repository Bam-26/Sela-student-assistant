import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/item_draft.dart';
import 'package:sela/domain/engines/timeline_builder.dart';
import 'package:sela/domain/entities/task_repeat.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/parsing/local_parser.dart';
import 'package:sela/domain/parsing/parse_outcome.dart';
import 'package:sela/domain/parsing/parse_result.dart';

import '../../helpers/fake_clock.dart';

void main() {
  test('reported December end date is claimed as a whole phrase', () {
    final parser = LocalParser(clock: FakeClock(DateTime(2026, 12, 2, 10)));
    for (final month in ['Desember', 'December', 'descember']) {
      final result = parser.parse(
        'tugas baca setiap hari sampai 20 $month 2026',
      );
      expect(
        result.repeat?.until,
        const LocalDate(2026, 12, 20),
        reason: month,
      );
      expect(result.title, 'tugas baca', reason: month);
    }
  });
  test('unknown end date cannot become an unbounded rule or a time', () {
    final parser = LocalParser(clock: FakeClock(DateTime(2026, 12, 2, 10)));
    final result = parser.parse(
      'tugas baca setiap hari sampai 20 unknownmonth 2026',
    );
    expect(result.repeatIssue, isTrue);
    expect(result.start, isNull);
    expect(
      outcomeOf(result, now: DateTime(2026, 12, 2), id: 'bad'),
      isA<ProblemOutcome>(),
    );
    final tagged = parser.parse(
      'tugas baca setiap hari sampai 20 Desember 2026 #study',
    );
    expect(tagged.repeat?.until, const LocalDate(2026, 12, 20));
    expect(tagged.tags, contains('study'));
  });
  test('interval begins on the first future weekday and task deadlines retain their time', () {
    final now = DateTime(2026, 12, 2, 10);
    final parser = LocalParser(clock: FakeClock(now));
    final weekly = parser.parse('tugas baca every 2 weeks on Monday');
    expect(weekly.date, const LocalDate(2026, 12, 7));
    expect(weekly.repeat?.after(weekly.date!), const LocalDate(2026, 12, 21));
    final parsed = parser.parse('tugas baca tiap Kamis jam 14');
    final saved = (outcomeOf(parsed, now: now, id: 'task') as ItemOutcome).item;
    expect(saved.dueAt, DateTime(2026, 12, 3, 14));
    final edited = ItemDraft(
      type: saved.type,
      title: parsed.title,
      date: parsed.date,
      repeat: parsed.repeat,
      dueMinutes: 840,
    ).toItem(id: 'edit', now: now);
    expect(edited.dueAt, saved.dueAt);
  });
  test('until dates bound occurrences and unsupported repeat input cannot save once', () {
    final parser = LocalParser(clock: FakeClock(DateTime(2026, 12, 2, 10)));
    final r = parser.parse('tugas baca setiap hari sampai 5 Desember 2026');
    expect(r.repeat?.until, const LocalDate(2026, 12, 5));
    expect(r.repeat?.after(const LocalDate(2026, 12, 5)), isNull);
    expect(parser.parse('tugas baca setiap hari Senin').repeat?.weekdays, [1]);
    for (final input in [
      'tugas baca every 13 weeks',
      'tugas baca tiap tanggal 32',
      'tugas baca setiap entahkapan',
    ]) {
      final invalid = parser.parse(input);
      expect(
        outcomeOf(invalid, now: DateTime(2026, 12, 2), id: 'bad'),
        isA<ProblemOutcome>(),
      );
    }
  });
  final now = DateTime(2026, 12, 2, 10);
  final parser = LocalParser(clock: FakeClock(now));
  test('weekday phrases are removed from titles and saved as rules', () {
    for (final cue in ['tiap Kamis', 'setiap Khamis', 'every Thursday']) {
      final r = parser.parse('tugas big data $cue');
      expect(r.title, 'tugas big data');
      expect(r.repeat?.kind, RepeatKind.weekly);
      expect(r.repeat?.weekdays, [4]);
      expect(r.date, const LocalDate(2026, 12, 3));
      final item = (outcomeOf(r, now: now, id: 'task') as ItemOutcome).item;
      expect(item.repeat, r.repeat);
      expect(item.dueAt, DateTime(2026, 12, 3, 23, 59));
      expect(ParseResult.fromJson(r.toJson()).repeat, r.repeat);
    }
  });
  test('daily, weekdays, intervals and multiple weekdays', () {
    expect(
      parser.parse('tugas belajar setiap hari').repeat?.kind,
      RepeatKind.daily,
    );
    expect(
      parser.parse('tugas belajar every weekdays').repeat?.kind,
      RepeatKind.weekdays,
    );
    final r = parser.parse('tugas belajar every 2 weeks on Monday and Friday');
    expect(r.repeat?.interval, 2);
    expect(r.repeat?.weekdays, [1, 5]);
    expect(r.title, 'tugas belajar');
    expect(parser.parse('tugas belajar tiap Minggu').repeat?.weekdays, [7]);
  });
  test('monthly keeps original day through February', () {
    final r = LocalParser(clock: FakeClock(DateTime(2027, 2, 2)))
        .parse('tugas bayar kos tiap tanggal 31');
    expect(r.repeat?.anchor.day, 31);
    expect(r.date, const LocalDate(2027, 2, 28));
    expect(r.repeat?.after(r.date!), const LocalDate(2027, 3, 31));
  });
  test('recurring events reach future timelines and reserve free time', () {
    final r = parser.parse('rapat setiap Kamis jam 14');
    expect(r.type, ParseType.event);
    expect(r.title, 'rapat');
    final item = (outcomeOf(r, now: now, id: 'meeting') as ItemOutcome).item;
    expect(itemRangeOn(item, const LocalDate(2026, 12, 10))?.start, 840);
    expect(itemRangeOn(item, const LocalDate(2026, 12, 11)), isNull);
    final entries = scheduledEntries(
      date: const LocalDate(2026, 12, 10),
      occurrences: [],
      items: [item],
    );
    expect(entries, hasLength(1));
    expect(entries.single.item!.startAt, DateTime(2026, 12, 10, 14));
    expect(entries.single.item!.id, 'meeting');
  });
  test('past daily event time starts at the next occurrence', () {
    final r = parser.parse('rapat every day jam 8');
    expect(r.date, const LocalDate(2026, 12, 3));
  });
  test('ordinary text and words containing tiap are not repeat phrases', () {
    expect(parser.parse('tugas biasa Kamis').repeat, isNull);
    expect(parser.parse('catatan: every Thursday is busy').repeat, isNull);
    expect(parser.parse('tugas pert iap').repeat, isNull);
  });
}
