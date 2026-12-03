import '../../domain/parsing/parse_context.dart';
import '../../domain/parsing/parse_result.dart';
import '../../domain/services/ai_service.dart';

/// Used when the user has no configured text AI provider.
class DisabledAiService implements AiService {
  const DisabledAiService();

  @override
  bool get isAvailable => false;

  @override
  Future<ParseResult?> parse(String text, ParseContext ctx) async => null;
}
