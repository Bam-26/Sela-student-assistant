/// Low-level readers for "My Rules" lines (lower-cased): numbers in digits
/// or words (EN/ID), durations and times of day. Used by `rule_extractor`.
library;

const Map<String, double> _numberWords = {
  'dua belas': 12,
  'twelve': 12,
  'eleven': 11,
  'sebelas': 11,
  'sepuluh': 10,
  'sembilan': 9,
  'delapan': 8,
  'tujuh': 7,
  'enam': 6,
  'lima': 5,
  'empat': 4,
  'tiga': 3,
  'dua': 2,
  'satu': 1,
  'ten': 10,
  'nine': 9,
  'eight': 8,
  'seven': 7,
  'six': 6,
  'five': 5,
  'four': 4,
  'three': 3,
  'two': 2,
  'one': 1,
  'setengah': 0.5,
  'half': 0.5,
};

final String _numberAlternatives = [
  r'\d+(?:[.,]\d+)?',
  for (final w in _numberWords.keys) '${w.replaceAll(' ', r'\s+')}\\b',
].join('|');

final String _hourAlternatives = [
  r'\d{1,2}(?!\d)',
  for (final w in _numberWords.keys) '${w.replaceAll(' ', r'\s+')}\\b',
].join('|');

/// Value of a number token (`2`, `1,5`, `dua`, `dua belas`, `half`).
double? numberValue(String token) {
  final t = token.trim().replaceAll(RegExp(r'\s+'), ' ');
  final digits = double.tryParse(t.replaceAll(',', '.'));
  return digits ?? _numberWords[t];
}

/// A duration found in a line.
class FoundDuration {
  const FoundDuration(this.minutes, this.start, this.end);

  final int minutes;
  final int start;
  final int end;
}

const _hourUnits = r'jam|hours?|hrs?|h';
const _minuteUnits = r'menit|minutes?|mins?|min|m';

/// A duration unit right after a number: used to tell "2 jam" (duration)
/// from "jam 2" / "after 2" (time).
final durationUnitAhead = RegExp(
  '^\\s*(?:and a half\\s+|setengah\\s+)?(?:$_hourUnits|$_minuteUnits)\\b',
);

final _specialDurations = <RegExp, int>{
  RegExp(r'\b(?:half an? hour|half hour)\b'): 30,
  RegExp(r'\b(?:an hour and a half|sejam setengah)\b'): 90,
  RegExp(r'\b(?:an|a) hour\b|\bsejam\b'): 60,
};

final _genericDuration = RegExp(
  '(?<![\\w.,:])($_numberAlternatives)'
  '(\\s+(?:and a half|setengah))?\\s*'
  '($_hourUnits|$_minuteUnits)\\b',
);

/// All durations in [line], in text order (overlaps removed).
List<FoundDuration> findDurations(String line) {
  final found = <FoundDuration>[];
  bool overlaps(int s, int e) => found.any((d) => s < d.end && d.start < e);

  for (final entry in _specialDurations.entries) {
    for (final m in entry.key.allMatches(line)) {
      if (!overlaps(m.start, m.end)) {
        found.add(FoundDuration(entry.value, m.start, m.end));
      }
    }
  }
  for (final m in _genericDuration.allMatches(line)) {
    if (overlaps(m.start, m.end)) continue;
    final n = numberValue(m.group(1)!);
    if (n == null) continue;
    final extraHalf = m.group(2) != null ? 0.5 : 0;
    final isHours = RegExp('^(?:$_hourUnits)\$').hasMatch(m.group(3)!);
    final minutes = isHours ? (n + extraHalf) * 60 : n + extraHalf * 60;
    if (minutes <= 0) continue;
    found.add(FoundDuration(minutes.round(), m.start, m.end));
  }
  return found..sort((a, b) => a.start.compareTo(b.start));
}

/// A time of day found in a line, before the direction is applied.
class FoundTime {
  const FoundTime({
    required this.hour,
    required this.minute,
    required this.hasMinutes,
    required this.suffix,
    required this.start,
    required this.end,
  });

  final int hour;
  final int minute;
  final bool hasMinutes;

  /// am / pm / pagi / siang / sore / malam, or null.
  final String? suffix;
  final int start;
  final int end;

  /// Minutes of day. A bare hour (no suffix, no `:mm`) below 12 is read as
  /// p.m. when [preferPm] (e.g. "after 10" = 22:00). Null when invalid.
  int? minutesOfDay({required bool preferPm}) {
    var h = hour;
    switch (suffix) {
      case 'am' || 'pagi':
        if (h == 12) h = 0;
      case 'pm' || 'sore':
        if (h < 12) h += 12;
      case 'siang':
        if (h >= 1 && h <= 5) h += 12;
      case 'malam':
        if (h >= 6 && h < 12) h += 12;
        if (h == 12) h = 0;
      default:
        if (preferPm && !hasMinutes && h >= 1 && h < 12) h += 12;
    }
    if (h > 24 || minute > 59 || (h == 24 && minute > 0)) return null;
    return h * 60 + minute;
  }
}

final _time = RegExp(
  '(\\b(?:jam|pukul|at)\\s+)?(?<![\\w.,:])($_hourAlternatives)'
  r'(?:[:.](\d{2}))?(?:\s*(a\.?m\.?|p\.?m\.?|pagi|siang|sore|malam)(?!\w))?',
);

/// Times of day in [line]. A number counts as a time when it has a
/// `jam`/`pukul`/`at` prefix, `:mm`, an am/pm/pagi/… suffix, or when
/// [bareAllowed] says the text before it makes it one (e.g. "after 10").
/// Numbers followed by a duration unit are never times.
List<FoundTime> findTimes(
  String line, {
  required bool Function(int start) bareAllowed,
}) {
  final out = <FoundTime>[];
  for (final m in _time.allMatches(line)) {
    if (durationUnitAhead.hasMatch(line.substring(m.end))) continue;
    final hourText = m.group(2)!;
    final hourValue = numberValue(hourText);
    if (hourValue == null || hourValue != hourValue.roundToDouble()) continue;
    final suffix = m.group(4)?.replaceAll('.', '');
    final hasMinutes = m.group(3) != null;
    final hasPrefix = m.group(1) != null;
    final timeStart = m.start + (m.group(1)?.length ?? 0);
    if (!hasPrefix && !hasMinutes && suffix == null && !bareAllowed(m.start)) {
      continue;
    }
    out.add(
      FoundTime(
        hour: hourValue.toInt(),
        minute: hasMinutes ? int.parse(m.group(3)!) : 0,
        hasMinutes: hasMinutes,
        suffix: suffix,
        start: timeStart,
        end: m.end,
      ),
    );
  }
  return out;
}
