/// AI settings in one place, so the model is easy to update.
abstract final class AiConfig {
  /// Gemini model used through Firebase AI Logic (Gemini Developer API).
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

  /// Give up (and keep the local parse) after this long.
  static const Duration timeout = Duration(seconds: 12);
}
