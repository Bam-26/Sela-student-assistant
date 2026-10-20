import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/rule_extractor.dart';
import 'package:sela/domain/entities/rule.dart';

int t(int h, [int m = 0]) => h * 60 + m;

void main() {
  group('extractLine', () {
    final cases = <String, List<Rule>>{
      // SPEC F8 examples (EN) + the increment's ID examples.
      'Paper/report writing needs at least 2 hours, otherwise focus breaks.': [
        const MinBlockRule(['paper', 'report'], 120),
      ],
      'kalo buat paper minimal 2 jam': [
        const MinBlockRule(['paper'], 120),
      ],
      "If a gap is only 1 hour, don't suggest eating.": [
        const NoMealUnderRule(61),
      ],
      'kalo ada jeda satu jam jangan kasih suggest makan': [
        const NoMealUnderRule(61),
      ],
      'No study suggestions after 22:00.': [const QuietAfterRule(1320)],
      'jangan suggest belajar setelah jam 10 malam': [
        const QuietAfterRule(1320),
      ],
      // More phrasings.
      'Coding needs 90 minutes minimum': [
        const MinBlockRule(['coding'], 90),
      ],
      'Minimal 2 jam untuk ngoding': [
        const MinBlockRule(['ngoding'], 120),
      ],
      '#fyp tasks need at least one and a half hours': [
        const MinBlockRule(['fyp'], 90),
      ],
      'Laporan butuh paling sedikit tiga jam': [
        const MinBlockRule(['laporan'], 180),
      ],
      'Essays take at least half an hour': [
        const MinBlockRule(['essay'], 30),
      ],
      'Thesis needs at least 1,5 jam': [
        const MinBlockRule(['thesis'], 90),
      ],
      "Don't suggest lunch in gaps under 90 minutes": [
        const NoMealUnderRule(90),
      ],
      'jangan suggest makan kalo jedanya kurang dari setengah jam': [
        const NoMealUnderRule(30),
      ],
      "Don't suggest eating in short gaps": [
        const NoMealUnderRule(defaultNoMealUnderMinutes),
      ],
      'No suggestions before 8am': [QuietBeforeRule(t(8))],
      'jangan suggest apa-apa sebelum jam 7 pagi': [QuietBeforeRule(t(7))],
      'Never suggest studying after 10pm': [QuietAfterRule(t(22))],
      'no study after 9': [QuietAfterRule(t(21))],
      'Only study before 21.30': [QuietAfterRule(t(21, 30))],
      'I sleep at 23:00': [QuietAfterRule(t(23))],
      'aku tidur jam sebelas malam': [QuietAfterRule(t(23))],
      'bangun jam 6': [QuietBeforeRule(t(6))],
      'No suggestions before 08:00 or after 22:00': [
        QuietBeforeRule(t(8)),
        QuietAfterRule(t(22)),
      ],
      // Not rules.
      'I like coffee in the morning': const [],
      'Belajar bareng teman lebih seru': const [],
      'Eat more vegetables': const [],
      'Paper writing is hard': const [],
    };
    for (final MapEntry(key: line, value: expected) in cases.entries) {
      test(line, () => expect(extractLine(line), expected));
    }
  });

  group('extractRules', () {
    test('SPEC prefill → three rules, nothing unrecognized', () {
      final r = extractRules('''
- Paper/report writing needs at least 2 hours, otherwise focus breaks.
- If a gap is only 1 hour, don't suggest eating.
- No study suggestions after 22:00.
''');
      expect(r.minBlocks, [
        const MinBlockRule(['paper', 'report'], 120),
      ]);
      expect(r.noMealSuggestionUnderMinutes, 61);
      expect(r.quietAfter, t(22));
      expect(r.quietBefore, isNull);
      expect(r.unrecognized, isEmpty);
      expect(r.lines.map((l) => l.index), [0, 1, 2]);
      expect(r.lines.every((l) => l.understood), isTrue);
    });

    test('Indonesian prefill (rulesPrefill in app_id.arb) is understood', () {
      final r = extractRules('''
- Nulis paper/laporan butuh minimal 2 jam, kalau nggak fokusnya buyar.
- Kalau jedanya cuma 1 jam, jangan suggest makan.
- Jangan suggest belajar setelah jam 22:00.
''');
      expect(r.minBlocks, [
        const MinBlockRule(['paper', 'laporan'], 120),
      ]);
      expect(r.noMealSuggestionUnderMinutes, 61);
      expect(r.quietAfter, t(22));
      expect(r.unrecognized, isEmpty);
    });

    test('keeps unrecognized lines, skips blanks and markers', () {
      final r = extractRules(
        '# My rules\n\n* I like quiet places\n1. No study after 23:00\n'
        '- [ ] call mom on sundays',
      );
      expect(r.unrecognized, [
        'My rules',
        'I like quiet places',
        'call mom on sundays',
      ]);
      expect(r.lines.map((l) => l.index), [0, 2, 3, 4]);
      expect(r.lines[2].text, 'No study after 23:00');
      expect(r.quietAfter, t(23));
    });

    test('merges: earliest quietAfter, latest quietBefore, largest meal', () {
      final r = extractRules(
        'no study after 23:00\nno study after 22:00\n'
        'no suggestions before 7am\nno suggestions before 9am\n'
        "don't suggest eating if the gap is only 1 hour\n"
        "don't suggest lunch under 90 minutes",
      );
      expect(r.quietAfter, t(22));
      expect(r.quietBefore, t(9));
      expect(r.noMealSuggestionUnderMinutes, 90);
    });

    test('minBlockFor matches title or tags, longest wins', () {
      final r = extractRules(
        'paper needs at least 2 hours\n#fyp needs at least 3 hours',
      );
      expect(r.minBlockFor('Write FYP paper', const []), 180);
      expect(r.minBlockFor('Draft Paper intro', const []), 120);
      expect(r.minBlockFor('Lab report', const ['fyp']), 180);
      expect(r.minBlockFor('Buy milk', const []), isNull);
    });

    test('empty markdown → no rules', () {
      expect(extractRules(''), ExtractedRules.empty);
    });
  });
}
