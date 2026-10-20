import 'package:equatable/equatable.dart';

/// One structured rule understood from a "My Rules" line (SPEC F8).
sealed class Rule extends Equatable {
  const Rule();
}

/// Tasks whose title or tags contain one of [keywords] need a block of at
/// least [minutes].
class MinBlockRule extends Rule {
  const MinBlockRule(this.keywords, this.minutes);

  /// Lower-case, without `#`.
  final List<String> keywords;
  final int minutes;

  @override
  List<Object?> get props => [keywords, minutes];
}

/// No meal suggestions in gaps shorter than [minutes].
class NoMealUnderRule extends Rule {
  const NoMealUnderRule(this.minutes);

  final int minutes;

  @override
  List<Object?> get props => [minutes];
}

/// No study suggestions at or after [minutes] (minutes of day).
class QuietAfterRule extends Rule {
  const QuietAfterRule(this.minutes);

  final int minutes;

  @override
  List<Object?> get props => [minutes];
}

/// No study suggestions before [minutes] (minutes of day).
class QuietBeforeRule extends Rule {
  const QuietBeforeRule(this.minutes);

  final int minutes;

  @override
  List<Object?> get props => [minutes];
}

/// What Sela understood from one non-empty line of the rules note.
class RuleLine extends Equatable {
  const RuleLine({
    required this.index,
    required this.text,
    this.rules = const [],
  });

  /// 0-based line number in the markdown.
  final int index;

  /// The line without list markers.
  final String text;
  final List<Rule> rules;

  bool get understood => rules.isNotEmpty;

  @override
  List<Object?> get props => [index, text, rules];
}

/// All rules of the "My Rules" note, merged.
class ExtractedRules extends Equatable {
  const ExtractedRules({
    this.minBlocks = const [],
    this.noMealSuggestionUnderMinutes,
    this.quietAfter,
    this.quietBefore,
    this.unrecognized = const [],
    this.lines = const [],
  });

  static const empty = ExtractedRules();

  final List<MinBlockRule> minBlocks;
  final int? noMealSuggestionUnderMinutes;

  /// Minutes of day; the earliest one wins when several lines set it.
  final int? quietAfter;

  /// Minutes of day; the latest one wins when several lines set it.
  final int? quietBefore;

  /// Lines Sela could not turn into rules (kept as free text for the AI).
  final List<String> unrecognized;

  /// Every non-empty line with what was understood (for the rules UI).
  final List<RuleLine> lines;

  /// The longest block a task with [title] and [tags] needs by the
  /// minBlock rules, or null when none matches.
  int? minBlockFor(String title, Iterable<String> tags) {
    final lowerTitle = title.toLowerCase();
    final lowerTags = {for (final t in tags) t.toLowerCase()};
    int? best;
    for (final rule in minBlocks) {
      final hit = rule.keywords.any(
        (k) => lowerTitle.contains(k) || lowerTags.any((t) => t.contains(k)),
      );
      if (hit && (best == null || rule.minutes > best)) best = rule.minutes;
    }
    return best;
  }

  @override
  List<Object?> get props => [
    minBlocks,
    noMealSuggestionUnderMinutes,
    quietAfter,
    quietBefore,
    unrecognized,
    lines,
  ];
}
