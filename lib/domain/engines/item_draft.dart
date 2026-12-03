import '../entities/item.dart';
import '../entities/task_repeat.dart';
import '../entities/time_types.dart';
import '../entities/work_session.dart';
import 'item_actions.dart';

/// Why a draft cannot be saved yet.
enum DraftError {
  titleRequired,
  eventNeedsTime,
  endBeforeStart,
  repeatNeedsDate,
  repeatInvalid,
}

/// What the manual add/edit sheet collects, before it becomes an [Item].
///
/// - task: [date]/[dueMinutes] are the deadline; [workSessions] hold planned work.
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
    this.repeat,
    this.scheduledDate,
    this.courseId,
    this.location,
    this.dueMinutes,
    this.dueDateEdited = false,
    this.workSessions,
  });

  /// The editable view of an existing [item].
  factory ItemDraft.fromItem(Item item) {
    final start = item.startAt;
    final end = item.endAt;
    final anchor = item.type == ItemType.task
        ? item.dueAt
        : item.repeat != null
        ? item.dueAt ?? start
        : start ?? item.dueAt;
    return ItemDraft(
      type: item.type,
      title: item.title,
      body: item.body,
      date: anchor == null ? null : LocalDate.fromDateTime(anchor),
      startMinutes: item.type == ItemType.task || start == null
          ? null
          : MinutesOfDay.fromDateTime(start),
      endMinutes: item.type == ItemType.task || start == null || end == null
          ? null
          : LocalDate.fromDateTime(end)
                        .differenceInDays(LocalDate.fromDateTime(start)) *
                    1440 +
                MinutesOfDay.fromDateTime(end),
      estimateMinutes: item.estimateMinutes,
      tags: item.tags,
      repeat: item.repeat,
      scheduledDate: start == null ? null : LocalDate.fromDateTime(start),
      courseId: item.courseId,
      location: item.location,
      workSessions: item.sessions,
      dueMinutes: item.dueAt == null
          ? null
          : MinutesOfDay.fromDateTime(item.dueAt!),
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
  final TaskRepeat? repeat;
  final LocalDate? scheduledDate;
  final String? courseId;
  final String? location;
  final int? dueMinutes;
  final bool dueDateEdited;
  final List<WorkSession>? workSessions;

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
    if ((type == ItemType.task || type == ItemType.event) && repeat != null) {
      if (date == null) return DraftError.repeatNeedsDate;
      if (!repeat!.isValid || repeat!.onOrAfter(date!) == null) {
        return DraftError.repeatInvalid;
      }
    }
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
    final scheduled = type == ItemType.event && repeat != null
        ? (repeat!.onOrAfter(d ?? repeat!.anchor) ?? d)
        : scheduledDate ?? d;
    final start = startMinutes;
    final timed = usesDates && d != null && start != null;
    final keepDone = existing != null && existing.type == type;

    DateTime? dueAt;
    if (type == ItemType.task && d != null) {
      final dueDate = repeat?.onOrAfter(d) ?? d;
      dueAt = dueDate.toDateTime(
        dueMinutes ??
            (existing?.dueAt == null
                ? endOfDayMinutes
                : MinutesOfDay.fromDateTime(existing!.dueAt!)),
      );
    }

    final base =
        existing ??
        Item(id: id, type: type, title: '', createdAt: now, updatedAt: now);
    return base.copyWith(
      type: type,
      title: effectiveTitle,
      body: body,
      startAt: type == ItemType.event && timed
          ? scheduled!.toDateTime(start)
          : null,
      endAt: type == ItemType.event && timed && endMinutes != null
          ? scheduled!.toDateTime(endMinutes!)
          : null,
      dueAt: dueAt,
      workSessions: type == ItemType.task
          ? workSessions ?? existing?.sessions ?? const []
          : const [],
      estimateMinutes: type == ItemType.someday ? estimateMinutes : null,
      tags: tags,
      courseId: courseId ?? base.courseId,
      location: location ?? base.location,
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
      repeat: type == ItemType.task || type == ItemType.event ? repeat : null,
      seriesId: type == ItemType.task ? base.seriesId : null,
    );
  }
}
