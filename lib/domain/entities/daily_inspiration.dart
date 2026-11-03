import 'package:equatable/equatable.dart';

import 'app_settings.dart';
import 'json_helpers.dart';
import 'time_types.dart';

enum InspirationKind { quote, verse }

/// A quote waiting to be shown.
class QuoteEntry extends Equatable {
  const QuoteEntry(this.text, this.author);

  factory QuoteEntry.fromJson(Map<String, Object?> json) => QuoteEntry(
    json['text'] as String? ?? '',
    json['author'] as String? ?? '',
  );

  final String text;
  final String author;

  Map<String, Object?> toJson() => {'text': text, 'author': author};

  @override
  List<Object?> get props => [text, author];
}

/// What Today shows on [date]. Once chosen it stays until the date changes.
class DailyInspiration extends Equatable {
  const DailyInspiration({
    required this.date,
    required this.kind,
    required this.text,
    this.source = '',
    this.translation,
    this.fromZenQuotes = false,
  });

  factory DailyInspiration.fromJson(Map<String, Object?> json) =>
      DailyInspiration(
        date: LocalDate.parse(json['date']! as String),
        kind: JsonX.readEnum(
          InspirationKind.values,
          json['kind'],
          InspirationKind.quote,
        ),
        text: json['text']! as String,
        source: json['source'] as String? ?? '',
        translation: json['translation'] as String?,
        fromZenQuotes: json['fromZenQuotes'] as bool? ?? false,
      );

  final LocalDate date;
  final InspirationKind kind;
  final String text;

  /// A quote's author (may be empty) or a verse's reference.
  final String source;

  /// `NLT`, for verses.
  final String? translation;

  /// ZenQuotes asks for a visible link when its quotes are shown.
  final bool fromZenQuotes;

  Map<String, Object?> toJson() => {
    'date': date.toIso(),
    'kind': kind.name,
    'text': text,
    'source': source,
    'translation': translation,
    'fromZenQuotes': fromZenQuotes,
  };

  @override
  List<Object?> get props => [
    date,
    kind,
    text,
    source,
    translation,
    fromZenQuotes,
  ];
}

/// What is kept on the device: today's choice, the choice it was made under,
/// the unused fetched quotes, and the NLT verses fetched so far by reference.
class InspirationState extends Equatable {
  const InspirationState({
    this.current,
    this.mode = InspirationMode.quote,
    this.quotes = const [],
    this.verses = const {},
  });

  factory InspirationState.fromJson(Map<String, Object?> json) {
    final current = json['current'];
    final quotes = json['quotes'];
    final verses = json['verses'];
    return InspirationState(
      current: current is Map<String, Object?>
          ? DailyInspiration.fromJson(current)
          : null,
      mode: JsonX.readEnum(
        InspirationMode.values,
        json['mode'],
        InspirationMode.quote,
      ),
      quotes: quotes is List
          ? [
              for (final q in quotes.whereType<Map<String, Object?>>())
                QuoteEntry.fromJson(q),
            ]
          : const [],
      verses: verses is Map<String, Object?>
          ? {
              for (final e in verses.entries)
                if (e.value case final String text) e.key: text,
            }
          : const {},
    );
  }

  final DailyInspiration? current;
  final InspirationMode mode;
  final List<QuoteEntry> quotes;
  final Map<String, String> verses;

  Map<String, Object?> toJson() => {
    'current': current?.toJson(),
    'mode': mode.name,
    'quotes': [for (final q in quotes) q.toJson()],
    'verses': verses,
  };

  @override
  List<Object?> get props => [current, mode, quotes, verses];
}
