import 'package:equatable/equatable.dart';

import '../entities/expense.dart';
import '../entities/item.dart' show WishKind;
import '../entities/json_helpers.dart';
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
/// - [start]/[end] are minutes since midnight on [date].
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
  });

  /// Reads the JSON the AI returns (same field names as [toJson]). Unknown
  /// or malformed values are dropped instead of throwing.
  factory ParseResult.fromJson(Map<String, Object?> json) {
    LocalDate? date;
    final rawDate = json['date'];
    if (rawDate is String && rawDate.isNotEmpty) {
      try {
        date = LocalDate.parse(rawDate);
      } on FormatException {
        date = null;
      }
    }
    int? minutes(Object? v) {
      if (v is String && v.isNotEmpty) {
        try {
          return MinutesOfDay.parse(v);
        } on FormatException {
          return null;
        }
      }
      return JsonX.readInt(v);
    }

    final category = json['category'];
    final rawConfidence = json['confidence'];
    final rawTags = json['tags'];
    final type = JsonX.readEnum(ParseType.values, json['type'], ParseType.task);
    final isWish = type == ParseType.someday;
    final price = isWish ? JsonX.readInt(json['priceMinor']) : null;
    final hasPrice = price != null && price > 0;
    final start = minutes(json['start']);
    final due = type == ParseType.task && date != null
        ? date.toDateTime(start ?? MinutesOfDay.of(23, 59))
        : null;
    return ParseResult(
      type: type,
      title: (json['title'] as String? ?? '').trim(),
      date: date,
      start: start,
      end: minutes(json['end']),
      dueAt: due,
      estimateMinutes: JsonX.readInt(json['estimateMinutes']),
      venue: _blankToNull(json['venue']) ?? _blankToNull(json['place']),
      courseId: _blankToNull(json['courseId']),
      amountMinor: JsonX.readInt(json['amountMinor']),
      currency: _blankToNull(json['currency']),
      category: category is String
          ? JsonX.readEnum(
              ExpenseCategory.values,
              category,
              ExpenseCategory.other,
            )
          : null,
      tags: rawTags is List ? rawTags.whereType<String>().toList() : const [],
      confidence: rawConfidence is num
          ? rawConfidence.toDouble().clamp(0, 1).toDouble()
          : 0.7,
      origin: ParseOrigin.ai,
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
      dueAt: dueAt == unset ? this.dueAt : dueAt as DateTime?,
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
    'type': type.name,
    'title': title,
    'date': date?.toIso(),
    'start': start == null ? null : MinutesOfDay.format(start!),
    'end': end == null ? null : MinutesOfDay.format(end!),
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
  return t.isEmpty ? null : t;
}
