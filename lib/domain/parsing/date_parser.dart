import '../entities/time_types.dart';
import 'parse_result.dart';
import 'text_scan.dart';
import 'vocab.dart';

final _weekdayByName = {
  for (final e in weekdayNames.entries)
    for (final name in e.value) name: e.key,
};
final _monthByName = {
  for (final e in monthNames.entries)
    for (final name in e.value) name: e.key,
};

/// "minggu" is Sunday, but "minggu ini/depan" means "this/next week".
final _weekday =
    '(${alt(_weekdayByName.keys.where((n) => n != 'minggu'))}|'
    r'minggu(?!\s+(?:ini|ni|depan|lalu|hadapan|lepas)(?![\p{L}\p{N}])))';
final _month = '(${alt(_monthByName.keys)})\\.?';

/// Finds the day the text talks about, claiming the words it used.
/// Tries explicit dates, then weekdays, then relative words.
LocalDate? parseDate(TextScan scan, LocalDate today) =>
    _numericDate(scan, today) ??
    _namedMonthDate(scan, today) ??
    _dayOfMonth(scan, today) ??
    _weekdayDate(scan, today) ??
    _relativeDate(scan, today);

/// `25/10`, `25/10/2026`, `25/10/26`.
LocalDate? _numericDate(TextScan scan, LocalDate today) {
  final m = scan.firstFree(
    rx('$wb(\\d{1,2})/(\\d{1,2})(?:/(\\d{2}|\\d{4}))?$we'),
  );
  if (m == null) return null;
  final date = _build(
    int.parse(m.group(1)!),
    int.parse(m.group(2)!),
    m.group(3),
    today,
  );
  if (date != null) _claimWithLead(scan, m.start, m.end);
  return date;
}

/// `25 Okt`, `25 October 2026`, `Oct 25`, `Oct 31st, 2026`.
LocalDate? _namedMonthDate(TextScan scan, LocalDate today) {
  final dayFirst = scan.firstFree(
    rx('$wb(\\d{1,2})(?:st|nd|rd|th)?\\s+$_month(?:\\s+(\\d{4}))?$we'),
  );
  if (dayFirst != null) {
    final date = _build(
      int.parse(dayFirst.group(1)!),
      _monthByName[dayFirst.group(2)!.toLowerCase()]!,
      dayFirst.group(3),
      today,
    );
    if (date != null) {
      _claimWithLead(scan, dayFirst.start, dayFirst.end);
      return date;
    }
  }
  final monthFirst = scan.firstFree(
    rx('$wb$_month\\s+(\\d{1,2})(?:st|nd|rd|th)?(?:,?\\s+(\\d{4}))?$we'),
  );
  if (monthFirst != null) {
    final date = _build(
      int.parse(monthFirst.group(2)!),
      _monthByName[monthFirst.group(1)!.toLowerCase()]!,
      monthFirst.group(3),
      today,
    );
    if (date != null) {
      _claimWithLead(scan, monthFirst.start, monthFirst.end);
      return date;
    }
  }
  return null;
}

/// `tanggal 25`, `tgl 3` → that day this month (next month if past).
LocalDate? _dayOfMonth(TextScan scan, LocalDate today) {
  final m = scan.firstFree(
    rx('$wb(?:tanggal|tgl|tarikh)\\.?\\s*(\\d{1,2})$we'),
  );
  if (m == null) return null;
  final day = int.parse(m.group(1)!);
  var date = _valid(today.year, today.month, day);
  if (date != null && date.isBefore(today)) {
    final next = LocalDate.fromDateTime(DateTime(today.year, today.month + 1));
    date = _valid(next.year, next.month, day);
  }
  if (date != null) scan.claim(m.start, m.end, SpanKind.date);
  return date;
}

/// Weekday names, optionally pushed into next week.
LocalDate? _weekdayDate(TextScan scan, LocalDate today) {
  final nextMonday = today.mondayOfWeek.addDays(7);
  LocalDate inNextWeek(int weekday) => nextMonday.addDays(weekday - 1);
  LocalDate upcoming(int weekday) =>
      today.addDays((weekday - today.weekday) % 7);
  int weekdayOf(String name) => _weekdayByName[name.toLowerCase()]!;

  // "jumat minggu depan", "friday next week", "jumat depan".
  final suffixed = scan.firstFree(
    rx('$wb$_weekday\\s+(${alt(nextSuffixes)})$we'),
  );
  if (suffixed != null) {
    _claimWithLead(scan, suffixed.start, suffixed.end);
    return inNextWeek(weekdayOf(suffixed.group(1)!));
  }
  // "next friday".
  final prefixed = scan.firstFree(
    rx('$wb(?:${alt(nextPrefixes)})\\s+$_weekday$we'),
  );
  if (prefixed != null) {
    _claimWithLead(scan, prefixed.start, prefixed.end);
    return inNextWeek(weekdayOf(prefixed.group(1)!));
  }
  // "next week" somewhere + a weekday elsewhere, or "next week" alone.
  final nextWeek = scan.firstFree(rx('$wb(${alt(nextWeekPhrases)})$we'));
  if (nextWeek != null) scan.claim(nextWeek.start, nextWeek.end, SpanKind.date);
  // "this friday", "jumat ini", "on friday", "hari jumat".
  final plain = scan.firstFree(
    rx('$wb(?:(?:this|ini)\\s+)?$_weekday(?:\\s+(?:ini|ni|this week))?$we'),
  );
  if (plain != null) {
    _claimWithLead(scan, plain.start, plain.end);
    final weekday = weekdayOf(plain.group(1)!);
    return nextWeek != null ? inNextWeek(weekday) : upcoming(weekday);
  }
  return nextWeek != null ? nextMonday : null;
}

/// today / besok / lusa / "in 3 days" / "3 hari lagi".
LocalDate? _relativeDate(TextScan scan, LocalDate today) {
  final word = scan.firstFree(rx('$wb(${alt(relativeDays.keys)})$we'));
  if (word != null) {
    scan.claim(word.start, word.end, SpanKind.date);
    return today.addDays(relativeDays[word.group(1)!.toLowerCase()]!);
  }
  final inDays = scan.firstFree(
    rx('$wb(?:in\\s+(\\d{1,2})\\s+days?|(\\d{1,2})\\s+hari\\s+lagi)$we'),
  );
  if (inDays != null) {
    scan.claim(inDays.start, inDays.end, SpanKind.date);
    return today.addDays(int.parse(inDays.group(1) ?? inDays.group(2)!));
  }
  return null;
}

/// Claims [start, end) plus a directly preceding "on"/"hari"/"pada".
void _claimWithLead(TextScan scan, int start, int end) {
  final before = scan.text.substring(0, start);
  final lead = rx(r'(?:^|\s)((?:on|hari|pada|by|tanggal|tgl)\s+)$')
      .firstMatch(before);
  final from = lead == null ? start : start - lead.group(1)!.length;
  scan.claim(from, end, SpanKind.date);
}

/// A date from day/month and an optional 2- or 4-digit year. Without a
/// year, a date already past this year means next year.
LocalDate? _build(int day, int month, String? year, LocalDate today) {
  if (year != null) {
    final y = int.parse(year);
    return _valid(y < 100 ? 2000 + y : y, month, day);
  }
  final thisYear = _valid(today.year, month, day);
  if (thisYear == null) return null;
  return thisYear.isBefore(today)
      ? _valid(today.year + 1, month, day)
      : thisYear;
}

LocalDate? _valid(int year, int month, int day) {
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final d = DateTime(year, month, day);
  return d.month == month ? LocalDate(year, month, day) : null;
}
