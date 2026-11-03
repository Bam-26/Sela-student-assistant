import 'package:equatable/equatable.dart';

import 'json_helpers.dart';

/// What kind of thing the user captured. Expenses have their own entity.
enum ItemType { task, event, note, someday }

/// The two kinds of wishlist entry (`ItemType.someday`).
enum WishKind { thing, activity }

/// How an item was created.
enum ItemSource { manual, parser, ai, import }

/// A task, event, note or someday idea.
///
/// - task: may have [dueAt], [estimateMinutes] and a scheduled time
///   ([startAt]/[endAt]) set by the user or by a suggestion (MOVE).
/// - event: fixed [startAt]/[endAt], optional [location].
/// - note: markdown [body], tags.
/// - someday: an undated wish: a [WishKind.thing] to buy ([priceMinor],
///   [priceCurrency], [boughtAt]) or a [WishKind.activity] to do ([location]
///   as the place, [estimateMinutes] as the duration). Either can have a
///   [link] and be [starred].
class Item extends Equatable {
  const Item({
    required this.id,
    required this.type,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.body = '',
    this.startAt,
    this.endAt,
    this.dueAt,
    this.estimateMinutes,
    this.done = false,
    this.doneAt,
    this.tags = const [],
    this.courseId,
    this.location,
    this.source = ItemSource.manual,
    this.wishKind,
    this.priceMinor,
    this.priceCurrency,
    this.link,
    this.starred = false,
    this.boughtAt,
  });

  factory Item.fromJson(Map<String, Object?> json) => Item(
    id: json['id']! as String,
    type: JsonX.readEnum(ItemType.values, json['type'], ItemType.task),
    title: json['title']! as String,
    body: json['body'] as String? ?? '',
    startAt: JsonX.readInstant(json['startAt']),
    endAt: JsonX.readInstant(json['endAt']),
    dueAt: JsonX.readInstant(json['dueAt']),
    estimateMinutes: JsonX.readInt(json['estimateMinutes']),
    done: json['done'] as bool? ?? false,
    doneAt: JsonX.readInstant(json['doneAt']),
    tags: JsonX.readStrings(json['tags']),
    courseId: json['courseId'] as String?,
    location: json['location'] as String?,
    createdAt: JsonX.readInstantRequired(json['createdAt']),
    updatedAt: JsonX.readInstantRequired(json['updatedAt']),
    source: JsonX.readEnum(
      ItemSource.values,
      json['source'],
      ItemSource.manual,
    ),
    wishKind: _wishKindOf(json),
    priceMinor: JsonX.readInt(json['priceMinor']),
    priceCurrency: json['priceCurrency'] as String?,
    link: json['link'] as String?,
    starred: json['starred'] as bool? ?? false,
    boughtAt: JsonX.readInstant(json['boughtAt']),
  );

  /// Backups from before the wishlist have no kind: someday ideas were
  /// activities.
  static WishKind? _wishKindOf(Map<String, Object?> json) {
    final kind = WishKind.values.asNameMap()[json['wishKind']];
    if (kind != null) return kind;
    final type = JsonX.readEnum(ItemType.values, json['type'], ItemType.task);
    return type == ItemType.someday ? WishKind.activity : null;
  }

  final String id;
  final ItemType type;
  final String title;

  /// Markdown.
  final String body;
  final DateTime? startAt;
  final DateTime? endAt;
  final DateTime? dueAt;
  final int? estimateMinutes;
  final bool done;
  final DateTime? doneAt;
  final List<String> tags;
  final String? courseId;
  final String? location;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ItemSource source;
  final WishKind? wishKind;
  final int? priceMinor;
  final String? priceCurrency;
  final String? link;
  final bool starred;
  final DateTime? boughtAt;

  /// A task/event placed at a time of day.
  bool get isScheduled => startAt != null;

  /// A wish to buy. Someday items without a kind count as activities.
  bool get isThing => wishKind == WishKind.thing;

  /// Nullable fields accept an explicit `null` to clear them.
  Item copyWith({
    String? id,
    ItemType? type,
    String? title,
    String? body,
    Object? startAt = unset,
    Object? endAt = unset,
    Object? dueAt = unset,
    Object? estimateMinutes = unset,
    bool? done,
    Object? doneAt = unset,
    List<String>? tags,
    Object? courseId = unset,
    Object? location = unset,
    DateTime? createdAt,
    DateTime? updatedAt,
    ItemSource? source,
    Object? wishKind = unset,
    Object? priceMinor = unset,
    Object? priceCurrency = unset,
    Object? link = unset,
    bool? starred,
    Object? boughtAt = unset,
  }) {
    return Item(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      startAt: startAt == unset ? this.startAt : startAt as DateTime?,
      endAt: endAt == unset ? this.endAt : endAt as DateTime?,
      dueAt: dueAt == unset ? this.dueAt : dueAt as DateTime?,
      estimateMinutes: estimateMinutes == unset
          ? this.estimateMinutes
          : estimateMinutes as int?,
      done: done ?? this.done,
      doneAt: doneAt == unset ? this.doneAt : doneAt as DateTime?,
      tags: tags ?? this.tags,
      courseId: courseId == unset ? this.courseId : courseId as String?,
      location: location == unset ? this.location : location as String?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      source: source ?? this.source,
      wishKind: wishKind == unset ? this.wishKind : wishKind as WishKind?,
      priceMinor: priceMinor == unset ? this.priceMinor : priceMinor as int?,
      priceCurrency: priceCurrency == unset
          ? this.priceCurrency
          : priceCurrency as String?,
      link: link == unset ? this.link : link as String?,
      starred: starred ?? this.starred,
      boughtAt: boughtAt == unset ? this.boughtAt : boughtAt as DateTime?,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'type': type.name,
    'title': title,
    'body': body,
    'startAt': JsonX.instant(startAt),
    'endAt': JsonX.instant(endAt),
    'dueAt': JsonX.instant(dueAt),
    'estimateMinutes': estimateMinutes,
    'done': done,
    'doneAt': JsonX.instant(doneAt),
    'tags': tags,
    'courseId': courseId,
    'location': location,
    'createdAt': JsonX.instant(createdAt),
    'updatedAt': JsonX.instant(updatedAt),
    'source': source.name,
    'wishKind': wishKind?.name,
    'priceMinor': priceMinor,
    'priceCurrency': priceCurrency,
    'link': link,
    'starred': starred,
    'boughtAt': JsonX.instant(boughtAt),
  };

  @override
  List<Object?> get props => [
    id,
    type,
    title,
    body,
    startAt,
    endAt,
    dueAt,
    estimateMinutes,
    done,
    doneAt,
    tags,
    courseId,
    location,
    createdAt,
    updatedAt,
    source,
    wishKind,
    priceMinor,
    priceCurrency,
    link,
    starred,
    boughtAt,
  ];
}
