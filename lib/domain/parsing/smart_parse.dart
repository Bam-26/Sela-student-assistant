import '../services/ai_service.dart';
import 'local_parser.dart';
import 'parse_context.dart';
import 'parse_result.dart';

/// The smart-input pipeline (SPEC F6): the local parser first; when its
/// confidence is below [LocalParser.aiThreshold] and AI is enabled and
/// available, ask the AI. Any AI failure (null, error, timeout, empty
/// title) silently keeps the local result. [userRules] (unrecognised
/// "My Rules" lines) go to the AI as context.
Future<ParseResult> smartParse(
  String text, {
  required LocalParser local,
  required AiService ai,
  required bool aiEnabled,
  ParseContext? context,
  List<String> userRules = const [],
}) async {
  final result = local.parse(text);
  if (result.repeatIssue || result.confidence >= LocalParser.aiThreshold) {
    return result;
  }
  if (!aiEnabled || !ai.isAvailable || text.trim().isEmpty) return result;
  try {
    final ctx = context ?? local.context;
    final answer = await ai.parse(
      text.trim(),
      userRules.isEmpty ? ctx : ctx.withUserRules(userRules),
    );
    if (answer == null || answer.title.trim().isEmpty) return result;
    final knownCourse =
        answer.courseId == null ||
        local.courses.any((c) => c.id == answer.courseId);
    return answer.copyWith(
      courseId: knownCourse ? answer.courseId : null,
      currency: answer.type.isMoney
          ? (answer.currency ?? local.settings.currency)
          : answer.currency,
      priceCurrency: answer.priceMinor != null
          ? (answer.priceCurrency ?? local.settings.currency)
          : null,
      matchedSpans: result.matchedSpans,
      origin: ParseOrigin.ai,
    );
  } on Object {
    return result;
  }
}

/// Whether the preview should say "Sela didn't quite get it" (saved as a
/// plain task): low confidence and no AI answer.
bool isNotUnderstood(ParseResult r) =>
    r.origin == ParseOrigin.local && r.confidence < LocalParser.aiThreshold;
