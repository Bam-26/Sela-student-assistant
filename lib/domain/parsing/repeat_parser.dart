import '../entities/task_repeat.dart';
import '../entities/time_types.dart';
import 'date_parser.dart';
import 'parse_result.dart';
import 'text_scan.dart';
import 'vocab.dart';

/// Claims complete recurrence phrases before numbers can become money/time.
TaskRepeat? parseRepeat(TextScan scan, LocalDate today) {
  final names = {
    for (final e in weekdayNames.entries)
      for (final name in e.value) name: e.key,
  };
  final weekdays = names.keys.join('|');
  const cue = r'\b(?:tiap|setiap|every)\s+';
  final pattern = rx(
    '$cue(?:'
    r'(?<monthly>(?:(?:bulan\s+)?(?:tanggal|tgl)|date|month\s+on(?:\s+the)?)\s+(?<day>\d{1,2})(?:st|nd|rd|th)?)|'
    r'(?<workdays>weekdays|hari kerja)|'
    r'(?<unit>(?:(?<interval>\d{1,2})\s+)?(?<period>days?|hari|weeks?|minggu|pekan|months?|bulan))'
    '(?:\\s+(?:(?:on|pada)\\s+)?(?<unitDays>(?:$weekdays)(?:\\s*(?:,|and|dan|&)\\s*(?:$weekdays))*))?|'
    '(?<days>(?:$weekdays)(?:\\s*(?:,|and|dan|&)\\s*(?:$weekdays))*)'
    r')(?![\p{L}\d])',
  );
  final match = scan.firstFree(pattern);
  if (match == null) return null;
  final interval = int.tryParse(match.namedGroup('interval') ?? '1') ?? 1;
  if (interval < 1 || interval > 12) return null;
  var anchor = today;
  RepeatKind kind;
  var days = <int>[];
  final day = int.tryParse(match.namedGroup('day') ?? '');
  if (day != null) {
    if (day < 1 || day > 31) return null;
    var month = DateTime(today.year, today.month);
    while (DateTime(month.year, month.month + 1, 0).day < day) {
      month = DateTime(month.year, month.month - 1);
    }
    anchor = LocalDate(month.year, month.month, day);
    kind = RepeatKind.monthly;
  } else if (match.namedGroup('workdays') != null) {
    kind = RepeatKind.weekdays;
  } else {
    final period = match.namedGroup('period')?.toLowerCase();
    final dayText = match.namedGroup('days') ?? match.namedGroup('unitDays');
    if (dayText != null) {
      days =
          rx('\\b($weekdays)\\b')
              .allMatches(dayText)
              .map((m) => names[m.group(0)!.toLowerCase()]!)
              .toSet()
              .toList()
            ..sort();
      kind = RepeatKind.weekly;
    } else if (period == 'minggu' && match.namedGroup('interval') == null) {
      kind = RepeatKind.weekly;
      days = [
        7,
      ]; // Indonesian "tiap Minggu" is Sunday; "tiap 1 minggu" is weekly.
    } else if (['week', 'weeks', 'minggu', 'pekan'].contains(period)) {
      kind = RepeatKind.weekly;
      days = [today.weekday];
    } else if (['month', 'months', 'bulan'].contains(period)) {
      kind = RepeatKind.monthly;
    } else {
      kind = RepeatKind.daily;
    }
  }
  if (kind == RepeatKind.weekly) {
    anchor = TaskRepeat(
      kind: kind,
      anchor: today,
      weekdays: days,
    ).onOrAfter(today)!;
  }
  LocalDate? until;
  final ending = scan.firstFree(rx(r'\b(?:until|sampai|hingga)\s+'));
  if (ending != null) {
    final tail = TextScan(
      scan.text
          .substring(ending.end)
          .replaceAll(rx(r'\bdescember\b'), 'december'),
    );
    final parsed = parseDate(tail, today);
    if (parsed != null &&
        tail
            .remainder()
            .replaceAll(rx(r'#[\p{L}\p{N}_-]+'), '')
            .trim()
            .isEmpty) {
      until = parsed;
      scan.claim(ending.start, scan.text.length, SpanKind.date);
    } else {
      scan.invalidRepeatEnd = true;
      scan.claim(ending.start, scan.text.length, SpanKind.date, remove: false);
    }
  }
  // "tiap Senin dan Funday": the day list stops at a misspelt day. Saving
  // only "every Monday" would silently drop a day, so ask instead.
  if (match.namedGroup('days') != null ||
      match.namedGroup('unitDays') != null) {
    final next = rx(
      r"^\s*(?:,\s*)?(?:and|dan|&)\s*([\p{L}']+)",
    ).firstMatch(scan.text.substring(match.end));
    if (next != null && _looksLikeWeekday(next.group(1)!, names.keys)) {
      scan.invalidRepeatEnd = true;
      scan.claim(
        match.end,
        match.end + next.end,
        SpanKind.date,
        remove: false,
      );
    }
  }
  scan.claim(match.start, match.end, SpanKind.date);
  return TaskRepeat(
    kind: kind,
    anchor: anchor,
    interval: interval,
    weekdays: days,
    until: until,
  );
}

/// A near miss of a weekday name ("Funday", "Selsa", "Rbu"): at most one
/// edit for four-letter names, two for names of five letters or more.
bool _looksLikeWeekday(String word, Iterable<String> weekdays) {
  final w = word.toLowerCase();
  if (w.length < 3) return false;
  for (final name in weekdays) {
    // Three-letter abbreviations are too close to ordinary words.
    if (name.length < 4) continue;
    final limit = name.length >= 5 ? 2 : 1;
    if ((w.length - name.length).abs() > limit) continue;
    if (_editDistance(w, name) <= limit) return true;
  }
  return false;
}

int _editDistance(String a, String b) {
  var previous = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final current = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      current[j] = [
        previous[j] + 1,
        current[j - 1] + 1,
        previous[j - 1] + cost,
      ].reduce((x, y) => x < y ? x : y);
    }
    previous = current;
  }
  return previous[b.length];
}
