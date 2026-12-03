import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/haptics.dart';
import '../../core/providers.dart';
import '../../data/services/json_backup_service.dart' show TransactionRunner;
import '../../domain/engines/free_slot_finder.dart';
import '../../domain/engines/item_actions.dart' show clearWishFields;
import '../../domain/engines/suggestion_engine.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/item_change.dart';
import '../../domain/entities/suggestion_feedback.dart';
import '../../domain/entities/time_types.dart';
import '../../domain/entities/work_session.dart';
import '../../domain/repositories/item_repository.dart';
import '../../domain/repositories/suggestion_feedback_repository.dart';
import '../items/work_session_actions.dart';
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
      windowEnd: s.settings.activeWindowEnd,
      busy: s.busyOn(date),
    );
    return suggest(
          date: date,
          now: now,
          slots: slots,
          tasks: [
            for (final i in s.items)
              if (i.type == ItemType.task) i,
          ],
          rules: rules,
          feedback: feedback.requireValue,
          scheduledMeals: {
            for (final item in s.items) ?scheduledMealType(item, date),
          },
        )
        .where(
          (suggestion) =>
              s.settings.mealRestSuggestionsEnabled ||
              (suggestion.kind != SuggestionKind.meal &&
                  suggestion.kind != SuggestionKind.rest),
        )
        .toList();
  });
});

final suggestionActionsProvider = Provider<SuggestionActions>(
  (ref) => SuggestionActions(
    ref.watch(itemRepositoryProvider),
    ref.watch(suggestionFeedbackRepositoryProvider),
    ref.watch(clockProvider),
    ref.watch(idGeneratorProvider),
    transaction: ref.watch(transactionRunnerProvider),
    checkWork: ref.watch(workSessionActionsProvider).checkSession,
  ),
);

/// What the Sela card's buttons do.
class SuggestionActions {
  SuggestionActions(
    this._items,
    this._feedback,
    this._clock,
    this._newId, {
    required this.transaction,
    this.checkWork,
  });

  final ItemRepository _items;
  final SuggestionFeedbackRepository _feedback;
  final Clock _clock;
  final String Function() _newId;
  final TransactionRunner transaction;

  /// Re-checks a new work session against the latest timetable and items
  /// (throws [WorkSessionWarning]), as the work session sheet does.
  final Future<void> Function(Item task, WorkSession session)? checkWork;

  /// Whole milliseconds, as stored, so Undo's compare-and-swap matches.
  DateTime get _storedNow =>
      DateTime.fromMillisecondsSinceEpoch(_clock.now().millisecondsSinceEpoch);

  /// MOVE the suggested item into the slot: start at the suggestion's
  /// start, end after the minutes it needs. A Someday idea becomes a task.
  /// Meals and rest create a scheduled event; returns the scheduled item.
  Future<Item?> putHere(Suggestion s) async => (await putHereChange(s)).item;

  /// [putHere] plus the change it made, for Undo (null when the slot was
  /// already planned and nothing was written).
  Future<({Item item, ItemChange? change})> putHereChange(Suggestion s) async {
    final item = s.item;
    final date = LocalDate.fromDateTime(_clock.now());
    if (item == null) {
      late Item planned;
      ItemChange? created;
      await transaction(() async {
        if (s.kind == SuggestionKind.meal) {
          final existing = (await _items.getAll())
              .where((item) => scheduledMealType(item, date) == s.meal)
              .firstOrNull;
          if (existing != null) {
            planned = existing;
            return;
          }
        }
        final id = s.kind == SuggestionKind.meal
            ? 'sela-${date.toIso()}-meal-${s.meal!.name}-${_newId()}'
            : 'sela-${date.toIso()}-${s.kind.name}-${s.startMinutes}';
        final existing = await _items.getById(id);
        if (existing != null) {
          planned = existing;
          return;
        }
        final now = _storedNow;
        final start = date.toDateTime(s.startMinutes);
        planned = Item(
          id: id,
          type: ItemType.event,
          title: s.kind == SuggestionKind.meal
              ? (s.meal == MealType.dinner ? 'Dinner' : 'Lunch')
              : 'Rest',
          startAt: start,
          endAt: start.add(Duration(minutes: s.needsMinutes)),
          createdAt: now,
          updatedAt: now,
        );
        final change = ItemChange(before: const [], after: [planned]);
        if (!await _items.apply(change)) {
          throw StateError('Suggestion already scheduled');
        }
        created = change;
        await _record(s, SuggestionAction.accepted);
      });
      return (item: planned, change: created);
    }
    final start = date.toDateTime(s.startMinutes);
    final session = WorkSession(
      id: _newId(),
      startAt: start,
      endAt: start.add(Duration(minutes: s.needsMinutes)),
    );
    final moved = clearWishFields(item).copyWith(
      type: ItemType.task,
      startAt: null,
      endAt: null,
      workSessions: [...item.sessions, session],
      estimateMinutes: null,
      updatedAt: _storedNow,
    );
    final change = ItemChange(before: [item], after: [moved]);
    await transaction(() async {
      await _checkWork(moved, session);
      if (!await _items.apply(change)) {
        throw StateError('Suggested item changed');
      }
      await _record(s, SuggestionAction.accepted);
    });
    Haptics.success();
    return (item: moved, change: change);
  }

  /// The slot may have filled up or the deadline moved since the card was
  /// built: a clash, or ending before a deadline still ahead, is refused
  /// (SPEC work sessions). Tapping Put here on an overdue task is the
  /// confirmation that working after its deadline is fine.
  Future<void> _checkWork(Item task, WorkSession session) async {
    final check = checkWork;
    if (check == null) return;
    try {
      await check(task, session);
    } on WorkSessionWarning catch (warning) {
      final due = task.dueAt;
      final overdue = due != null && due.isBefore(_clock.now());
      if (warning.conflict || !overdue) rethrow;
    }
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
