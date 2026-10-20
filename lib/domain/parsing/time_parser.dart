import 'parse_result.dart';
import 'text_scan.dart';
import 'vocab.dart';

enum _Period { morning, midday, afternoon, night }

/// Start and optional end, minutes since midnight.
typedef TimeRange = ({int start, int? end});

const _ampm = r'(a\.?m\.?|p\.?m\.?)';
const _clock = '(\\d{1,2})(?:[:.](\\d{2}))?\\s*$_ampm?';
final _period =
    '(${alt([...morningWords, ...middayWords, ...afternoonWords, ...nightWords])})';
final _timePattern = rx(
  '$wb(?:(${alt(timeLead)})\\s*)?$_clock'
  '(?:\\s*(${alt(rangeSeparators)})\\s*(?:(?:${alt(timeLead)})\\s*)?$_clock)?'
  '(?:\\s+$_period)?'
  r'(?![\p{L}\p{N}/]|[.,:]\d)',
);

/// `2 jam`, `90 menit`, `1.5h`, `1h30`, `2 jam 30 menit` → minutes.
int? parseDuration(TextScan scan) {
  final m = scan.firstFree(
    rx(
      '$wb(?:(?:selama|for|est\\.?|estimasi|kira-kira|~)\\s*)?'
      '(?:(\\d+(?:[.,]\\d+)?)\\s*(?:${alt(hourUnits)})'
      '(?:\\s*(\\d{1,2})\\s*(?:${alt(minuteUnits)})?)?'
      '|(\\d+)\\s*(?:${alt(minuteUnits)}))$we',
    ),
  );
  if (m == null) return null;
  final int minutes;
  if (m.group(1) != null) {
    final hours = double.parse(m.group(1)!.replaceAll(',', '.'));
    minutes = (hours * 60).round() + int.parse(m.group(2) ?? '0');
  } else {
    minutes = int.parse(m.group(3)!);
  }
  if (minutes <= 0 || minutes > 24 * 60) return null;
  scan.claim(m.start, m.end, SpanKind.duration);
  return minutes;
}

/// Finds a time or time range (`jam 2`, `14:00`, `2pm-4pm`, `10-12`,
/// `pukul 8 malam`). Bare hours 1–7 without am/pm mean the afternoon.
TimeRange? parseTime(TextScan scan) {
  for (final m in scan.free(_timePattern)) {
    final lead = m.group(1);
    final hasRange = m.group(5) != null;
    final anyAmPm = m.group(4) != null || m.group(8) != null;
    final colon = _hasColon(m.group(0)!);
    // A plain number is only a time with a cue (lead word, am/pm, colon,
    // a period word, or a bare range like "10-12").
    if (lead == null && !anyAmPm && !colon && !hasRange && m.group(9) == null) {
      continue;
    }
    if (lead == null && !anyAmPm && !colon && hasRange) {
      // "10-12" only when both are plausible hours.
      if (int.parse(m.group(2)!) > 24 || int.parse(m.group(6)!) > 24) continue;
    }
    final period = _periodOf(m.group(9)) ?? _globalPeriod(scan.text);
    final range = _convert(m, period);
    if (range == null) continue;
    scan.claim(m.start, m.end, SpanKind.time);
    return range;
  }
  return null;
}

bool _hasColon(String s) => RegExp(r'\d:\d').hasMatch(s);

TimeRange? _convert(RegExpMatch m, _Period? period) {
  final h1 = int.parse(m.group(2)!);
  final m1 = int.parse(m.group(3) ?? '0');
  var ap1 = _ampmOf(m.group(4));
  if (h1 > 24 || m1 > 59) return null;
  if (m.group(6) == null) {
    return (start: _to24(h1, m1, ap1, period), end: null);
  }
  final h2 = int.parse(m.group(6)!);
  final m2 = int.parse(m.group(7) ?? '0');
  var ap2 = _ampmOf(m.group(8));
  if (h2 > 24 || m2 > 59) return null;
  // "2-4pm": the end's am/pm also applies to the start when it fits.
  if (ap1 == null && ap2 != null) {
    ap1 = (h1 % 12) <= (h2 % 12) ? ap2 : (ap2 == 'pm' ? 'am' : 'pm');
  }
  if (ap2 == null && ap1 != null) ap2 = ap1;
  final start = _to24(h1, m1, ap1, period);
  var end = _to24(h2, m2, ap2, period);
  if (end <= start && end + 12 * 60 > start && end < 12 * 60) end += 12 * 60;
  if (end <= start) return (start: start, end: null);
  return (start: start, end: end);
}

int _to24(int hour, int minute, String? ampm, _Period? period) {
  var h = hour;
  if (ampm == 'pm') {
    if (h < 12) h += 12;
  } else if (ampm == 'am') {
    if (h == 12) h = 0;
  } else {
    switch (period) {
      case _Period.morning:
        if (h == 12) h = 0;
      case _Period.midday:
        if (h <= 5) h += 12;
      case _Period.afternoon:
        if (h < 12) h += 12;
      case _Period.night:
        if (h >= 5 && h < 12) h += 12;
        if (h == 12) h = 0;
      case null:
        // DECISIONS: a bare hour 1–7 means the afternoon.
        if (h >= 1 && h <= 7) h += 12;
    }
  }
  if (h >= 24) return 24 * 60 - 1;
  return h * 60 + minute;
}

String? _ampmOf(String? s) {
  if (s == null) return null;
  return s.toLowerCase().startsWith('p') ? 'pm' : 'am';
}

_Period? _periodOf(String? word) {
  if (word == null) return null;
  final w = word.toLowerCase();
  if (morningWords.contains(w)) return _Period.morning;
  if (middayWords.contains(w)) return _Period.midday;
  if (afternoonWords.contains(w)) return _Period.afternoon;
  if (nightWords.contains(w)) return _Period.night;
  return null;
}

/// "tonight 8", "malam ini jam 9": a period word anywhere in the text.
_Period? _globalPeriod(String text) {
  final m = rx('$wb$_period$we').firstMatch(text);
  return _periodOf(m?.group(1));
}
