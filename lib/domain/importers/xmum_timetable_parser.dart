import 'package:equatable/equatable.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;

/// Why part of a timetable could not be read exactly. Parsing never throws;
/// problems come back as warnings and the rest is still imported.
enum XmumWarningKind {
  /// No `<table>` in the input.
  noTable,

  /// A body row has no readable `8.00am-9.00am` time label (row skipped).
  badTimeLabel,

  /// A class has no `(Week a-b)` line; the whole semester is assumed.
  missingWeeks,

  /// A class cell has a line that is not code/title/lecturer/venue/weeks.
  unknownLine,

  /// A non-empty cell lies outside Monday..Sunday (ignored).
  outsideGrid,

  /// A class spans past the last labelled row; its end time is estimated.
  endEstimated,
}

class XmumWarning extends Equatable {
  const XmumWarning(this.kind, {this.row, this.detail});

  final XmumWarningKind kind;

  /// 0-based body row index, when known.
  final int? row;
  final String? detail;

  @override
  List<Object?> get props => [kind, row, detail];

  @override
  String toString() => 'XmumWarning(${kind.name}, row: $row, $detail)';
}

/// One weekly class read from the timetable.
class XmumParsedSession extends Equatable {
  const XmumParsedSession({
    required this.weekday,
    required this.startMinutes,
    required this.endMinutes,
    required this.code,
    required this.isElective,
    required this.title,
    this.lecturer,
    this.venue,
    required this.weekStart,
    required this.weekEnd,
  });

  /// ISO weekday: 1 = Monday … 7 = Sunday.
  final int weekday;
  final int startMinutes;
  final int endMinutes;

  /// Course code without the elective `*`.
  final String code;
  final bool isElective;
  final String title;
  final String? lecturer;

  /// Null for "Venue TBC".
  final String? venue;
  final int weekStart;
  final int weekEnd;

  @override
  List<Object?> get props => [
    weekday,
    startMinutes,
    endMinutes,
    code,
    isElective,
    title,
    lecturer,
    venue,
    weekStart,
    weekEnd,
  ];
}

class XmumParseResult {
  const XmumParseResult({this.sessions = const [], this.warnings = const []});

  /// Sorted by weekday, then start time.
  final List<XmumParsedSession> sessions;
  final List<XmumWarning> warnings;

  /// Weekdays that have at least one class.
  Set<int> get weekdays => {for (final s in sessions) s.weekday};

  /// Distinct course codes in order of first appearance in [sessions].
  List<String> get courseCodes => {for (final s in sessions) s.code}.toList();
}

/// Reads the HTML timetable exported by the XMUM portal (SPEC F5).
///
/// The table is a grid: column 0 = time label, then Monday..Sunday; a class
/// cell's `rowspan` is its length in hours. Cells covered by a rowspan from
/// a previous row are absent from later rows, so cells are placed by tracking
/// which grid positions are already occupied (otherwise classes land on the
/// wrong day).
class XmumTimetableParser {
  const XmumTimetableParser({this.defaultWeekCount = 14});

  /// Week range end used when a class has no `(Week a-b)` line.
  final int defaultWeekCount;

  static const _dayNames = {
    'mon': 1,
    'tue': 2,
    'wed': 3,
    'thu': 4,
    'fri': 5,
    'sat': 6,
    'sun': 7,
  };

  static final _timeLabel = RegExp(
    r'(\d{1,2})(?:[.:](\d{2}))?\s*(am|pm)?\s*[-–—~]\s*'
    r'(\d{1,2})(?:[.:](\d{2}))?\s*(am|pm)?',
    caseSensitive: false,
  );
  static final _weekLine = RegExp(
    r'^\(?\s*weeks?\s*(\d{1,2})\s*(?:[-–—~]\s*(\d{1,2}))?\s*\)?$',
    caseSensitive: false,
  );
  static final _codeLine = RegExp(r'^[A-Za-z]{2,6}\s?\d{3,4}[A-Za-z]?\s*\*?$');
  static final _venueLine = RegExp(
    r'^(venue\s*tbc|tbc|[A-Za-z]{1,3}\d{0,2}\s*[#\-]\s*[A-Za-z0-9]+)$',
    caseSensitive: false,
  );
  static final _br = RegExp(r'<br\s*/?>', caseSensitive: false);

