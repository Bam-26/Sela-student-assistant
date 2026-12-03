import '../entities/item.dart';
import '../entities/item_change.dart';

/// Tasks, events, notes and someday ideas.
///
/// Lists are ordered by `createdAt` (oldest first); callers sort further.
abstract interface class ItemRepository {
  /// All items; emits the current list on listen and after every change.
  Stream<List<Item>> watchAll();

  /// Items of one [type].
  Stream<List<Item>> watchByType(ItemType type);

  Future<List<Item>> getAll();

  Future<Item?> getById(String id);

  /// Inserts or replaces (by id).
  Future<void> save(Item item);

  Future<void> delete(String id);
  Future<bool> apply(ItemChange change);

  /// Removes everything and stores [items] (backup import).
  Future<void> replaceAll(List<Item> items);
}
