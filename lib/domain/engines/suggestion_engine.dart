import 'package:equatable/equatable.dart';

import '../entities/item.dart';
import '../entities/rule.dart';
import '../entities/suggestion_feedback.dart';
import '../entities/time_types.dart';
import 'free_slot_finder.dart';
import 'rule_extractor.dart' show defaultNoMealUnderMinutes;

/// What Sela proposes for a free slot.
enum SuggestionKind { doTask, someday, meal, rest }

/// Why (picked by the UI to phrase the reason line).
enum SuggestionReason {
  overdue,
  dueToday,
  dueTomorrow,
  dueInDays,
  noDueDate,
  somedayIdea,
  mealTime,
  breather,
}

/// Default task allocation and fallback duration for a wishlist activity.
const int defaultSuggestionMinutes = 30;

/// Tasks due later than this many days ahead are not suggested.
const int suggestionHorizonDays = 7;

enum MealType { lunch, dinner }

/// Identifies meals created by Got it, including the original minute-based
/// ids. The scheduled date is authoritative after editing/moving an event.
MealType? scheduledMealType(Item item, LocalDate date) {
  if (item.type != ItemType.event ||
      item.startAt == null ||
      LocalDate.fromDateTime(item.startAt!) != date) {
    return null;
  }
  final match = RegExp(r'^sela-\d{4}-\d{2}-\d{2}-meal-(.+)$')
      .firstMatch(item.id);
  if (match == null) return null;
  final suffix = match.group(1)!;
  for (final meal in MealType.values) {
    if (suffix == meal.name || suffix.startsWith('${meal.name}-')) return meal;
  }
  final minutes = int.tryParse(suffix);
  if (minutes == null) return null;
  return mealWindows
      .where((w) => minutes >= w.range.start && minutes < w.range.end)
      .firstOrNull
      ?.type;
}

/// When a meal may be suggested, and when it ideally starts.
class MealWindow {
  const MealWindow(this.type, this.range, this.preferredStart);

  final MealType type;
  final MinuteRange range;
  final int preferredStart;
}

/// Meal windows (minutes of day) for meal suggestions.
const List<MealWindow> mealWindows = [
  MealWindow(MealType.lunch, MinuteRange(11 * 60 + 30, 14 * 60), 12 * 60),
  MealWindow(MealType.dinner, MinuteRange(18 * 60, 20 * 60 + 30), 18 * 60),
];

/// Overlap with a meal window needed to suggest eating.
const int mealMinutes = 30;

/// Length of the meal time shown on the card.
const int mealDisplayMinutes = 60;

/// Today, a meal is not offered earlier than this before it starts.
const int mealLeadMinutes = 90;

/// Gaps shorter than this (and with nothing else to do) get a "breather".
const int breatherMaxMinutes = 30;

/// One proposal for one free slot (SPEC F7).
class Suggestion extends Equatable {
  const Suggestion({
    required this.slot,
    required this.window,
    required this.startMinutes,
    required this.kind,
    required this.reason,
    required this.needsMinutes,
    this.item,
    this.dueInDays,
    this.minBlockMinutes,
    this.meal,
  });

  /// The day's free slot (not trimmed by "now"); its start identifies the
  /// slot in [SuggestionFeedback].
  final MinuteRange slot;

  /// The part of [slot] that is still usable (after now / quiet hours); for
  /// a meal, the meal time inside it.
  final MinuteRange window;

  /// Where "Put it here" places the item.
  final int startMinutes;
  final SuggestionKind kind;
  final SuggestionReason reason;
  final int needsMinutes;

  /// The task or someday idea; null for meal / rest.
  final Item? item;

  /// For [SuggestionReason.dueInDays].
  final int? dueInDays;

  /// Set when a My Rules min-block made this task need more time.
  final int? minBlockMinutes;

  /// Which meal, for [SuggestionKind.meal].
  final MealType? meal;

  /// Stable identity for cycling in the UI.
  String get key => '${slot.start}:${item?.id ?? kind.name}';

  @override
  List<Object?> get props => [
    slot,
    window,
    startMinutes,
    kind,
    reason,
    needsMinutes,
    item,
    dueInDays,
    minBlockMinutes,
    meal,
  ];
}