  XmumParseResult parse(String html) {
    final warnings = <XmumWarning>[];
    final table = html_parser.parse(html).querySelector('table');
    if (table == null) {
      return const XmumParseResult(
        warnings: [XmumWarning(XmumWarningKind.noTable)],
      );
    }

    final rows = table.querySelectorAll('tr');
    final header = rows.firstWhere(
      (r) => r.querySelector('th') != null,
      orElse: () => rows.isEmpty ? Element.tag('tr') : rows.first,
    );
    final columnDay = _columnDays(header);
    final body = rows.where((r) => r != header).toList();

    // Time label (start, end) per body row; null when unreadable.
    final rowTimes = <(int, int)?>[];
    // One end-row per real column, rather than allocating every row/column
    // covered by an untrusted rowspan. This also avoids CPU amplification.
    final blockedUntil = <int, int>{};
    final sessions = <XmumParsedSession>[];
    final pending = <_Cell>[];

    for (var r = 0; r < body.length; r++) {
      var col = 0;
      (int, int)? times;
      for (final cell in body[r].children.where(_isCell)) {
        while ((blockedUntil[col] ?? 0) > r) {
          col++;
        }
        final rowspan = _intAttr(cell, 'rowspan').clamp(1, 1000);
        final colspan = _intAttr(cell, 'colspan').clamp(1, 50);
        for (var dc = 0; dc < colspan; dc++) {
          final column = col + dc;
          if (column == 0 || columnDay.containsKey(column)) {
            if (r + rowspan > (blockedUntil[column] ?? 0)) {
              blockedUntil[column] = r + rowspan;
            }
          }
        }
        if (col == 0) {
          times = _parseTimeLabel(_text(cell));
        } else {
          final lines = _lines(cell);
          if (lines.isNotEmpty) {
            final day = columnDay[col];
            if (day == null) {
              warnings.add(
                XmumWarning(
                  XmumWarningKind.outsideGrid,
                  row: r,
                  detail: lines.first,
                ),
              );
            } else {
              pending.add(_Cell(r, rowspan, day, lines));
            }
          }
        }
        col += colspan;
      }
      if (times == null) {
        warnings.add(XmumWarning(XmumWarningKind.badTimeLabel, row: r));
      }
      rowTimes.add(times);
    }

    for (final cell in pending) {
      final session = _session(cell, rowTimes, warnings);
      if (session != null) sessions.add(session);
    }
    sessions.sort((a, b) {
      final byDay = a.weekday.compareTo(b.weekday);
      return byDay != 0 ? byDay : a.startMinutes.compareTo(b.startMinutes);
    });
    return XmumParseResult(sessions: sessions, warnings: warnings);
  }

  /// Grid column → ISO weekday, from the header names (positional fallback).
  Map<int, int> _columnDays(Element header) {
    final result = <int, int>{};
    var col = 0;
    for (final cell in header.children.where(_isCell)) {
      final name = _text(cell).toLowerCase();
      final day = name.length >= 3 ? _dayNames[name.substring(0, 3)] : null;
      if (day != null && !result.containsValue(day)) result[col] = day;
      col += _intAttr(cell, 'colspan').clamp(1, 50);
    }
    if (result.isEmpty) {
      for (var d = 1; d <= 7; d++) {
        result[d] = d;
      }
    }
    return result;
  }

