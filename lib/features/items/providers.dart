import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/haptics.dart';
import '../../core/providers.dart';
import '../../domain/engines/item_actions.dart' as actions;
import '../../domain/engines/item_draft.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/time_types.dart';
import '../../domain/repositories/item_repository.dart';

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
  ),
);

/// Writes items on behalf of the UI (Today, Someday, Notes, Calendar).
class ItemActions {
  ItemActions(this._repo, this._clock, this._newId);

  final ItemRepository _repo;
  final Clock _clock;
  final String Function() _newId;

  /// Saves [draft] as a new item, or over [existing]. Returns the saved item.
  Future<Item> saveDraft(ItemDraft draft, {Item? existing}) async {
    final item = draft.toItem(
      id: existing?.id ?? _newId(),
      now: _clock.now(),
      existing: existing,
    );
    await _repo.save(item);
    Haptics.success();
    return item;
  }

  Future<void> toggleDone(Item item) {
    Haptics.success();
    return _repo.save(actions.toggleDone(item, _clock.now()));
  }

  Future<void> moveToTomorrow(Item item) {
    Haptics.select();
    return _repo.save(actions.moveToTomorrow(item, _clock.now()));
  }

  Future<void> moveToSomeday(Item item) {
    Haptics.select();
    return _repo.save(actions.moveToSomeday(item, _clock.now()));
  }

  Future<void> promoteToTask(Item item, LocalDate due) =>
      _repo.save(actions.promoteToTask(item, due, _clock.now()));

  Future<void> promoteToEvent(Item item, LocalDate date, int start) =>
      _repo.save(actions.promoteToEvent(item, date, start, _clock.now()));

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
