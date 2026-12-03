import 'package:equatable/equatable.dart';

import '../entities/expense.dart';
import '../entities/item.dart' show Item, WishKind;
import '../entities/json_helpers.dart';
import '../entities/task_repeat.dart';
import '../entities/time_types.dart';
import 'wish_link.dart';

/// What the smart input thinks the user typed (SPEC F6).
enum ParseType {
  task,
  event,
  note,
  someday,
  expense,
  income,
  classExtra,
  classCancel;

  /// Money going out or coming in.
  bool get isMoney => this == expense || this == income;
}

/// Which part of the input a [MatchedSpan] covers (for highlighting).
enum SpanKind { type, date, time, duration, venue, course, money, link }

/// A recognised piece of the input text: `text.substring(start, end)`.
class MatchedSpan extends Equatable {
  const MatchedSpan(this.start, this.end, this.kind);

  final int start;
  final int end;
  final SpanKind kind;

  bool overlaps(int s, int e) => s < end && e > start;

  @override
  List<Object?> get props => [start, end, kind];

  @override
  String toString() => '${kind.name}[$start,$end)';
}

/// Where a parse result came from.
enum ParseOrigin { local, ai }

/// The structured reading of one smart-input line.
///
/// - [date] is the day the text refers to (event/class day, task due day).
/// - [start]/[end] are minutes since midnight on [date]; an end >= 1440
///   can represent the following day.
/// - [dueAt] is set for tasks with a date (23:59 unless a time was given).
/// - [amountMinor] is in the minor units of [currency] (see `currencyDecimals`).
/// - [wishKind], [priceMinor], [priceCurrency] and [link] describe a wish
///   (`ParseType.someday`); [venue] is an activity's place.
class ParseResult extends Equatable {
  const ParseResult({
    required this.type,
    required this.title,
    this.date,
    this.start,
    this.end,
    this.dueAt,
    this.repeat,
    this.repeatIssue = false,
    this.estimateMinutes,
    this.venue,
    this.courseId,
    this.amountMinor,
    this.currency,
    this.category,
    this.tags = const [],
    this.confidence = 0,
    this.matchedSpans = const [],
    this.origin = ParseOrigin.local,
    this.wishKind,
    this.priceMinor,
    this.priceCurrency,
    this.link,
    this.changeExisting = false,
    this.cancelExisting = false,
    this.scheduleWork = false,
    this.ambiguousTaskTime = false,
    this.changeTarget,
    this.changeDate,
  });

  /// Reads the JSON the AI returns (same field names as [toJson]). Unknown
  /// or malformed values are dropped instead of throwing.
  factory ParseResult.fromJson(Map<String, Object?> json) {
    LocalDate? date;
    final rawDate = json['date'];
    if (rawDate is String && rawDate.isNotEmpty) {
      try {
        date = LocalDate.parse(rawDate);
        if (date.year < 1 || date.year > 9999) date = null;
      } on FormatException {
        date = null;
      }
    }
    int? boundedInt(Object? v, int min, int max) {
      if (v is! num ||
          !v.isFinite ||
          v != v.truncateToDouble() ||
          v < min ||
          v > max) {
        return null;
      }
      return v.toInt();
    }

    int? minutes(Object? v, {bool end = false}) {
      if (v is String && v.isNotEmpty) {
        try {
          final value = MinutesOfDay.parse(v);
          return value <= (end ? 2879 : 1439) ? value : null;
        } on FormatException {
          return null;
        }
      }
      return boundedInt(v, 0, end ? 2879 : 1439);
    }

    final category = json['category'];
    final rawConfidence = json['confidence'];
    final rawTags = json['tags'];
    final type = JsonX.readEnum(ParseType.values, json['type'], ParseType.task);
    final isWish = type == ParseType.someday;
    final price = isWish
        ? boundedInt(json['priceMinor'], 1, 9007199254740991)
        : null;
    final hasPrice = price != null && price > 0;
    final start = minutes(json['start']);
    final title = json['title'] is String
        ? (json['title'] as String).trim()
        : '';
    if (title.length > 4096) throw const FormatException('AI title too long');
    final due = type == ParseType.task && date != null
        ? date.toDateTime(start ?? MinutesOfDay.of(23, 59))
        : null;
    return ParseResult(
      type: type,
      title: title,
      date: date,
      start: start,
      end: minutes(json['end'], end: true),
      dueAt: due,
      estimateMinutes: type == ParseType.someday
          ? boundedInt(json['estimateMinutes'], 1, 1440)
          : null,
      venue: _blankToNull(json['venue']) ?? _blankToNull(json['place']),
      courseId: _blankToNull(json['courseId']),
      amountMinor: boundedInt(json['amountMinor'], 1, 9007199254740991),
      currency: _blankToNull(json['currency']),
      category: category is String
          ? JsonX.readEnum(
              ExpenseCategory.values,
              category,
              ExpenseCategory.other,
            )
          : null,
      tags: rawTags is List
          ? rawTags
                .whereType<String>()
                .where((t) => t.length <= 100)
                .take(100)
                .toList()
          : const [],
      confidence: rawConfidence is num && rawConfidence.isFinite
          ? rawConfidence.toDouble().clamp(0, 1).toDouble()
          : 0.7,
      origin: ParseOrigin.ai,
      repeat: _readRepeat(json['repeat']),
      wishKind: isWish ? WishKind.values.asNameMap()[json['wishKind']] : null,
      priceMinor: hasPrice ? price : null,
      priceCurrency: hasPrice
          ? _blankToNull(json['priceCurrency'])?.toUpperCase()
          : null,
      link: isWish ? normalizeWishLink(json['link'] as String?) : null,
    );
  }

