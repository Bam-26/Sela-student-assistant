import '../domain/entities/ai_endpoint.dart';
import '../domain/entities/ai_engine.dart';
import 'ai_config.dart';

/// A ready-made address for a custom (OpenAI-compatible) engine.
class CustomPreset {
  const CustomPreset(this.name, this.baseUrl, this.model);

  final String name;
  final String baseUrl;
  final String model;
}

/// Brand names and where to get a key. Names are product names, not UI
/// copy, so they are not translated.
abstract final class AiCatalog {
  static String textName(TextAiProvider p) => switch (p) {
    TextAiProvider.gemini => 'Gemini',
    TextAiProvider.openai => 'OpenAI',
    TextAiProvider.claude => 'Claude',
    TextAiProvider.openRouter => 'OpenRouter',
    TextAiProvider.custom => 'Custom',
  };

  static String voiceName(VoiceAiProvider p) => switch (p) {
    VoiceAiProvider.elevenLabs => 'ElevenLabs',
    VoiceAiProvider.openai => 'OpenAI',
    VoiceAiProvider.groq => 'Groq',
    VoiceAiProvider.geminiAudio => 'Gemini audio',
    VoiceAiProvider.custom => 'Custom',
  };

  /// The model used when the user leaves the field empty (null: custom,
  /// which has no default).
  static String? defaultTextModel(TextAiProvider p) => switch (p) {
    TextAiProvider.gemini => AiConfig.model,
    TextAiProvider.openai => AiConfig.openAiModel,
    TextAiProvider.claude => AiConfig.claudeModel,
    TextAiProvider.openRouter => AiConfig.openRouterModel,
    TextAiProvider.custom => null,
  };

  /// Where the user creates a key for a key slot (null for custom).
  static String? keyUrl(String slot) => switch (slot) {
    'gemini' => 'https://aistudio.google.com/apikey',
    'openai' => 'https://platform.openai.com/api-keys',
    'claude' => 'https://console.anthropic.com/settings/keys',
    'openrouter' => 'https://openrouter.ai/keys',
    'elevenlabs' => 'https://elevenlabs.io/app/settings/api-keys',
    'groq' => 'https://console.groq.com/keys',
    _ => null,
  };

  /// Brand name of the account behind a key slot (for the key sheet title).
  static String slotName(String slot) => switch (slot) {
    'gemini' => 'Gemini',
    'openai' => 'OpenAI',
    'claude' => 'Claude',
    'openrouter' => 'OpenRouter',
    'elevenlabs' => 'ElevenLabs',
    'groq' => 'Groq',
    _ => 'Custom',
  };

  /// Starting points for a custom text engine (the model is left to the
  /// user: names change too often to ship).
  static const textPresets = [
    CustomPreset('Groq', 'https://api.groq.com/openai/v1', ''),
    CustomPreset('DeepSeek', 'https://api.deepseek.com/v1', 'deepseek-chat'),
    if (allowDevelopmentAiHttp)
      CustomPreset('LocalAI', 'http://localhost:8080/v1', ''),
  ];

  /// Starting points for a custom voice engine.
  static const voicePresets = [
    CustomPreset('OpenAI', 'https://api.openai.com/v1', 'whisper-1'),
    CustomPreset('Groq', 'https://api.groq.com/openai/v1', 'whisper-large-v3'),
    if (allowDevelopmentAiHttp)
      CustomPreset('LocalAI', 'http://localhost:8080/v1', 'whisper-1'),
  ];
}
