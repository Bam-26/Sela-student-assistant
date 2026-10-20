import '../parsing/parse_context.dart';
import '../parsing/parse_result.dart';

/// Optional AI help (Gemini via Firebase AI Logic). Implementations must
/// never throw for normal failures: no answer = `null` / empty list.
abstract interface class AiService {
  /// Whether this service can answer at all (Firebase configured).
  bool get isAvailable;

  /// Structured reading of [text], or null when the AI can't help.
  Future<ParseResult?> parse(String text, ParseContext ctx);

  /// Turns free-text "My Rules" into short normalised rule lines (used by a
  /// later increment). Empty when unavailable.
  Future<List<String>> interpretRules(String markdown);
}

/// How the AI looks to the user (Settings).
enum AiStatus {
  /// Firebase is not set up yet (placeholder `firebase_options.dart`).
  notConfigured,

  /// Configured and enabled.
  ready,

  /// Configured, but switched off in Settings.
  disabledByUser,
}

/// [AiStatus] from the two inputs.
AiStatus aiStatusOf({required bool available, required bool enabled}) {
  if (!available) return AiStatus.notConfigured;
  return enabled ? AiStatus.ready : AiStatus.disabledByUser;
}
