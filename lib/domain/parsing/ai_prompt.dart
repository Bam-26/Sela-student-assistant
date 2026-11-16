import '../entities/expense.dart';
import '../entities/item.dart' show WishKind;
import '../entities/time_types.dart';
import 'money_parser.dart';
import 'parse_context.dart';
import 'parse_result.dart';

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

/// The JSON fields, for providers that are not given a response schema
/// (names match `ParseResult.fromJson`).
final parseFieldsHint =
    """
Answer with one JSON object and nothing else. Fields (null or omitted when unknown):
type (${ParseType.values.map((t) => t.name).join(' | ')}), title (string),
date (YYYY-MM-DD), start (HH:mm), end (HH:mm), venue (string), courseId (string),
amountMinor (integer), currency (string), category (${ExpenseCategory.values.map((c) => c.name).join(' | ')}),
tags (array of strings), confidence (number 0..1),
wishKind (${WishKind.values.map((k) => k.name).join(' | ')}), priceMinor (integer),
priceCurrency (string), link (string), place (string).""";

/// The first JSON object in [text] (models sometimes wrap it in prose or a
/// code fence), or null.
String? firstJsonObject(String text) {
  final start = text.indexOf('{');
  final end = text.lastIndexOf('}');
  return start < 0 || end <= start ? null : text.substring(start, end + 1);
}
