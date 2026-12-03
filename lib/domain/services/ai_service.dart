import '../parsing/parse_context.dart';
import '../parsing/parse_result.dart';

/// Optional AI help through the user's selected provider. Implementations must
/// never throw for normal failures: no answer = `null` / empty list.
abstract interface class AiService {
  /// Whether the provider has the configuration and credentials it needs.
  bool get isAvailable;

  /// Structured reading of [text], or null when the AI can't help.
  Future<ParseResult?> parse(String text, ParseContext ctx);
}

/// How the AI looks to the user (Settings).
enum AiStatus {
  /// An AI provider is not configured with usable credentials.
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
