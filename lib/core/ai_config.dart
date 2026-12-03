/// AI settings in one place, so the model is easy to update.
abstract final class AiConfig {
  /// Default Gemini model for the user's own API key.
  static const String model = 'gemini-2.5-flash';

  /// Bring-your-own-key endpoints and default models. The user can type
  /// another model in Settings, so a renamed model never needs an update.
  static const String geminiBase =
      'https://generativelanguage.googleapis.com/v1beta';
  static const String openAiBase = 'https://api.openai.com/v1';
  static const String openAiModel = 'gpt-5-mini';
  static const String openRouterBase = 'https://openrouter.ai/api/v1';
  static const String openRouterModel = 'google/gemini-2.5-flash';
  static const String claudeBase = 'https://api.anthropic.com/v1';
  static const String claudeVersion = '2026-10-21';
  static const String claudeModel = 'claude-opus-5-5';

  static const String elevenLabsBase = 'https://api.elevenlabs.io/v1';
  static const String elevenLabsModel = 'scribe_v2';
  static const String openAiVoiceModel = 'whisper-1';
  static const String groqBase = 'https://api.groq.com/openai/v1';
  static const String groqVoiceModel = 'whisper-large-v3';

  /// Uploading a clip and waiting for its transcript may take longer.
  static const Duration voiceTimeout = Duration(seconds: 30);

  /// After a cloud voice engine could not be reached, use the phone's
  /// speech for this long before trying it again.
  static const Duration voiceRetryAfter = Duration(minutes: 5);

  /// Give up (and keep the local parse) after this long.
  static const Duration timeout = Duration(seconds: 12);
}
