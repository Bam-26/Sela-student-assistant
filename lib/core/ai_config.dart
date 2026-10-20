/// AI settings in one place, so the model is easy to update.
abstract final class AiConfig {
  /// Gemini model used through Firebase AI Logic (Gemini Developer API).
  static const String model = 'gemini-2.5-flash';

  /// Give up (and keep the local parse) after this long.
  static const Duration timeout = Duration(seconds: 8);
}
