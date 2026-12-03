import 'parse_result.dart';
import 'text_scan.dart';
import 'vocab.dart';

enum _Period { morning, midday, afternoon, night }

/// Start and optional end, minutes since the start day's midnight.
/// An end >= 1440 falls on the following day.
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

/// An end time on its own. [flexible] means no am/pm or period word said
/// which half of the day it is.
typedef UntilTime = ({int minutes, bool flexible});

final _untilPattern = rx(
  '$wb(${alt(untilWords)})\\s*(?:(${alt(timeLead)})\\s*)?$_clock'
  '(?:\\s+$_period)?'
  r'(?![\p{L}\p{N}/]|[.,:]\d)',
);

/// The text right before a range's separator ("10 sampai 12").
final _endsInClock = rx('\\d\\s*$_ampm?\\s*\$');

/// "sampai 5 orang", "sampe 12 desember": a count or a date, not a time.
final _countWord = rx(
  '^\\s+(?:${alt([...monthNames.values.expand((names) => names), 'hari', 'day', 'days', 'minggu', 'week', 'weeks', 'bulan', 'month', 'months', 'tahun', 'year', 'years', 'orang', 'people', 'kali', 'times', 'halaman', 'page', 'pages', 'bab', 'chapter', 'chapters', 'soal'])})$we',
);

/// Finds an end time with no start before it (`sampe 9`, `sampai jam 4`,
/// `until 5pm`). Run it before [parseTime], which would read `jam 4` as a
/// start. A range like `10 sampai 12` is left for [parseTime].
UntilTime? parseUntil(TextScan scan) {
  for (final m in scan.free(_untilPattern)) {
    final word = m.group(1)!.toLowerCase();
    final ampm = _ampmOf(m.group(5));
    final periodWord = m.group(6);
    final cued =
        m.group(2) != null ||
        m.group(4) != null ||
        ampm != null ||
        periodWord != null;
    final rest = scan.text.substring(m.end);
    if (!cued && _countWord.hasMatch(rest)) continue;
    // "to" is too common ("reply to 3 emails", "go to 5pm class").
    if (word == 'to' && (!cued || rest.trim().isNotEmpty)) continue;
    if (_endsInClock.hasMatch(scan.text.substring(0, m.start))) continue;
    final hour = int.parse(m.group(3)!);
    final minute = int.parse(m.group(4) ?? '0');
    if (hour > 24 || minute > 59) continue;
    final period = _periodOf(periodWord) ?? _globalPeriod(scan.text);
    final end = _to24(hour, minute, ampm, period);
    scan.claim(m.start, m.end, SpanKind.time);
    return (
      // "sampai 12 malam" ends at midnight, not at the start of the day.
      minutes: end == 0 ? 24 * 60 : end,
      flexible: ampm == null && period == null,
    );
  }
  return null;
}

/// The range [until] closes: from [start], else from [nowMinutes] (null when
/// the day is not today). Null when there is no start and it is not ahead of
/// now. A [UntilTime.flexible] morning hour may mean the evening: at 14:00,
/// "sampe 9" is 21:00.
TimeRange? resolveUntil(UntilTime until, {TimeRange? start, int? nowMinutes}) {
  int after(int from) {
    final end = until.minutes;
    if (end <= from && until.flexible && end < 12 * 60) return end + 12 * 60;
    return end;
  }

  if (start != null) {
    var end = after(start.start);
    if (end < start.start) end += 24 * 60;
    return (start: start.start, end: end > start.start ? end : start.end);
  }
  if (nowMinutes == null) return null;
  final end = after(nowMinutes);
  return end > nowMinutes ? (start: nowMinutes, end: end) : null;
}

/// Drops a period word from the title ("kelas malem sampe 9"), except in a
/// meal's name ("makan malam").
void dropPeriodWord(TextScan scan) {
  for (final m in scan.free(rx('$wb$_period$we'))) {
    final before = scan.text.substring(0, m.start).trimRight().toLowerCase();
    if (before.endsWith('makan')) continue;
    scan.drop(m.start, m.end);
    return;
  }
}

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
  final clockRange = m.group(3) != null && m.group(7) != null;
  if (ap1 == null &&
      ap2 == null &&
      period == null &&
      (clockRange || start >= 18 * 60)) {
    end = h2 * 60 + m2;
  }
  if (end < start &&
      m.group(8) == null &&
      period == null &&
      !clockRange &&
      end + 12 * 60 > start &&
      end < 12 * 60) {
    end += 12 * 60;
  }
  if (end < start) end += 24 * 60;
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
