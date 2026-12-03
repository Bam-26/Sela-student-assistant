import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/parsing/local_parser.dart';
import 'package:sela/domain/parsing/parse_outcome.dart';
import 'package:sela/domain/parsing/parse_result.dart';

import '../../helpers/fake_clock.dart';

void main() {
  final now = DateTime(2026, 12, 3, 10);
  final parser = LocalParser(clock: FakeClock(now));

  test('a misspelt day after "dan"/"and" flags the repeat, not saved', () {
    for (final text in [
      'meeting tiap Senin dan Funday jam 9 pagi',
      'meeting every Monday and Wensday at 9am',
      'latihan tiap Senin, Rabu dan Jumta jam 8',
      'tugas baca tiap Selasa & Kamsi',
      'rapat setiap minggu pada Senin dan Selsa jam 10',
    ]) {
      final r = parser.parse(text);
      expect(r.repeat, isNotNull, reason: text);
      expect(r.repeatIssue, isTrue, reason: text);
      expect(
        (outcomeOf(r, now: now, id: 'x') as ProblemOutcome).problem,
        ParseProblem.invalidRepeat,
        reason: text,
      );
    }
  });

  test('the misspelt part stays visible in the title for review', () {
    final r = parser.parse('meeting tiap Senin dan Funday jam 9 pagi');
    expect(r.type, ParseType.event);
    expect(r.title, contains('Funday'));
  });

  test('a full list of days or ordinary words after it are fine', () {
    for (final text in [
      'meeting tiap Senin dan Rabu jam 9 pagi',
      'futsal every Monday and Friday at 8pm',
      'belajar tiap Senin dan teman jam 7',
      'jogging every Saturday and run at 7am',
      'les tiap Kamis dan bawa buku jam 4 sore',
    ]) {
      final r = parser.parse(text);
      expect(r.repeat, isNotNull, reason: text);
      expect(r.repeatIssue, isFalse, reason: text);
    }
  });
}
