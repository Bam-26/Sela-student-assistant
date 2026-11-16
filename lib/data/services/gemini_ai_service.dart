import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';

import '../../core/ai_config.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/item.dart' show WishKind;
import '../../domain/parsing/ai_prompt.dart';
import '../../domain/parsing/parse_context.dart';
import '../../domain/parsing/parse_result.dart';
import '../../domain/services/ai_service.dart';

export '../../domain/parsing/ai_prompt.dart' show parsePrompt;

/// Gemini through Firebase AI Logic (Gemini Developer API backend), with
/// JSON output constrained by a schema matching [ParseResult]. Only built
/// after `Firebase.initializeApp` succeeded. Any error or a timeout → null.
class GeminiAiService implements AiService {
  GeminiAiService({GenerativeModel? model})
    : _model =
          model ??
          FirebaseAI.googleAI().generativeModel(
            model: AiConfig.model,
            generationConfig: GenerationConfig(
              temperature: 0.1,
              responseMimeType: 'application/json',
              responseSchema: parseSchema,
            ),
          );

  final GenerativeModel _model;

  @override
  bool get isAvailable => true;

  @override
  Future<ParseResult?> parse(String text, ParseContext ctx) async {
    try {
      final response = await _model
          .generateContent([Content.text(parsePrompt(text, ctx))])
          .timeout(AiConfig.timeout);
      final raw = response.text;
      if (raw == null || raw.trim().isEmpty) return null;
      final json = jsonDecode(raw);
      if (json is! Map<String, Object?>) return null;
      return ParseResult.fromJson(json);
    } on Object {
      return null;
    }
  }
}

/// The JSON schema Gemini must follow (field names = [ParseResult.toJson]).
final parseSchema = Schema.object(
  properties: {
    'type': Schema.enumString(
      enumValues: [for (final t in ParseType.values) t.name],
    ),
    'title': Schema.string(),
    'date': Schema.string(description: 'YYYY-MM-DD', nullable: true),
    'start': Schema.string(description: 'HH:mm, 24 h', nullable: true),
    'end': Schema.string(description: 'HH:mm, 24 h', nullable: true),
    'estimateMinutes': Schema.integer(nullable: true),
    'venue': Schema.string(nullable: true),
    'courseId': Schema.string(nullable: true),
    'amountMinor': Schema.integer(nullable: true),
    'currency': Schema.string(nullable: true),
    'category': Schema.enumString(
      enumValues: [for (final c in ExpenseCategory.values) c.name],
      nullable: true,
    ),
    'tags': Schema.array(items: Schema.string()),
    'confidence': Schema.number(minimum: 0, maximum: 1),
    'wishKind': Schema.enumString(
      enumValues: [for (final k in WishKind.values) k.name],
      nullable: true,
    ),
    'priceMinor': Schema.integer(nullable: true),
    'priceCurrency': Schema.string(nullable: true),
    'link': Schema.string(description: 'http(s) URL', nullable: true),
    'place': Schema.string(nullable: true),
  },
  optionalProperties: [
    'date',
    'start',
    'end',
    'estimateMinutes',
    'venue',
    'courseId',
    'amountMinor',
    'currency',
    'category',
    'tags',
    'wishKind',
    'priceMinor',
    'priceCurrency',
    'link',
    'place',
  ],
);
