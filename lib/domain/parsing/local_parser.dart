import '../../core/clock.dart';
import '../entities/app_settings.dart';
import '../entities/course.dart';
import '../entities/item.dart' show WishKind;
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
import 'wish_link.dart';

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
    if (_cue(scan, thingWishWords, remove: true)) {
      return _thingWish(scan, text, tags);
    }
    final tryCue = _cue(scan, tryWishWords, remove: true);
    final intent = !tryCue && _dropIntent(scan);
    // Claimed first so a URL's digits are never read as money or a time; it
    // only leaves the title if this turns out to be a wish.
    final wishLink = tryCue || rx('$wb(${alt(somedayWords)})$we').hasMatch(text)
        ? _claimLink(scan, remove: false)
        : null;
    // A price on something to try or still to do stays in the title; it
    // isn't money spent.
    var money = tryCue || intent
        ? null
        : parseExplicitMoney(scan, settings.currency);
    final explicitMoney = money != null;
    final duration = parseDuration(scan);
    final until = parseUntil(scan);
    final startTime = parseTime(scan);
    final date = parseDate(scan, today);

    final cancel = _cue(scan, cancelWords);
    final extra = _cue(scan, extraWords);
    final classCue = _cue(scan, classWords);
    final taskCue = _cue(scan, taskWords);
    final hasClassCue = cancel || extra || classCue;
    final income =
        !tryCue &&
        !intent &&
        !taskCue &&
        !hasClassCue &&
        !rx('$wb(${alt(genericSpendWords)})$we').hasMatch(
          // "got paid" is income, though "paid" alone is spending.
          text.replaceAll(rx('${wb}got paid$we'), ' '),
        ) &&
        _incomeCue(scan);

    var leadingMoney = false;
    if (money == null && !tryCue && !intent && !taskCue && !hasClassCue) {
      if (income || hasSpendCue(text)) {
        money = parseBareMoney(scan, settings.currency);
      } else if (startTime == null &&
          until == null &&
          date == null &&
          duration == null) {
        money = parseBareMoney(scan, settings.currency, leadingOnly: true);
        leadingMoney = money != null;
      }
    }

    // A deadline's "sampai jam 4" is simply when it is due.
    final TimeRange? time;
    if (until == null) {
      time = startTime;
    } else if (taskCue) {
      time = startTime ?? (start: until.minutes, end: null);
    } else {
      time = resolveUntil(
        until,
        start: startTime,
        nowMinutes: date == null || date == today
            ? MinutesOfDay.fromDateTime(now)
            : null,
      );
    }
    if (until != null) dropPeriodWord(scan);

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

    if (income) {
      // Without an amount the preview asks for one.
      return result(ParseType.income, money == null ? 0.7 : 0.9).copyWith(
        amountMinor: money?.amountMinor,
        currency: money?.currency,
        date: date,
      );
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
    if ((someday || tryCue) && date == null && time == null && until == null) {
      if (wishLink != null) scan.drop(wishLink.start, wishLink.end);
      final wishTitle = wishLink == null
          ? title
          : scan.remainder(edgeFillers: titleFillers);
      return result(ParseType.someday, 0.8).copyWith(
        title: wishTitle.isEmpty ? text : wishTitle,
        estimateMinutes: duration,
        wishKind: WishKind.activity,
        link: wishLink?.url,
      );
    }
    if (time != null) {
      return _event(result, time, dayFor(time), endFor, title, text, 0.85);
    }
    if (until != null) {
      // The end is known but the start isn't: the preview asks for it.
      return _event(
        result,
        null,
        date ?? today.addDays(1),
        endFor,
        title,
        text,
        0.6,
      ).copyWith(end: until.minutes);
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
      // "mau makan" clearly is something to do, it just has no details yet.
      intent ? 0.7 : (hints ? 0.5 : 0.4),
    ).copyWith(title: title.isEmpty ? text : title, estimateMinutes: duration);
  }

  /// Drops a leading "mau", "harus", "need to"… from the title.
  bool _dropIntent(TextScan scan) {
    final m = rx('^\\s*(?:${alt(intentWords)})$we').firstMatch(scan.text);
    if (m == null) return false;
    scan.drop(m.start, m.end);
    return true;
  }

  /// Highlights an income word and drops its verb from the title.
  bool _incomeCue(TextScan scan) {
    if (!_cue(scan, incomeWords)) return false;
    final verb = rx('^\\s*(?:${alt(incomeVerbs)})$we').firstMatch(scan.text);
    if (verb != null) scan.drop(verb.start, verb.end);
    return true;
  }

  /// "pengen beli keyboard 350rb": a Thing, the amount is its price. Only an
  /// explicit amount counts, so "mau beli iphone 15" keeps its number. Dates
  /// stay in the title: this is a wish, not a plan.
  ParseResult _thingWish(TextScan scan, String text, List<String> tags) {
    final link = _claimLink(scan, remove: true);
    final price = parseExplicitMoney(scan, settings.currency);
    final title = scan.remainder(edgeFillers: titleFillers);
    return ParseResult(
      type: ParseType.someday,
      title: title.isEmpty ? text : title,
      tags: tags,
      confidence: title.isEmpty ? 0.6 : 0.9,
      matchedSpans: scan.sortedSpans(),
      wishKind: WishKind.thing,
      priceMinor: price?.amountMinor,
      priceCurrency: price?.currency,
      link: link?.url,
    );
  }

  /// The first web link in the text.
  ({int start, int end, String url})? _claimLink(
    TextScan scan, {
    required bool remove,
  }) {
    final m = scan.firstFree(wishLinkPattern);
    if (m == null) return null;
    final raw = m.group(0)!.replaceAll(RegExp(r'[.,;:!?)]+$'), '');
    final url = normalizeWishLink(raw);
    if (url == null) return null;
    final end = m.start + raw.length;
    scan.claim(m.start, end, SpanKind.link, remove: remove);
    return (start: m.start, end: end, url: url);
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