/// Ranked suggestions for [date] (SPEC F7, ARCHITECTURE "Suggestions").
///
/// [slots] are the day's free slots (untrimmed); on today they are cut at
/// [now] (placement rounded up to 5 min). Per slot, in time order: a meal
/// (lunch/dinner windows, gap ≥ the meal rule, today at most
/// [mealLeadMinutes] before it starts), then fitting tasks by
/// urgency + fit, else Someday ideas, else a breather for tiny gaps. Each
/// item is offered only in its first fitting slot. Today's [feedback]:
/// dismissed items never come back today; later/accepted ones skip that
/// slot only (no item = meal/rest of that slot).
List<Suggestion> suggest({
  required LocalDate date,
  required DateTime now,
  required List<MinuteRange> slots,
  required List<Item> tasks,
  List<Item> someday = const [],
  ExtractedRules rules = ExtractedRules.empty,
  List<SuggestionFeedback> feedback = const [],
  Set<MealType> scheduledMeals = const {},
}) {
  final today = LocalDate.fromDateTime(now);
  if (date.isBefore(today)) return const [];
  final nowMinutes = date == today ? MinutesOfDay.fromDateTime(now) : 0;
  final todays = [
    for (final f in feedback)
      if (f.date == date) f,
  ];
  final dismissed = {
    for (final f in todays)
      if (f.action == SuggestionAction.dismissed) f.itemId,
  };
  bool skipped(MinuteRange slot, String? itemId) =>
      dismissed.contains(itemId) ||
      todays.any((f) => f.itemId == itemId && f.slotStartMinutes == slot.start);

  final candidates = [
    for (final t in tasks)
      if (t.type == ItemType.task &&
          !t.done &&
          !t.isScheduled &&
          _withinHorizon(t, date))
        t,
  ];
  final ideas = [
    for (final s in someday)
      if (s.type == ItemType.someday && !s.done && !s.isThing) s,
  ];
  final used = <String>{};
  final mealsUsed = <MealType>{...scheduledMeals};
  final out = <Suggestion>[];

  for (final slot in [...slots]..sort((a, b) => a.start.compareTo(b.start))) {
    final open = MinuteRange(
      slot.start > nowMinutes ? slot.start : nowMinutes,
      slot.end,
    );
    if (open.duration < minFreeSlotMinutes) continue;
    final start = _roundUp5(open.start);
    final perSlot = <Suggestion>[];

    // Meal: lunch / dinner window, gap long enough for the rule.
    final mealUnder =
        rules.noMealSuggestionUnderMinutes ?? defaultNoMealUnderMinutes;
    for (final w in mealWindows) {
      final overlap = open.intersect(w.range);
      if (overlap.duration < mealMinutes ||
          open.duration < mealUnder ||
          mealsUsed.contains(w.type) ||
          skipped(slot, null)) {
        continue;
      }
      final mealTime = _mealTime(w, overlap);
      if (date == today && mealTime.start - nowMinutes > mealLeadMinutes) {
        continue;
      }
      mealsUsed.add(w.type);
      perSlot.add(
        Suggestion(
          slot: slot,
          window: mealTime,
          startMinutes: mealTime.start,
          kind: SuggestionKind.meal,
          reason: SuggestionReason.mealTime,
          needsMinutes: mealMinutes,
          meal: w.type,
        ),
      );
      break;
    }

    // Study: inside quiet hours only.
    final studyStart = _roundUp5(
      rules.quietBefore != null && rules.quietBefore! > start
          ? rules.quietBefore!
          : start,
    );
    final studyEnd = rules.quietAfter != null && rules.quietAfter! < open.end
        ? rules.quietAfter!
        : open.end;
    final room = studyEnd - studyStart;

    Suggestion? fit(Item item, SuggestionKind kind) {
      if (used.contains(item.id) || skipped(slot, item.id)) return null;
      final minBlock = rules.minBlockFor(item.title, item.tags);
      final estimate = item.type == ItemType.someday
          ? item.estimateMinutes ?? defaultSuggestionMinutes
          : defaultSuggestionMinutes;
      final needs = minBlock != null && minBlock > estimate
          ? minBlock
          : estimate;
      if (room < needs || needs <= 0) return null;
      // Never propose work that ends after a deadline still ahead. Overdue
      // tasks are offered anyway: the card says they are overdue.
      final due = item.dueAt;
      if (kind == SuggestionKind.doTask &&
          due != null &&
          !due.isBefore(now) &&
          date.toDateTime(studyStart + needs).isAfter(due)) {
        return null;
      }
      final (reason, days) = kind == SuggestionKind.someday
          ? (SuggestionReason.somedayIdea, null)
          : _urgency(item, date, now);
      return Suggestion(
        slot: slot,
        window: open,
        startMinutes: studyStart,
        kind: kind,
        reason: reason,
        needsMinutes: needs,
        item: item,
        dueInDays: days,
        minBlockMinutes: minBlock != null && minBlock >= estimate
            ? minBlock
            : null,
      );
    }

    double score(Suggestion s) =>
        _urgencyScore(s.item!, date, now) + 10 * s.needsMinutes / room;

    final taskFits = [
      for (final t in candidates) ?fit(t, SuggestionKind.doTask),
    ]..sort(_byScore(score));
    perSlot.addAll(taskFits);
    if (taskFits.isEmpty) {
      perSlot.addAll([for (final s in ideas) ?fit(s, SuggestionKind.someday)]);
    }
    if (perSlot.isEmpty &&
        open.duration < breatherMaxMinutes &&
        !skipped(slot, null)) {
      perSlot.add(
        Suggestion(
          slot: slot,
          window: open,
          startMinutes: start,
          kind: SuggestionKind.rest,
          reason: SuggestionReason.breather,
          needsMinutes: open.end - start,
        ),
      );
    }
    for (final s in perSlot) {
      if (s.item case final item?) used.add(item.id);
    }
    out.addAll(perSlot);
  }
  return out;
}

