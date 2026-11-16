import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sela/data/services/ai_http.dart';
import 'package:sela/data/services/byok_text_ai.dart';
import 'package:sela/domain/entities/ai_engine.dart';
import 'package:sela/domain/parsing/parse_context.dart';
import 'package:sela/domain/parsing/parse_result.dart';
import 'package:sela/domain/services/ai_outcome.dart';

import '../../helpers/fake_services.dart';

/// Records what was sent and answers with [status] / [body].
class _Wire {
  _Wire(this.body, {this.status = 200});

  final Object body;
  final int status;
  Uri? uri;
  Map<String, String>? headers;
  Map<String, Object?>? sent;

  Future<AiHttpResponse> call(
    Uri uri,
    Map<String, String> headers,
    Map<String, Object?> body,
  ) async {
    this.uri = uri;
    this.headers = headers;
    sent = body;
    final b = this.body;
    return AiHttpResponse(status, b is String ? b : jsonEncode(b));
  }
}

const _answer = '{"type":"event","title":"Rapat hima","start":"19:00"}';
final _ctx = ParseContext(now: DateTime(2026, 11, 16, 10));

void main() {
  late FakeAiKeyStore keys;
  final reports = <AiCallReport>[];

  ByokTextAi ai(EngineChoice<TextAiProvider> choice, _Wire wire) => ByokTextAi(
    choice: choice,
    keys: keys,
    transport: wire.call,
    onReport: reports.add,
  );

  setUp(() {
    reports.clear();
    keys = FakeAiKeyStore()
      ..keys.addAll({
        'gemini': 'g-key',
        'openai': 'o-key',
        'claude': 'c-key',
        'openrouter': 'r-key',
      });
  });

  test(
    'Gemini: key in a header, never in the address; reads the answer',
    () async {
      final wire = _Wire({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': _answer},
              ],
            },
          },
        ],
        'usageMetadata': {'totalTokenCount': 321},
      });
      final r = await ai(
        const EngineChoice(TextAiProvider.gemini),
        wire,
      ).parse('rapat hima jam 7 malam', _ctx);
      expect(r?.type, ParseType.event);
      expect(r?.title, 'Rapat hima');
      expect(r?.start, 19 * 60);
      expect(wire.uri.toString(), contains('gemini-2.5-flash:generateContent'));
      expect(wire.uri.toString(), isNot(contains('g-key')));
      expect(wire.headers, {'x-goog-api-key': 'g-key'});
      expect(jsonEncode(wire.sent), isNot(contains('g-key')));
      expect(reports.single.outcome, AiOutcome.ok);
      expect(reports.single.tokens, 321);
    },
  );

  test('OpenAI: bearer key, chosen model, JSON wrapped in prose', () async {
    final wire = _Wire({
      'choices': [
        {
          'message': {'content': 'Sure!\n```json\n$_answer\n```'},
        },
      ],
      'usage': {'total_tokens': 50},
    });
    final r = await ai(
      const EngineChoice(TextAiProvider.openai, model: 'my-model'),
      wire,
    ).parse('x', _ctx);
    expect(r?.title, 'Rapat hima');
    expect(wire.uri.toString(), 'https://api.openai.com/v1/chat/completions');
    expect(wire.headers, {'Authorization': 'Bearer o-key'});
    expect(wire.sent?['model'], 'my-model');
    expect(reports.single.tokens, 50);
  });

  test('custom: own address, no key needed, model required', () async {
    final wire = _Wire({
      'choices': [
        {
          'message': {'content': _answer},
        },
      ],
    });
    const choice = EngineChoice(
      TextAiProvider.custom,
      baseUrl: 'http://localhost:8080/v1/',
      model: 'llama',
    );
    expect((await ai(choice, wire).parse('x', _ctx))?.title, 'Rapat hima');
    expect(wire.uri.toString(), 'http://localhost:8080/v1/chat/completions');
    expect(wire.headers, isEmpty);

    final noModel = _Wire('{}');
    const bare = EngineChoice(TextAiProvider.custom, baseUrl: 'http://x/v1');
    expect(await ai(bare, noModel).parse('x', _ctx), isNull);
    expect(noModel.uri, isNull, reason: 'nothing is sent without a model');
  });

  test(
    'Claude: version header, skips thinking blocks, adds up tokens',
    () async {
      final wire = _Wire({
        'stop_reason': 'end_turn',
        'content': [
          {'type': 'thinking', 'thinking': ''},
          {'type': 'text', 'text': _answer},
        ],
        'usage': {'input_tokens': 400, 'output_tokens': 60},
      });
      final r = await ai(
        const EngineChoice(TextAiProvider.claude),
        wire,
      ).parse('x', _ctx);
      expect(r?.title, 'Rapat hima');
      expect(wire.uri.toString(), 'https://api.anthropic.com/v1/messages');
      expect(wire.headers, {
        'x-api-key': 'c-key',
        'anthropic-version': '2026-10-21',
      });
      expect(wire.sent?['model'], 'claude-opus-5-5');
      expect(wire.sent?.containsKey('temperature'), isFalse);
      expect(reports.single.tokens, 460);
    },
  );

  test('Claude refusal keeps the local parse', () async {
    final wire = _Wire({
      'stop_reason': 'refusal',
      'content': <Object>[],
      'usage': {'input_tokens': 10, 'output_tokens': 0},
    });
    expect(
      await ai(
        const EngineChoice(TextAiProvider.claude),
        wire,
      ).parse('x', _ctx),
      isNull,
    );
    expect(reports.single.outcome, AiOutcome.failed);
  });

  test('errors become outcomes, never exceptions', () async {
    Future<AiOutcome> outcome(
      _Wire wire, [
      TextAiProvider p = TextAiProvider.openai,
    ]) => ai(EngineChoice(p), wire).test(_ctx);

    expect(await outcome(_Wire('{}', status: 401)), AiOutcome.invalidKey);
    expect(
      await outcome(
        _Wire(
          '{"error":{"status":"INVALID_ARGUMENT","message":"API key not valid."}}',
          status: 400,
        ),
        TextAiProvider.gemini,
      ),
      AiOutcome.invalidKey,
    );
    expect(await outcome(_Wire('{}', status: 429)), AiOutcome.usedUp);
    expect(await outcome(_Wire('{}', status: 402)), AiOutcome.usedUp);
    expect(await outcome(_Wire('oops', status: 500)), AiOutcome.failed);
    expect(await outcome(_Wire('not json')), AiOutcome.failed);

    final offline = ByokTextAi(
      choice: const EngineChoice(TextAiProvider.openai),
      keys: keys,
      transport: (_, _, _) => throw Exception('offline'),
    );
    expect(await offline.parse('x', _ctx), isNull);
  });

  test('a missing key is reported without sending anything', () async {
    keys.keys.clear();
    final wire = _Wire('{}');
    expect(
      await ai(
        const EngineChoice(TextAiProvider.gemini),
        wire,
      ).parse('x', _ctx),
      isNull,
    );
    expect(wire.uri, isNull);
    expect(reports.single.outcome, AiOutcome.invalidKey);
  });
}
