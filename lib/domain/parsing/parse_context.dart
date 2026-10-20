import '../entities/course.dart';

/// What a parser (local or AI) needs to know besides the text.
class ParseContext {
  const ParseContext({
    required this.now,
    this.currency = 'MYR',
    this.courses = const [],
    this.languageCode,
    this.userRules = const [],
  });

  final DateTime now;

  /// Default currency for amounts without one.
  final String currency;
  final List<Course> courses;

  /// UI language (`en`, `id`), a hint for the AI.
  final String? languageCode;

  /// "My Rules" lines the rule extractor did not understand (SPEC F8: sent
  /// to the AI as free-text context). Never the rest of the database.
  final List<String> userRules;

  ParseContext withUserRules(List<String> rules) => ParseContext(
    now: now,
    currency: currency,
    courses: courses,
    languageCode: languageCode,
    userRules: rules,
  );
}
