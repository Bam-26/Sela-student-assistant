import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/haptics.dart';
import '../../core/providers.dart';
import '../../data/services/json_backup_service.dart' show TransactionRunner;
import '../../domain/engines/event_deletion.dart';
import '../../domain/engines/item_actions.dart' as actions;
import '../../domain/engines/item_draft.dart';
import '../../domain/engines/task_changes.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/item_change.dart';
import '../../domain/entities/time_types.dart';
import '../../domain/repositories/item_repository.dart';
import 'work_session_actions.dart';

/// Every item (tasks, events, notes, someday ideas).
final itemsProvider = StreamProvider<List<Item>>(
  (ref) => ref.watch(itemRepositoryProvider).watchAll(),
);

/// Items of one type (oldest first).
final itemsOfTypeProvider = StreamProvider.family<List<Item>, ItemType>(
  (ref, type) => ref.watch(itemRepositoryProvider).watchByType(type),
);

final itemActionsProvider = Provider<ItemActions>(
  (ref) => ItemActions(
    ref.watch(itemRepositoryProvider),
    ref.watch(clockProvider),
    ref.watch(idGeneratorProvider),
    transaction: ref.watch(transactionRunnerProvider),
    validateDraft: (task, old, allow) =>
        ref.read(workSessionActionsProvider).checkDraft(task, old, allow),
  ),
);

/// Writes items on behalf of the UI (Today, Someday, Notes, Calendar).
class ItemActions {
  ItemActions(
    this._repo,
    this._clock,
    this._newId, {
    TransactionRunner? transaction,
    this.validateDraft,
  }) : transaction = transaction ?? ((action) => action());
  final TransactionRunner transaction;
  final Future<void> Function(Item, Item?, bool)? validateDraft;

  final ItemRepository _repo;
  final Clock _clock;
  final String Function() _newId;
  final _pending = <String>{};

  DateTime get _now =>
      DateTime.fromMillisecondsSinceEpoch(_clock.now().millisecondsSinceEpoch);

  /// Saves [draft] as a new item, or over [existing]. Returns the saved item.
  Future<Item> saveDraft(
    ItemDraft draft, {
    Item? existing,
    bool allowWorkWarnings = false,
  }) async {
    if (draft.validate() != null) {
      throw const FormatException('Invalid item draft');
    }
    final item = draft.toItem(
      id: existing?.id ?? _newId(),
      now: _now,
      existing: existing,
    );
    await transaction(() async {
      await validateDraft?.call(item, existing, allowWorkWarnings);
      if (!await _repo.apply(ItemChange(before: [?existing], after: [item]))) {
        throw StateError('Item changed while editing');
      }
    });
    Haptics.success();
    return item;
  }

  Future<void> toggleDone(Item item) async {
    await changeDone(item);
  }

  Future<ItemChange?> changeDone(Item item) async {
    if (!_pending.add(item.id)) return null;
    try {
      final current = await _repo.getById(item.id);
      if (current != item) return null;
      final change = completionChange(
        item,
        _now,
        item.repeat != null && !item.done ? _newId() : item.id,
      );
      if (!await _repo.apply(change)) return null;
      Haptics.success();
      return change;
    } finally {
      _pending.remove(item.id);
    }
  }

  Future<ItemChange?> changeDelete(
    Item item, {
    bool onlyOccurrence = false,
    LocalDate? occurrenceDate,
  }) async {
    final change = item.type == ItemType.event && item.repeat != null
        ? eventDeletionChange(
            item,
            occurrenceDate ?? LocalDate.fromDateTime(item.startAt!),
            _now,
            onlyOccurrence: onlyOccurrence,
            followingId: _newId(),
          )
        : deletionChange(item, _now, onlyOccurrence: onlyOccurrence);
    if (!await _repo.apply(change)) return null;
    Haptics.delete();
    return change;
  }

  Future<bool> undo(ItemChange change) => _repo.apply(change.reversed);

  Future<void> moveToTomorrow(Item item) async {
    await changeMove(item);
  }

  Future<void> moveToSomeday(Item item) async {
    await changeMove(item, someday: true);
  }

  Future<ItemChange?> changeMove(Item item, {bool someday = false}) async {
    final changed = someday
        ? actions.moveToSomeday(item, _now)
        : actions.moveToTomorrow(item, _now);
    final change = ItemChange(before: [item], after: [changed]);
    if (!await _repo.apply(change)) return null;
    Haptics.select();
    return change;
  }

  /// Returns the change (for Undo), or null when [item] changed meanwhile.
  Future<ItemChange?> promoteToTask(Item item, LocalDate due) =>
      _replace(item, actions.promoteToTask(item, due, _now));

  Future<ItemChange?> promoteToEvent(Item item, LocalDate date, int start) =>
      _replace(item, actions.promoteToEvent(item, date, start, _now));

  Future<ItemChange?> _replace(Item before, Item after) async {
    final change = ItemChange(before: [before], after: [after]);
    return await _repo.apply(change) ? change : null;
  }

  /// Saves an already complete item (the wishlist editor).
  Future<void> save(Item item) => _repo.save(item);

  Future<void> toggleStar(Item item) {
    Haptics.select();
    return _repo.save(
      item.copyWith(starred: !item.starred, updatedAt: _clock.now()),
    );
  }

  /// [bought] false puts the wish back; a logged expense stays in Money.
  Future<void> setBought(Item item, {required bool bought}) {
    Haptics.success();
    final now = _clock.now();
    return _repo.save(
      item.copyWith(boughtAt: bought ? now : null, updatedAt: now),
    );
  }

  Future<void> delete(Item item) {
    Haptics.delete();
    return _repo.delete(item.id);
  }

  /// Puts a deleted item back (snackbar undo).
  Future<void> restore(Item item) => _repo.save(item);
}
