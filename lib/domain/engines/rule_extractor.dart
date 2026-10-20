import '../entities/rule.dart';
import 'rule_vocab.dart';

/// Gap assumed by a meal rule that names no duration ("don't suggest
/// eating in short gaps").
const int defaultNoMealUnderMinutes = 75;

final _negation = RegExp(
  r"\b(?:don't|dont|do not|no|never|not|stop|avoid|jangan|jgn|ga|gak|nggak|"
  r'ngga|enggak|tidak|tak|ndak|gausah|skip|tanpa)\b',
);
final _quietCue = RegExp(r'\b(?:quiet|tenang|rest|istirahat|off|libur)\b');
final _only = RegExp(r'\b(?:only|hanya|cuma|cuman|just)\b');
final _meal = RegExp(
  r'\b(?:eat|eating|meal|meals|lunch|dinner|breakfast|food|makan|maem|'
  r'sarapan)\b',
);
final _under = RegExp(
  r'\b(?:under|less than|below|shorter than|kurang dari|di ?bawah)\b',
);
final _minCue = RegExp(
  r'(?:\b(?:at least|minimum|min|minimal|paling (?:sedikit|nggak|gak|tidak)|'
  r'setidaknya|sekurang-kurangnya|needs?|requires?|takes?|butuh|perlu|'
  r'harus|wajib|must)\b|>=|≥)',
);
final _after = RegExp(
  r'\b(?:after|past|beyond|later than|from|setelah|sesudah|lewat|abis|habis|'
  r'lebih dari|di ?atas|mulai|dari)\s*$',
);
final _before = RegExp(
  r'\b(?:before|until|till|earlier than|sebelum|sampai|sampe|hingga)\s*$',
);
final _sleep = RegExp(r'\b(?:sleep|bed|tidur)\b');
final _wake = RegExp(r'\b(?:wake|bangun)\b');
final _listMarker = RegExp(
  r'^\s*(?:#+\s+|[-*+]\s+|\d+[.)]\s+)?(?:\[[ xX]\]\s*)?',
);

const _stopWords = {
  'kalo', 'kalau', 'klo', 'if', 'when', 'for', 'buat', 'untuk', 'utk', //
  'the', 'a', 'an', 'my', 'all', 'any', 'every', 'task', 'tasks', 'tugas',
  'kerjaan', 'writing', 'write', 'nulis', 'menulis', 'ngerjain',
  'mengerjakan', 'doing', 'do', 'work', 'working', 'on', 'and', 'or', 'dan',
  'atau', 'to', 'is', 'are', 'be', 'yang', 'yg', 'itu', 'ini', 'sesi',
  'session', 'sessions', 'block', 'blocks', 'i', 'aku', 'saya', 'gue', 'gw',
  'should', 'of', 'with', 'dengan', 'me', 'need', 'needs', 'otherwise',
  'focus', 'breaks', 'least', 'at', 'pas', 'lagi', 'mau', 'pengen', 'ada',
};

/// Reads the "My Rules" markdown (SPEC F8) into structured rules, line by
/// line, in English or Indonesian. Lines it can't read are kept in
/// [ExtractedRules.unrecognized].
ExtractedRules extractRules(String markdown) {
  final lines = <RuleLine>[];
  final raw = markdown.split('\n');
  for (var i = 0; i < raw.length; i++) {
    final text = raw[i].replaceFirst(_listMarker, '').trim();
    if (text.isEmpty) continue;
    lines.add(RuleLine(index: i, text: text, rules: extractLine(text)));
  }

  final minBlocks = <MinBlockRule>[];
  int? noMeal;
  int? quietAfter;
  int? quietBefore;
  for (final line in lines) {
    for (final rule in line.rules) {
      switch (rule) {
        case MinBlockRule():
          minBlocks.add(rule);
        case NoMealUnderRule(:final minutes):
          if (noMeal == null || minutes > noMeal) noMeal = minutes;
        case QuietAfterRule(:final minutes):
          if (quietAfter == null || minutes < quietAfter) quietAfter = minutes;
        case QuietBeforeRule(:final minutes):
          if (quietBefore == null || minutes > quietBefore) {
            quietBefore = minutes;
          }
      }
    }
  }
  return ExtractedRules(
    minBlocks: minBlocks,
    noMealSuggestionUnderMinutes: noMeal,
    quietAfter: quietAfter,
    quietBefore: quietBefore,
    unrecognized: [
      for (final l in lines)
        if (!l.understood) l.text,
    ],
    lines: lines,
  );
}

