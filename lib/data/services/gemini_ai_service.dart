import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';

import '../../core/ai_config.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/item.dart' show WishKind;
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

/// The instruction sent with the user's text.
String parsePrompt(String text, ParseContext ctx) {
  final today = LocalDate.fromDateTime(ctx.now);
  final courses = ctx.courses
      .map((c) => '- id=${c.id} code=${c.code} title=${c.title}')
      .join('\n');
  final rules = ctx.userRules.isEmpty
      ? ''
      : "The student's own habits (free text; respect them if relevant):\n"
            '${ctx.userRules.map((r) => '- $r').join('\n')}\n';
  return '''
You read one line typed by a university student (English, Indonesian or Malay)
into a planner app and return JSON only.
Now: ${today.toIso()} (ISO weekday ${today.weekday}) ${MinutesOfDay.format(MinutesOfDay.fromDateTime(ctx.now))}.
Types: task (to do, maybe with a due date), event (fixed time), note, someday
(a wish with no date), expense (money already spent), income (money received, such as
an allowance, salary, scholarship or transfer; "dpt uang jajan 1000rm" is income, with
no category), classExtra (replacement/extra class of a course), classCancel (a course's
class is cancelled). The text may mix English, Indonesian and casual abbreviations
(dpt = dapat, bsk = besok, mau = wants to, not done yet).
Wishes (type someday only; leave these fields null for other types):
- wishKind "thing": something they want to buy but have not bought. A price goes in
  priceMinor and priceCurrency, never in amountMinor, and the type is not expense.
- wishKind "activity": something they want to do or try. Where goes in place, how
  long goes in estimateMinutes.
- link: a web address from the text, if any. Never invent one.
Rules: a bare hour 1-7 without am/pm means 13:00-19:00. Dates as YYYY-MM-DD,
times as HH:mm. "title" is short, without the date/time/venue words.
Money: amountMinor and priceMinor in minor units of the currency (${ctx.currency} has
${currencyDecimals(ctx.currency)} decimals; IDR has 0). Default currency ${ctx.currency}.
courseId must be one of these ids or null:
${courses.isEmpty ? '(no courses)' : courses}
confidence: 0..1, how sure you are.
${rules}Text: """$text"""''';
}
