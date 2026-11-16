import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/ai_engine.dart';
import 'package:sela/domain/entities/app_settings.dart';

void main() {
  test('EngineChoice round-trips and ignores unknown providers', () {
    const choice = EngineChoice(
      VoiceAiProvider.custom,
      baseUrl: 'https://api.groq.com/openai/v1',
      model: 'whisper-large-v3',
    );
    expect(
      EngineChoice.fromJson(choice.toJson(), VoiceAiProvider.values),
      choice,
    );
    expect(
      EngineChoice.fromJson({'provider': 'nope'}, TextAiProvider.values),
      isNull,
    );
    expect(EngineChoice.fromJson(null, TextAiProvider.values), isNull);
  });

  test('settings keep the choices but never a key', () {
    const settings = AppSettings(
      textAi: EngineChoice(TextAiProvider.gemini),
      voiceAi: EngineChoice(VoiceAiProvider.elevenLabs),
    );
    final json = settings.toJson();
    expect(AppSettings.fromJson(json), settings);
    expect(json.toString().toLowerCase(), isNot(contains('key')));
    expect(settings.copyWith(textAi: null).textAi, isNull);
    expect(settings.copyWith(name: 'x').voiceAi, settings.voiceAi);
    // Settings saved by an older app have no AI choice.
    expect(AppSettings.fromJson(const {}).textAi, isNull);
  });

  test('OpenAI and Gemini keys are shared by text and voice', () {
    expect(
      voiceKeySlot(VoiceAiProvider.openai),
      textKeySlot(TextAiProvider.openai),
    );
    expect(
      voiceKeySlot(VoiceAiProvider.geminiAudio),
      textKeySlot(TextAiProvider.gemini),
    );
    expect(
      voiceKeySlot(VoiceAiProvider.custom),
      isNot(textKeySlot(TextAiProvider.custom)),
    );
  });

  test('engine status', () {
    EngineStatus s({
      bool chosen = true,
      bool custom = false,
      bool hasKey = false,
      String? baseUrl,
    }) => engineStatusOf(
      chosen: chosen,
      custom: custom,
      hasKey: hasKey,
      baseUrl: baseUrl,
    );
    expect(s(chosen: false), EngineStatus.off);
    expect(s(), EngineStatus.needsKey);
    expect(s(hasKey: true), EngineStatus.ready);
    expect(s(custom: true), EngineStatus.needsKey);
    expect(
      s(custom: true, baseUrl: 'http://localhost:8080/v1'),
      EngineStatus.ready,
    );
  });
}