  XmumParsedSession? _session(
    _Cell cell,
    List<(int, int)?> rowTimes,
    List<XmumWarning> warnings,
  ) {
    final startTimes = rowTimes[cell.row];
    if (startTimes == null) return null; // row already warned (badTimeLabel)
    final start = startTimes.$1;
    final slot = startTimes.$2 > start ? startTimes.$2 - start : 60;
    final lastRow = cell.row + cell.rowspan - 1;
    final lastTimes = lastRow < rowTimes.length ? rowTimes[lastRow] : null;
    var end = lastTimes?.$2 ?? start + cell.rowspan * slot;
    if (lastTimes == null) {
      warnings.add(XmumWarning(XmumWarningKind.endEstimated, row: cell.row));
    }
    if (end <= start) end = start + cell.rowspan * slot;
    if (end > 24 * 60) end = 24 * 60;

    String? code;
    int? weekStart;
    int? weekEnd;
    String? venue;
    var venueSeen = false;
    final rest = <String>[];
    for (final line in cell.lines) {
      final week = _weekLine.firstMatch(line);
      if (code == null && _codeLine.hasMatch(line)) {
        code = line;
      } else if (week != null && weekStart == null) {
        weekStart = int.parse(week.group(1)!);
        weekEnd = int.parse(week.group(2) ?? week.group(1)!);
      } else if (!venueSeen && _venueLine.hasMatch(line)) {
        venueSeen = true;
        venue = line.toLowerCase().contains('tbc') ? null : line;
      } else {
        rest.add(line);
      }
    }
    code ??= rest.isEmpty ? cell.lines.first : rest.removeAt(0);
    final isElective = code.endsWith('*');
    code = code.replaceAll('*', '').replaceAll(' ', '').trim();
    final title = rest.isEmpty ? code : rest[0];
    final lecturer = rest.length > 1 ? rest[1] : null;
    for (final extra in rest.skip(2)) {
      warnings.add(
        XmumWarning(XmumWarningKind.unknownLine, row: cell.row, detail: extra),
      );
    }
    if (weekStart == null) {
      warnings.add(
        XmumWarning(XmumWarningKind.missingWeeks, row: cell.row, detail: code),
      );
    }
    final ws = weekStart ?? 1;
    final we = weekEnd ?? defaultWeekCount;
    return XmumParsedSession(
      weekday: cell.weekday,
      startMinutes: start,
      endMinutes: end,
      code: code,
      isElective: isElective,
      title: title,
      lecturer: lecturer,
      venue: venue,
      weekStart: ws <= we ? ws : we,
      weekEnd: ws <= we ? we : ws,
    );
  }

  /// `8.00am-9.00am`, `12.00pm-1.00pm`, `14:00-15:00` → minutes of day.
  static (int, int)? _parseTimeLabel(String label) {
    final m = _timeLabel.firstMatch(label);
    if (m == null) return null;
    final endSuffix = m.group(6)?.toLowerCase();
    // "8.00-9.00am": the start shares the end's suffix.
    final startSuffix = m.group(3)?.toLowerCase() ?? endSuffix;
    final start = _minutes(m.group(1)!, m.group(2), startSuffix);
    final end = _minutes(m.group(4)!, m.group(5), endSuffix);
    if (start == null || end == null) return null;
    return (start, end == 0 && start > 0 ? 24 * 60 : end);
  }

  static int? _minutes(String hourText, String? minuteText, String? suffix) {
    var hour = int.parse(hourText);
    final minute = int.parse(minuteText ?? '0');
    if (minute > 59) return null;
    if (suffix != null) {
      if (hour < 1 || hour > 12) return null;
      if (suffix == 'am' && hour == 12) hour = 0;
      if (suffix == 'pm' && hour != 12) hour += 12;
    }
    if (hour > 24) return null;
    return hour * 60 + minute;
  }

  static bool _isCell(Element e) => e.localName == 'td' || e.localName == 'th';

  static int _intAttr(Element e, String name) =>
      int.tryParse(e.attributes[name]?.trim() ?? '') ?? 1;

  static String _clean(String s) =>
      s.replaceAll(' ', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

  static String _text(Element e) => _clean(e.text);

  /// The cell's `<br>`-separated lines, cleaned; empty for `&nbsp;` cells.
  static List<String> _lines(Element cell) => [
    for (final part in cell.innerHtml.split(_br))
      _clean(html_parser.parseFragment(part).text ?? ''),
  ].where((l) => l.isNotEmpty).toList();
}

class _Cell {
  const _Cell(this.row, this.rowspan, this.weekday, this.lines);

  final int row;
  final int rowspan;
  final int weekday;
  final List<String> lines;
}