  final ParseType type;
  final String title;
  final LocalDate? date;
  final int? start;
  final int? end;
  final DateTime? dueAt;
  final TaskRepeat? repeat;
  final bool repeatIssue;
  final int? estimateMinutes;
  final String? venue;
  final String? courseId;
  final int? amountMinor;
  final String? currency;
  final ExpenseCategory? category;
  final List<String> tags;

  /// 0..1; below 0.6 the AI is asked (when available).
  final double confidence;
  final List<MatchedSpan> matchedSpans;
  final ParseOrigin origin;
  final WishKind? wishKind;
  final int? priceMinor;
  final String? priceCurrency;
  final String? link;
  final bool changeExisting;

  /// Local command only; never trusted from AI JSON.
  final bool cancelExisting;
  final bool scheduleWork;
  final bool ambiguousTaskTime;
  final Item? changeTarget;
  final LocalDate? changeDate;

  /// The price of a wish; an amount counts too when the type was switched
  /// from Expense in the preview.
  int? get wishPriceMinor => priceMinor ?? amountMinor;
  String? get wishPriceCurrency => priceCurrency ?? currency;

  /// The kind of a wish: a Thing when it has a price, else an Activity.
  WishKind get effectiveWishKind =>
      wishKind ??
      ((wishPriceMinor ?? 0) > 0 ? WishKind.thing : WishKind.activity);

  ParseResult copyWith({
    ParseType? type,
    String? title,
    Object? date = unset,
    Object? start = unset,
    Object? end = unset,
    Object? dueAt = unset,
    Object? repeat = unset,
    bool? repeatIssue,
    Object? estimateMinutes = unset,
    Object? venue = unset,
    Object? courseId = unset,
    Object? amountMinor = unset,
    Object? currency = unset,
    Object? category = unset,
    List<String>? tags,
    double? confidence,
    List<MatchedSpan>? matchedSpans,
    ParseOrigin? origin,
    Object? wishKind = unset,
    Object? priceMinor = unset,
    Object? priceCurrency = unset,
    Object? link = unset,
  }) {
    return ParseResult(
      type: type ?? this.type,
      title: title ?? this.title,
      date: date == unset ? this.date : date as LocalDate?,
      start: start == unset ? this.start : start as int?,
      end: end == unset ? this.end : end as int?,
      changeExisting: changeExisting,
      cancelExisting: cancelExisting,
      scheduleWork: scheduleWork,
      ambiguousTaskTime: ambiguousTaskTime,
      changeTarget: changeTarget,
      changeDate: changeDate,
      dueAt: dueAt == unset ? this.dueAt : dueAt as DateTime?,
      repeat: repeat == unset ? this.repeat : repeat as TaskRepeat?,
      repeatIssue: repeatIssue ?? this.repeatIssue,
      estimateMinutes: estimateMinutes == unset
          ? this.estimateMinutes
          : estimateMinutes as int?,
      venue: venue == unset ? this.venue : venue as String?,
      courseId: courseId == unset ? this.courseId : courseId as String?,
      amountMinor: amountMinor == unset
          ? this.amountMinor
          : amountMinor as int?,
      currency: currency == unset ? this.currency : currency as String?,
      category: category == unset
          ? this.category
          : category as ExpenseCategory?,
      tags: tags ?? this.tags,
      confidence: confidence ?? this.confidence,
      matchedSpans: matchedSpans ?? this.matchedSpans,
      origin: origin ?? this.origin,
      wishKind: wishKind == unset ? this.wishKind : wishKind as WishKind?,
      priceMinor: priceMinor == unset ? this.priceMinor : priceMinor as int?,
      priceCurrency: priceCurrency == unset
          ? this.priceCurrency
          : priceCurrency as String?,
      link: link == unset ? this.link : link as String?,
    );
  }

  Map<String, Object?> toJson() => {
    'repeat': repeat?.toJson(),
    'type': type.name,
    'title': title,
    'date': date?.toIso(),
    'start': start == null ? null : MinutesOfDay.format(start!),
    'end': end == null
        ? null
        : end! > MinutesOfDay.perDay
        ? end
        : MinutesOfDay.format(end!),
    'estimateMinutes': estimateMinutes,
    'venue': venue,
    'courseId': courseId,
    'amountMinor': amountMinor,
    'currency': currency,
    'category': category?.name,
    'tags': tags,
    'confidence': confidence,
    'wishKind': wishKind?.name,
    'priceMinor': priceMinor,
    'priceCurrency': priceCurrency,
    'link': link,
    'place': type == ParseType.someday ? venue : null,
  };

  @override
  List<Object?> get props => [
    type,
    title,
    date,
    start,
    end,
    dueAt,
    repeat,
    repeatIssue,
    changeExisting,
    cancelExisting,
    scheduleWork,
    ambiguousTaskTime,
    changeTarget,
    changeDate,
    estimateMinutes,
    venue,
    courseId,
    amountMinor,
    currency,
    category,
    tags,
    confidence,
    matchedSpans,
    origin,
    wishKind,
    priceMinor,
    priceCurrency,
    link,
  ];

  @override
  String toString() => 'ParseResult(${toJson()})';
}

String? _blankToNull(Object? v) {
  if (v is! String) return null;
  final t = v.trim();
  return t.isEmpty || t.length > 4096 ? null : t;
}

TaskRepeat? _readRepeat(Object? value) {
  if (value is! Map<String, Object?>) return null;
  try {
    return TaskRepeat.fromJson(value);
  } on Object {
    return null;
  }
}
