import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sela/data/services/disabled_ai_service.dart';
import 'package:sela/data/services/gemini_ai_service.dart';
import 'package:sela/domain/entities/course.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/parsing/local_parser.dart';
import 'package:sela/domain/entities/item.dart' show WishKind;
import 'package:sela/domain/parsing/parse_result.dart';
import 'package:sela/domain/parsing/smart_parse.dart';
import 'package:sela/domain/services/ai_service.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_services.dart';

final clock = FakeClock(DateTime(2026, 10, 19, 10));
final local = LocalParser(
  clock: clock,
  courses: const [Course(id: 'c-dm', code: 'SWE403', title: 'Data Mining')],
);

const aiAnswer = ParseResult(
  type: ParseType.event,
  title: 'Badminton with Ali',
  date: LocalDate(2026, 10, 21),
  start: 18 * 60,
  confidence: 0.9,
  origin: ParseOrigin.ai,
);

const gibberish = 'blorp the snorkel thing';

void main() {
  test('low-confidence input uses the AI result', () async {
    final ai = FakeAiService(result: aiAnswer);
    final r = await smartParse(
      gibberish,
      local: local,
      ai: ai,
      aiEnabled: true,
    );
    expect(ai.calls, [gibberish]);
    expect(r.type, ParseType.event);
    expect(r.title, 'Badminton with Ali');
    expect(r.origin, ParseOrigin.ai);
    expect(isNotUnderstood(r), isFalse);
  });

  test('AI throwing → local result kept', () async {
    final ai = FakeAiService(error: StateError('quota'));
    final r = await smartParse(
      gibberish,
      local: local,
      ai: ai,
      aiEnabled: true,
    );
    expect(r, local.parse(gibberish));
    expect(r.type, ParseType.task);
    expect(isNotUnderstood(r), isTrue);
  });

  test('AI returning null or an empty title → local result kept', () async {
    for (final answer in [null, aiAnswer.copyWith(title: ' ')]) {
      final ai = FakeAiService(result: answer);
      final r = await smartParse(
        gibberish,
        local: local,
        ai: ai,
        aiEnabled: true,
      );
      expect(r.origin, ParseOrigin.local);
    }
  });

  test('AI timing out (an error from the service) → local result', () async {
    final ai = FakeAiService(error: TimeoutException('slow'));
    final r = await smartParse(
      gibberish,
      local: local,
      ai: ai,
      aiEnabled: true,
    );
    expect(r.origin, ParseOrigin.local);
  });

  test('confident local parses never call the AI', () async {
    final ai = FakeAiService(result: aiAnswer);
    final r = await smartParse(
      'tomorrow 9am gym',
      local: local,
      ai: ai,
      aiEnabled: true,
    );
    expect(ai.calls, isEmpty);
    expect(r.title, 'gym');
  });

  test('AI disabled by the user or unavailable → not called', () async {
    final off = FakeAiService(result: aiAnswer);
    await smartParse(gibberish, local: local, ai: off, aiEnabled: false);
    expect(off.calls, isEmpty);

    final missing = FakeAiService(result: aiAnswer, available: false);
    await smartParse(gibberish, local: local, ai: missing, aiEnabled: true);
    expect(missing.calls, isEmpty);

    final r = await smartParse(
      gibberish,
      local: local,
      ai: const DisabledAiService(),
      aiEnabled: true,
    );
    expect(r.origin, ParseOrigin.local);
  });

  test('unknown course ids from the AI are dropped', () async {
    final ai = FakeAiService(
      result: aiAnswer.copyWith(type: ParseType.classExtra, courseId: 'nope'),
    );
    final r = await smartParse(
      gibberish,
      local: local,
      ai: ai,
      aiEnabled: true,
    );
    expect(r.courseId, isNull);

    ai.result = aiAnswer.copyWith(courseId: 'c-dm');
    final known = await smartParse(
      gibberish,
      local: local,
      ai: ai,
      aiEnabled: true,
    );
    expect(known.courseId, 'c-dm');
  });

  test('unrecognised My Rules lines reach the AI context and prompt', () async {
    final ai = FakeAiService(result: aiAnswer);
    await smartParse(gibberish, local: local, ai: ai, aiEnabled: true);
    expect(ai.contexts.single.userRules, isEmpty);
    expect(
      parsePrompt(gibberish, ai.contexts.single),
      isNot(contains('habits')),
    );

    await smartParse(
      gibberish,
      local: local,
      ai: ai,
      aiEnabled: true,
      userRules: const ['I am a night owl'],
    );
    final ctx = ai.contexts.last;
    expect(ctx.userRules, ['I am a night owl']);
    expect(ctx.courses, local.courses);
    expect(ctx.now, clock.now());
    final prompt = parsePrompt(gibberish, ctx);
    expect(prompt, contains("The student's own habits"));
    expect(prompt, contains('- I am a night owl'));
    expect(prompt, contains('id=c-dm code=SWE403'));
  });

  test('ParseResult.fromJson reads the AI schema', () {
    final r = ParseResult.fromJson(const {
      'type': 'task',
      'title': ' Essay ',
      'date': '2026-10-30',
      'start': '17:00',
      'estimateMinutes': 90,
      'category': 'nonsense',
      'confidence': 3,
      'tags': ['uni', 4],
    });
    expect(r.type, ParseType.task);
    expect(r.title, 'Essay');
    expect(r.date, const LocalDate(2026, 10, 30));
    expect(r.start, 17 * 60);
    expect(r.dueAt, DateTime(2026, 10, 30, 17));
    expect(r.estimateMinutes, 90);
    expect(r.confidence, 1);
    expect(r.tags, ['uni']);
    expect(r.origin, ParseOrigin.ai);

    final bad = ParseResult.fromJson(const {'type': '??', 'date': '31/02'});
    expect(bad.type, ParseType.task);
    expect(bad.date, isNull);
  });

  test('ParseResult.fromJson reads wish fields and rejects unsafe links', () {
    final r = ParseResult.fromJson(const {
      'type': 'someday',
      'title': 'Keyboard',
      'wishKind': 'thing',
      'priceMinor': 35000,
      'priceCurrency': 'myr',
      'link': 'shop.example/k',
      'place': 'Low Yat',
    });
    expect(r.wishKind, WishKind.thing);
    expect(r.priceMinor, 35000);
    expect(r.priceCurrency, 'MYR');
    expect(r.link, 'https://shop.example/k');
    expect(r.venue, 'Low Yat');

    final unsafe = ParseResult.fromJson(const {
      'type': 'someday',
      'title': 'X',
      'link': 'javascript:alert(1)',
    });
    expect(unsafe.link, isNull);

    final notAWish = ParseResult.fromJson(const {
      'type': 'task',
      'title': 'X',
      'wishKind': 'thing',
      'priceMinor': 100,
      'link': 'https://a.example',
    });
    expect(notAWish.wishKind, isNull);
    expect(notAWish.priceMinor, isNull);
    expect(notAWish.link, isNull);
  });

  test('aiStatusOf', () {
    expect(aiStatusOf(available: false, enabled: true), AiStatus.notConfigured);
    expect(aiStatusOf(available: true, enabled: true), AiStatus.ready);
    expect(
      aiStatusOf(available: true, enabled: false),
      AiStatus.disabledByUser,
    );
  });
}