/// The rules in one line (without list markers); empty when none.
List<Rule> extractLine(String text) {
  final line = text
      .toLowerCase()
      .replaceAll(RegExp('[’‘`]'), "'")
      .replaceAll(RegExp(r'[*_]'), ' ');
  final durations = findDurations(line);
  final negated = _negation.hasMatch(line);

  if (_meal.hasMatch(line)) {
    if (!negated) return const [];
    final d = durations.isEmpty ? null : durations.first.minutes;
    final under = d == null
        ? defaultNoMealUnderMinutes
        // "under 1 hour" = gaps < 60; "only 1 hour" = gaps ≤ 60.
        : (_under.hasMatch(line) ? d : d + 1);
    return [NoMealUnderRule(under)];
  }

  final rules = <Rule>[..._quietRules(line, negated)];
  final minCue = _minCue.firstMatch(line);
  if (minCue != null && durations.isNotEmpty) {
    final keywords = _keywords(line, minCue.start, durations);
    if (keywords.isNotEmpty) {
      rules.add(MinBlockRule(keywords, durations.first.minutes));
    }
  }
  return rules;
}

List<Rule> _quietRules(String line, bool negated) {
  final only = _only.hasMatch(line);
  final sleep = _sleep.hasMatch(line);
  final wake = _wake.hasMatch(line);
  if (!negated && !only && !sleep && !wake && !_quietCue.hasMatch(line)) {
    return const [];
  }
  String before(int start) => line.substring(0, start);
  final times = findTimes(
    line,
    bareAllowed: (start) =>
        _after.hasMatch(before(start)) || _before.hasMatch(before(start)),
  );
  final rules = <Rule>[];
  for (final t in times) {
    final prefix = before(t.start)
        .replaceFirst(RegExp(r'\b(?:jam|pukul|at)\s*$'), '');
    final isAfter = _after.hasMatch(prefix);
    final isBefore = _before.hasMatch(prefix);
    bool? quietAfter;
    if (isAfter) {
      quietAfter = !only;
    } else if (isBefore) {
      quietAfter = only;
    } else if (sleep) {
      quietAfter = true;
    } else if (wake) {
      quietAfter = false;
    }
    if (quietAfter == null) continue;
    final minutes = t.minutesOfDay(preferPm: quietAfter);
    if (minutes == null) continue;
    rules.add(quietAfter ? QuietAfterRule(minutes) : QuietBeforeRule(minutes));
  }
  return rules;
}

/// The subject of a min-block line: words before the cue / duration
/// ("paper/report writing needs…"), else the words after the duration
/// ("minimal 2 jam untuk ngoding").
List<String> _keywords(
  String line,
  int cueStart,
  List<FoundDuration> durations,
) {
  final d = durations.first;
  final subjectEnd = cueStart < d.start ? cueStart : d.start;
  final head = _words(line.substring(0, subjectEnd));
  if (head.isNotEmpty) return head;
  final tail = line.substring(d.end).split(RegExp(r'[,.;!?]')).first;
  return _words(tail.replaceAll(_minCue, ' '));
}

List<String> _words(String text) {
  final out = <String>[];
  for (final raw in text.split(RegExp(r'[\s/,&+:;()]+'))) {
    var w = raw.replaceAll(RegExp(r'[^\p{L}\p{N}-]', unicode: true), '');
    if (w.length < 2 || _stopWords.contains(w) || _negation.hasMatch(w)) {
      continue;
    }
    if (w.length > 4 && RegExp(r'[^siu]s$').hasMatch(w)) {
      w = w.substring(0, w.length - 1);
    }
    if (!out.contains(w)) out.add(w);
  }
  return out;
}
