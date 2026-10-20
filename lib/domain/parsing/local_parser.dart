import '../../core/clock.dart';
import '../entities/app_settings.dart';
import '../entities/course.dart';
import '../entities/time_types.dart';
import 'course_matcher.dart';
import 'date_parser.dart';
import 'money_parser.dart';
import 'parse_context.dart';
import 'parse_result.dart';
import 'text_scan.dart';
import 'time_parser.dart';
import 'venue_parser.dart';
import 'vocab.dart';

/// Offline natural-language parser for the smart input (SPEC F6).
/// Understands English, Indonesian and Malay. Pure Dart.
class LocalParser {
  LocalParser({
    required this.clock,
    this.courses = const [],
    this.settings = const AppSettings(),
  });

  final Clock clock;
  final List<Course> courses;
  final AppSettings settings;

  /// Confidence below this asks the AI (when available).
  static const aiThreshold = 0.6;

  /// Confidence at or above this lets Enter save without the preview.
  static const autoSaveThreshold = 0.8;

  ParseContext get context => ParseContext(
    now: clock.now(),
    currency: settings.currency,
    courses: courses,
    languageCode: settings.locale,
  );

  ParseResult parse(String input) {
    final text = input.trim();
    if (text.isEmpty) return const ParseResult(type: ParseType.task, title: '');
    final now = clock.now();
    final today = LocalDate.fromDateTime(now);
    final scan = TextScan(text);

    final note = _notePrefix(scan);
    if (note != null) return note;

    final tags = _tags(scan);
    var money = parseExplicitMoney(scan, settings.currency);
    final explicitMoney = money != null;
    final duration = parseDuration(scan);
    final time = parseTime(scan);
    final date = parseDate(scan, today);

    final cancel = _cue(scan, cancelWords);
    final extra = _cue(scan, extraWords);
    final classCue = _cue(scan, classWords);
    final taskCue = _cue(scan, taskWords);
    final hasClassCue = cancel || extra || classCue;

    var leadingMoney = false;
    if (money == null && !taskCue && !hasClassCue) {
      if (hasSpendCue(text)) {
        money = parseBareMoney(scan, settings.currency);
      } else if (time == null && date == null && duration == null) {
        money = parseBareMoney(scan, settings.currency, leadingOnly: true);
        leadingMoney = money != null;
      }
    }

    final course = matchCourse(scan, courses);
    final venue = parseVenue(scan);
    final someday = _cue(scan, somedayWords, remove: true);
    final title = scan.remainder(edgeFillers: titleFillers);

    ParseResult result(ParseType type, double confidence) => ParseResult(
      type: type,
      title: title,
      tags: tags,
      confidence: confidence,
      matchedSpans: scan.sortedSpans(),
      venue: venue,
      courseId: course?.id,
    );

    // A time with no date: today, or tomorrow when it has already passed.
    LocalDate? dayFor(TimeRange? t) {
      if (date != null || t == null) return date;
      return t.start < MinutesOfDay.fromDateTime(now)
          ? today.addDays(1)
          : today;
    }

    int? endFor(TimeRange t) {
      final end = t.end ?? (duration == null ? null : t.start + duration);
      return end?.clamp(0, MinutesOfDay.perDay);
    }

    if (money != null && !hasClassCue && !taskCue) {
      return result(
        ParseType.expense,
        explicitMoney ? 0.95 : (leadingMoney ? 0.7 : 0.85),
      ).copyWith(
        amountMinor: money.amountMinor,
        currency: money.currency,
        category: categoryOf(text),
        date: date,
      );
    }
    if (cancel && course != null) {
      return result(
        ParseType.classCancel,
        date == null ? 0.8 : 0.9,
      ).copyWith(title: course.title, date: date);
    }
    if (extra && (classCue || course != null)) {
      final day = dayFor(time) ?? date;
      if (course == null) {
        return _event(result, time, day, endFor, title, text, 0.7);
      }
      final complete = day != null && time != null;
      return result(ParseType.classExtra, complete ? 0.9 : 0.6).copyWith(
        title: course.title,
        date: day ?? today,
        start: time?.start,
        end: time == null ? null : endFor(time),
      );
    }
    if (taskCue) {
      final day = dayFor(time);
      return result(ParseType.task, day == null ? 0.75 : 0.85).copyWith(
        title: title.isEmpty ? text : title,
        date: day,
        dueAt: day?.toDateTime(time?.start ?? MinutesOfDay.of(23, 59)),
        estimateMinutes: duration,
      );
    }
    if (someday && date == null && time == null) {
      return result(ParseType.someday, 0.8).copyWith(
        title: title.isEmpty ? text : title,
        estimateMinutes: duration,
      );
    }
    if (time != null) {
      return _event(result, time, dayFor(time), endFor, title, text, 0.85);
    }
    if (date != null) {
      return result(ParseType.task, title.isEmpty ? 0.6 : 0.7).copyWith(
        title: title.isEmpty ? text : title,
        date: date,
        dueAt: date.toDateTime(MinutesOfDay.of(23, 59)),
        estimateMinutes: duration,
      );
    }
    // Sela didn't get it: a plain task named after the whole text.
    final hints = duration != null || course != null || venue != null;
    return result(
      ParseType.task,
      hints ? 0.5 : 0.4,
    ).copyWith(title: title.isEmpty ? text : title, estimateMinutes: duration);
  }

  ParseResult _event(
    ParseResult Function(ParseType, double) result,
    TimeRange? time,
    LocalDate? day,
    int? Function(TimeRange) endFor,
    String title,
    String text,
    double confidence,
  ) {
    return result(ParseType.event, title.isEmpty ? 0.6 : confidence).copyWith(
      title: title.isEmpty ? text : title,
      date: day,
      start: time?.start,
      end: time == null ? null : endFor(time),
    );
  }

  /// `ide: …`, `idea: …`, `note: …`, `catat …` → a note with the rest.
  ParseResult? _notePrefix(TextScan scan) {
    final m = rx('^(?:(?:${alt(notePrefixes)})\\s*[:\\-]|catat(?:an)?$we)\\s*')
        .firstMatch(scan.text);
    if (m == null) return null;
    final body = scan.text.substring(m.end).trim();
    if (body.isEmpty) return null;
    final tags = [
      for (final t in RegExp(
        r'#([\p{L}\p{N}_\-]+)',
        unicode: true,
      ).allMatches(body))
        t.group(1)!,
    ];
    return ParseResult(
      type: ParseType.note,
      title: body,
      tags: tags,
      confidence: 0.95,
      matchedSpans: [MatchedSpan(0, m.end, SpanKind.type)],
    );
  }

  List<String> _tags(TextScan scan) {
    final tags = <String>[];
    for (final m in scan.free(
      RegExp(r'(?<![\p{L}\p{N}])#([\p{L}\p{N}_\-]+)', unicode: true),
    )) {
      tags.add(m.group(1)!);
      scan.drop(m.start, m.end);
    }
    return tags;
  }

  /// Whether a cue word occurs; highlights it as the type.
  bool _cue(TextScan scan, List<String> words, {bool remove = false}) {
    final m = scan.firstFree(rx('$wb(${alt(words)})$we'));
    if (m == null) return false;
    scan.claim(m.start, m.end, SpanKind.type, remove: remove);
    return true;
  }
}
