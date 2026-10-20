import '../entities/course.dart';

/// What a parser (local or AI) needs to know besides the text.
class ParseContext {
  const ParseContext({
    required this.now,
    this.currency = 'MYR',
    this.courses = const [],
    this.languageCode,
  });

  final DateTime now;

  /// Default currency for amounts without one.
  final String currency;
  final List<Course> courses;

  /// UI language (`en`, `id`), a hint for the AI.
  final String? languageCode;
}
