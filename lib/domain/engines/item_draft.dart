import '../entities/item.dart';
import '../entities/time_types.dart';
import 'item_actions.dart';

/// Why a draft cannot be saved yet.
enum DraftError { titleRequired, eventNeedsTime, endBeforeStart }

/// What the manual add/edit sheet collects, before it becomes an [Item].
///
/// - task: [date] alone = due that day; [date] + [startMinutes] = scheduled.
/// - event: needs [date] and [startMinutes].
/// - note / someday: dates and times are ignored.
class ItemDraft {
  const ItemDraft({
    required this.type,
    this.title = '',
    this.body = '',
    this.date,
    this.startMinutes,
    this.endMinutes,
    this.estimateMinutes,
    this.tags = const [],
  });

  /// The editable view of an existing [item].
  factory ItemDraft.fromItem(Item item) {
    final start = item.startAt;
    final end = item.endAt;
    final anchor = start ?? item.dueAt;
    final sameDayEnd =
        start != null &&
        end != null &&
        LocalDate.fromDateTime(end) == LocalDate.fromDateTime(start);
    return ItemDraft(
      type: item.type,
      title: item.title,
      body: item.body,
      date: anchor == null ? null : LocalDate.fromDateTime(anchor),
      startMinutes: start == null ? null : MinutesOfDay.fromDateTime(start),
      endMinutes: sameDayEnd ? MinutesOfDay.fromDateTime(end) : null,
      estimateMinutes: item.estimateMinutes,
      tags: item.tags,
    );
  }

  final ItemType type;
  final String title;
  final String body;
  final LocalDate? date;
  final int? startMinutes;
  final int? endMinutes;
  final int? estimateMinutes;
  final List<String> tags;

  bool get usesDates => type == ItemType.task || type == ItemType.event;

  /// The title to save: typed title, or (notes only) the body's first line.
  String get effectiveTitle {
    final t = title.trim();
    if (t.isNotEmpty || type != ItemType.note) return t;
    final firstLine = body
        .split('\n')
        .map((l) => l.replaceAll(RegExp(r'^[#>\-*\s]+'), '').trim())
        .firstWhere((l) => l.isNotEmpty, orElse: () => '');
    return firstLine.length > 60 ? firstLine.substring(0, 60) : firstLine;
  }

  /// Null when the draft can be saved.
  DraftError? validate() {
    if (effectiveTitle.isEmpty) return DraftError.titleRequired;
    if (type == ItemType.event && (date == null || startMinutes == null)) {
      return DraftError.eventNeedsTime;
    }
    final s = startMinutes;
    final e = endMinutes;
    if (usesDates && s != null && e != null && e <= s) {
      return DraftError.endBeforeStart;
    }
    return null;
  }

  /// Builds the item to save. Editing keeps [existing]'s id, creation time,
  /// source, course and location (and a task's due date when it gets a time).
  Item toItem({required String id, required DateTime now, Item? existing}) {
    final d = date;
    final start = startMinutes;
    final timed = usesDates && d != null && start != null;
    final keepDone = existing != null && existing.type == type;

    DateTime? dueAt;
    if (type == ItemType.task) {
      if (timed) {
        dueAt = existing?.dueAt;
      } else if (d != null) {
        final oldDue = existing?.dueAt;
        dueAt = d.toDateTime(
          oldDue == null ? endOfDayMinutes : MinutesOfDay.fromDateTime(oldDue),
        );
      }
    }

    final base =
        existing ??
        Item(id: id, type: type, title: '', createdAt: now, updatedAt: now);
    return base.copyWith(
      type: type,
      title: effectiveTitle,
      body: body,
      startAt: timed ? d.toDateTime(start) : null,
      endAt: timed && endMinutes != null ? d.toDateTime(endMinutes!) : null,
      dueAt: dueAt,
      estimateMinutes: type == ItemType.task || type == ItemType.someday
          ? estimateMinutes
          : null,
      tags: tags,
      done: keepDone ? existing.done : false,
      doneAt: keepDone ? existing.doneAt : null,
      updatedAt: now,
      wishKind: type == ItemType.someday
          ? (base.wishKind ?? WishKind.activity)
          : null,
      priceMinor: type == ItemType.someday ? base.priceMinor : null,
      priceCurrency: type == ItemType.someday ? base.priceCurrency : null,
      link: type == ItemType.someday ? base.link : null,
      starred: type == ItemType.someday && base.starred,
      boughtAt: type == ItemType.someday ? base.boughtAt : null,
    );
  }
}