/// The meal time inside [overlap]: from the preferred start when possible,
/// always leaving at least [mealMinutes] before the overlap ends.
MinuteRange _mealTime(MealWindow w, MinuteRange overlap) {
  final wanted = _roundUp5(
    overlap.start > w.preferredStart ? overlap.start : w.preferredStart,
  );
  final latest = overlap.end - mealMinutes;
  final start = wanted < latest ? wanted : latest;
  final end = start + mealDisplayMinutes;
  return MinuteRange(start, end < overlap.end ? end : overlap.end);
}

/// Highest score first; ties by title then id (stable across runs).
Comparator<Suggestion> _byScore(double Function(Suggestion) score) => (a, b) {
  final byScore = score(b).compareTo(score(a));
  if (byScore != 0) return byScore;
  final byTitle = a.item!.title.compareTo(b.item!.title);
  return byTitle != 0 ? byTitle : a.item!.id.compareTo(b.item!.id);
};

bool _withinHorizon(Item task, LocalDate date) {
  final due = task.dueAt;
  if (due == null) return true;
  return LocalDate.fromDateTime(due).differenceInDays(date) <=
      suggestionHorizonDays;
}

(SuggestionReason, int?) _urgency(Item task, LocalDate date, DateTime now) {
  final due = task.dueAt;
  if (due == null) return (SuggestionReason.noDueDate, null);
  if (due.isBefore(now)) return (SuggestionReason.overdue, null);
  final days = LocalDate.fromDateTime(due).differenceInDays(date);
  if (days <= 0) return (SuggestionReason.dueToday, null);
  if (days == 1) return (SuggestionReason.dueTomorrow, null);
  return (SuggestionReason.dueInDays, days);
}

/// Overdue 100, today 80, tomorrow 60, then −8 per day, no due date 10.
double _urgencyScore(Item task, LocalDate date, DateTime now) {
  final due = task.dueAt;
  if (due == null) return 10;
  if (due.isBefore(now)) return 100;
  final days = LocalDate.fromDateTime(due).differenceInDays(date);
  if (days <= 0) return 80;
  return 60 - 8.0 * (days - 1);
}

int _roundUp5(int minutes) => (minutes + 4) ~/ 5 * 5;
