import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/parsing/local_parser.dart';
import 'package:sela/domain/parsing/parse_outcome.dart';
import 'package:sela/domain/parsing/parse_result.dart';

import '../../helpers/fake_clock.dart';

void main() {
  final now = DateTime(2026, 12, 2, 12);
  final parser = LocalParser(clock: FakeClock(now));
  test(
    'English due dates and commas inside an explicit title are retained',
    () {
      for (final text in [
        'report, due Friday at 7am',
        'report due Friday at 7am',
      ]) {
        final r = parser.parse(text);
        expect(r.title, 'report');
        expect(r.type, ParseType.task);
        expect(r.dueAt, DateTime(2026, 12, 4, 7));
      }
      final r = parser.parse(
        'tugas analisis, desain dan hasil, deadline besok jam 7 pagi',
      );
      expect(r.title, 'tugas analisis, desain dan hasil');
      expect(r.start, 420);
    },
  );
  for (final text in [
    'tugas big data, deadline besok jam 7 pagi',
    'tugas big data deadline besok jam 7 pagi',
    'tugas big data, jam 7 pagi besok',
  ]) {
    test(text, () {
      final r = parser.parse(text);
      expect(r.type, ParseType.task);
      expect(r.title, 'tugas big data');
      expect(r.start, 420);
      expect(r.dueAt, DateTime(2026, 12, 3, 7));
      final item = (outcomeOf(r, now: now, id: 'task') as ItemOutcome).item;
      expect(item.dueAt, DateTime(2026, 12, 3, 7));
      expect(item.startAt, isNull);
    });
  }
  test('explicit comma protects title numbers and ordinary commas', () {
    final r = parser.parse('tugas bab 14:00, deadline besok jam 7 pagi');
    expect(r.title, 'tugas bab 14:00');
    expect(r.start, 420);
    final tagged = parser.parse(
      'tugas big data #study, deadline besok jam 7 pagi #jam9',
    );
    expect(tagged.title, 'tugas big data');
    expect(tagged.start, 420);
    expect(tagged.tags, ['study', 'jam9']);
    expect(
      parser.parse('tugas analisis, desain dan implementasi').title,
      'tugas analisis, desain dan implementasi',
    );
    expect(
      parser.parse('note: beli sayur, deadline besok jam 7 pagi').title,
      'beli sayur, deadline besok jam 7 pagi',
    );
  });
  test(
    'deadline alone selects task; existing event times remain event times',
    () {
      final r = parser.parse('laporan, deadline besok jam 7 pagi');
      expect(r.type, ParseType.task);
      expect(r.title, 'laporan');
      expect(r.start, 420);
      final event = parser.parse('rapat besok jam 7 pagi');
      expect(event.type, ParseType.event);
      expect(event.start, 420);
    },
  );
}
