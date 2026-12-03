import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/parsing/local_parser.dart';
import 'package:sela/domain/parsing/parse_outcome.dart';
import 'package:sela/domain/parsing/parse_result.dart';

import '../../helpers/fake_clock.dart';

void main() {
  final now = DateTime(2026, 12, 2, 10);
  final parser = LocalParser(
    clock: FakeClock(now),
    settings: const AppSettings(),
  );
  for (final text in [
    'PARTY JAM 22 SAMPE 2 PAGI',
    'party jam 22 sampai 2 pagi',
    'party jam 10 malam sampai 2 pagi',
    'party 10pm-2am',
    'party 22:00-02:00',
    'party jam dua puluh dua sampai dua pagi',
  ]) {
    test('overnight end survives parsing and JSON: $text', () {
      final r = parser.parse(text);
      expect(r.type, ParseType.event);
      expect(r.title.toLowerCase(), 'party');
      expect(r.start, 22 * 60);
      expect(r.end, 26 * 60);
      final restored = ParseResult.fromJson(r.toJson());
      expect(restored.end, r.end);
      final outcome = outcomeOf(restored, now: now, id: 'party');
      expect(outcome, isA<ItemOutcome>());
      final item = (outcome as ItemOutcome).item;
      expect(item.startAt, DateTime(2026, 12, 2, 22));
      expect(item.endAt, DateTime(2026, 12, 3, 2));
    });
  }
}
