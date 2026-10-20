import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';

import '../../core/ai_config.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/time_types.dart';
import '../../domain/parsing/money_parser.dart';
import '../../domain/parsing/parse_context.dart';
import '../../domain/parsing/parse_result.dart';
import '../../domain/services/ai_service.dart';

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

  @override
  Future<List<String>> interpretRules(String markdown) async {
    try {
      final model = FirebaseAI.googleAI().generativeModel(
        model: AiConfig.model,
        generationConfig: GenerationConfig(
          temperature: 0.1,
          responseMimeType: 'application/json',
          responseSchema: Schema.array(items: Schema.string()),
        ),
      );
      final response = await model
          .generateContent([
            Content.text(
              'Rewrite each scheduling rule below as one short English line '
              '(e.g. "minBlock(paper, 120)", "quietAfter(22:00)"). '
              'Return a JSON array of strings.\n\n$markdown',
            ),
          ])
          .timeout(AiConfig.timeout);
      final json = jsonDecode(response.text ?? '[]');
      return json is List ? json.whereType<String>().toList() : const [];
    } on Object {
      return const [];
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
  ],
);

/// The instruction sent with the user's text.
String parsePrompt(String text, ParseContext ctx) {
  final today = LocalDate.fromDateTime(ctx.now);
  final courses = ctx.courses
      .map((c) => '- id=${c.id} code=${c.code} title=${c.title}')
      .join('\n');
  return '''
You read one line typed by a university student (English, Indonesian or Malay)
into a planner app and return JSON only.
Now: ${today.toIso()} (ISO weekday ${today.weekday}) ${MinutesOfDay.format(MinutesOfDay.fromDateTime(ctx.now))}.
Types: task (to do, maybe with a due date), event (fixed time), note, someday
(vague idea, no date), expense (money spent), classExtra (replacement/extra class
of a course), classCancel (a course's class is cancelled).
Rules: a bare hour 1-7 without am/pm means 13:00-19:00. Dates as YYYY-MM-DD,
times as HH:mm. "title" is short, without the date/time/venue words.
Money: amountMinor in minor units of the currency (${ctx.currency} has
${currencyDecimals(ctx.currency)} decimals; IDR has 0). Default currency ${ctx.currency}.
courseId must be one of these ids or null:
${courses.isEmpty ? '(no courses)' : courses}
confidence: 0..1, how sure you are.
Text: """$text"""''';
}
