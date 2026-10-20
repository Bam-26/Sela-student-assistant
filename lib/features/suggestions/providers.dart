import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/haptics.dart';
import '../../core/providers.dart';
import '../../domain/engines/free_slot_finder.dart';
import '../../domain/engines/suggestion_engine.dart';
import '../../domain/engines/timeline_builder.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/suggestion_feedback.dart';
import '../../domain/entities/time_types.dart';
import '../../domain/repositories/item_repository.dart';
import '../../domain/repositories/suggestion_feedback_repository.dart';
import '../rules/providers.dart';
import '../today/providers.dart';

/// Suggestion feedback of one day.
final suggestionFeedbackProvider =
    StreamProvider.family<List<SuggestionFeedback>, LocalDate>(
      (ref, date) =>
          ref.watch(suggestionFeedbackRepositoryProvider).watchForDate(date),
    );

/// Today's ranked suggestions (SPEC F7). Recomputes when items, the
/// schedule, rules, feedback change and every minute.
final suggestionsProvider = Provider<AsyncValue<List<Suggestion>>>((ref) {
  final now = ref.watch(nowProvider);
  final date = LocalDate.fromDateTime(now);
  final rules = ref.watch(extractedRulesProvider);
  final feedback = ref.watch(suggestionFeedbackProvider(date));
  final source = ref.watch(scheduleSourceProvider);
  if (feedback.hasError && !feedback.hasValue) {
    return AsyncValue.error(feedback.error!, feedback.stackTrace!);
  }
  if (!feedback.hasValue) return const AsyncValue.loading();
  return source.whenData((s) {
    final slots = findFreeSlots(
      date: date,
      windowStart: s.settings.activeStartMinutes,
      windowEnd: s.settings.activeEndMinutes,
      busy: busyRanges(
        date: date,
        occurrences: s.engine.occurrencesOn(date),
        items: s.items,
      ),
    );
    return suggest(
      date: date,
      now: now,
      slots: slots,
      tasks: [
        for (final i in s.items)
          if (i.type == ItemType.task) i,
      ],
      someday: [
        for (final i in s.items)
          if (i.type == ItemType.someday) i,
      ],
      rules: rules,
      feedback: feedback.requireValue,
    );
  });
});

final suggestionActionsProvider = Provider<SuggestionActions>(
  (ref) => SuggestionActions(
    ref.watch(itemRepositoryProvider),
    ref.watch(suggestionFeedbackRepositoryProvider),
    ref.watch(clockProvider),
    ref.watch(idGeneratorProvider),
  ),
);

/// What the Sela card's buttons do.
class SuggestionActions {
  SuggestionActions(this._items, this._feedback, this._clock, this._newId);

  final ItemRepository _items;
  final SuggestionFeedbackRepository _feedback;
  final Clock _clock;
  final String Function() _newId;

  /// MOVE the suggested item into the slot: start at the suggestion's
  /// start, end after the minutes it needs. A Someday idea becomes a task.
  /// Returns the moved item (null for meal/rest, which are just accepted).
  Future<Item?> putHere(Suggestion s) async {
    final item = s.item;
    final date = LocalDate.fromDateTime(_clock.now());
    await _record(s, SuggestionAction.accepted);
    if (item == null) return null;
    final start = date.toDateTime(s.startMinutes);
    final moved = item.copyWith(
      type: ItemType.task,
      startAt: start,
      endAt: start.add(Duration(minutes: s.needsMinutes)),
      estimateMinutes: item.estimateMinutes ?? s.needsMinutes,
      updatedAt: _clock.now(),
    );
    await _items.save(moved);
    Haptics.success();
    return moved;
  }

  /// Not in this slot; it may come back in a later slot today.
  Future<void> later(Suggestion s) => _record(s, SuggestionAction.later);

  /// Not today at all.
  Future<void> dismiss(Suggestion s) => _record(s, SuggestionAction.dismissed);

  Future<void> _record(Suggestion s, SuggestionAction action) => _feedback.add(
    SuggestionFeedback(
      id: _newId(),
      date: LocalDate.fromDateTime(_clock.now()),
      slotStartMinutes: s.slot.start,
      itemId: s.item?.id,
      action: action,
    ),
  );
}
