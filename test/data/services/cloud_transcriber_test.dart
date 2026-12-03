import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sela/data/services/ai_http.dart';
import 'package:sela/data/services/cloud_transcriber.dart';
import 'package:sela/domain/entities/ai_engine.dart';
import 'package:sela/domain/services/ai_outcome.dart';

import '../../helpers/fake_services.dart';

final _wav = Uint8List.fromList([82, 73, 70, 70]);

void main() {
  late FakeAiKeyStore keys;
  Uri? uri;
  Map<String, String>? headers;
  Map<String, String>? fields;
  Map<String, Object?>? json;

  CloudTranscriber make(
    EngineChoice<VoiceAiProvider> choice, {
    int status = 200,
    String body = '{"text":" rapat hima jam 7 "}',
  }) => CloudTranscriber(
    choice: choice,
    keys: keys,
    upload: (u, h, f, w) async {
      uri = u;
      headers = h;
      fields = f;
      expect(w, _wav);
      return AiHttpResponse(status, body);
    },
    postJson: (u, h, b) async {
      uri = u;
      headers = h;
      json = b;
      return AiHttpResponse(status, body);
    },
  );

  setUp(() {
    uri = headers = fields = json = null;
    keys = FakeAiKeyStore()
      ..keys.addAll({
        'elevenlabs': 'e-key',
        'openai': 'o-key',
        'groq': 'q-key',
        'gemini': 'g-key',
      });
  });

  test('ElevenLabs Scribe: key header, model, language hint', () async {
    final r = await make(const EngineChoice(VoiceAiProvider.elevenLabs))
        .transcribe(_wav, localeId: 'id_ID');
    expect(r, (AiOutcome.ok, 'rapat hima jam 7'));
    expect(uri.toString(), 'https://api.elevenlabs.io/v1/speech-to-text');
    expect(headers, {'xi-api-key': 'e-key'});
    expect(fields, {'model_id': 'scribe_v2', 'language_code': 'id'});
  });

  test('no language hint when Sela listens in the phone language', () async {
    await make(const EngineChoice(VoiceAiProvider.elevenLabs)).transcribe(_wav);
    expect(fields, {'model_id': 'scribe_v2'});
  });

  test('OpenAI and Groq share the transcription format', () async {
    await make(const EngineChoice(VoiceAiProvider.openai)).transcribe(_wav);
    expect(uri.toString(), 'https://api.openai.com/v1/audio/transcriptions');
    expect(headers, {'Authorization': 'Bearer o-key'});
    expect(fields, {'model': 'whisper-1'});

    await make(const EngineChoice(VoiceAiProvider.groq))
        .transcribe(_wav, localeId: 'en_US');
    expect(
      uri.toString(),
      'https://api.groq.com/openai/v1/audio/transcriptions',
    );
    expect(headers, {'Authorization': 'Bearer q-key'});
    expect(fields, {'model': 'whisper-large-v3', 'language': 'en'});
  });

  test('custom: own address and model, key optional', () async {
    const choice = EngineChoice(
      VoiceAiProvider.custom,
      baseUrl: 'http://192.168.1.5:8000/v1/',
      model: 'faster-whisper',
    );
    expect((await make(choice).transcribe(_wav)).$2, 'rapat hima jam 7');
    expect(uri.toString(), 'http://192.168.1.5:8000/v1/audio/transcriptions');
    expect(headers, isEmpty);

    uri = null;
    const noModel = EngineChoice(VoiceAiProvider.custom, baseUrl: 'http://x');
    expect((await make(noModel).transcribe(_wav)).$1, AiOutcome.failed);
    expect(uri, isNull);
  });

  test('Gemini audio sends the clip inline and reads the reply', () async {
    final r = await make(
      const EngineChoice(VoiceAiProvider.geminiAudio),
      body: jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': 'beli susu besok'},
              ],
            },
          },
        ],
      }),
    ).transcribe(_wav);
    expect(r, (AiOutcome.ok, 'beli susu besok'));
    expect(uri.toString(), contains(':generateContent'));
    expect(uri.toString(), isNot(contains('g-key')));
    expect(headers, {'x-goog-api-key': 'g-key'});
    expect(jsonEncode(json), contains(base64Encode(_wav)));
  });

  test('problems: ElevenLabs answers 401 for a used-up quota too', () async {
    Future<AiOutcome> outcome(int status, String body) async => (await make(
      const EngineChoice(VoiceAiProvider.elevenLabs),
      status: status,
      body: body,
    ).transcribe(_wav)).$1;

    expect(
      await outcome(401, '{"detail":{"status":"quota_exceeded"}}'),
      AiOutcome.usedUp,
    );
    expect(
      await outcome(401, '{"detail":{"status":"invalid_api_key"}}'),
      AiOutcome.invalidKey,
    );
    expect(await outcome(500, 'oops'), AiOutcome.failed);
    expect(await outcome(200, '{"text":"  "}'), AiOutcome.failed);
    expect(await outcome(200, 'not json'), AiOutcome.failed);
  });

  test('a missing key sends nothing', () async {
    keys.keys.clear();
    final r = await make(const EngineChoice(VoiceAiProvider.elevenLabs))
        .transcribe(_wav);
    expect(r.$1, AiOutcome.invalidKey);
    expect(uri, isNull);
  });
}
