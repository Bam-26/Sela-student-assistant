import 'package:drift/drift.dart';

import '../../domain/entities/item.dart';
import '../../domain/entities/item_change.dart';
import '../../domain/repositories/item_repository.dart';
import '../db/database.dart';
import '../db/mappers.dart';

class DriftItemRepository implements ItemRepository {
  DriftItemRepository(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$ItemsTable, ItemRow> _query([ItemType? type]) {
    final query = _db.select(_db.items)
      ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);
    if (type != null) query.where((t) => t.type.equals(type.name));
    return query;
  }

  List<Item> _map(List<ItemRow> rows) => [for (final r in rows) r.toEntity()];

  @override
  Stream<List<Item>> watchAll() => _query().watch().map(_map);

  @override
  Stream<List<Item>> watchByType(ItemType type) =>
      _query(type).watch().map(_map);

  @override
  Future<List<Item>> getAll() => _query().get().then(_map);

  @override
  Future<Item?> getById(String id) async {
    final row = await (_db.select(
      _db.items,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row?.toEntity();
  }

  @override
  Future<void> save(Item item) =>
      _db.into(_db.items).insertOnConflictUpdate(item.toCompanion());

  @override
  Future<void> delete(String id) =>
      (_db.delete(_db.items)..where((t) => t.id.equals(id))).go();

  @override
  Future<bool> apply(ItemChange change) => _db.transaction(() async {
    final expected = {for (final item in change.before) item.id: item};
    final next = {for (final item in change.after) item.id: item};
    if (expected.length != change.before.length ||
        next.length != change.after.length) {
      return false;
    }
    for (final id in {...expected.keys, ...next.keys}) {
      if (await getById(id) != expected[id]) return false;
    }
    for (final id in expected.keys.where((id) => !next.containsKey(id))) {
      await delete(id);
    }
    for (final item in next.values) {
      await save(item);
    }
    return true;
  });

  @override
  Future<void> replaceAll(List<Item> items) => _db.transaction(() async {
    await _db.delete(_db.items).go();
    await _db.batch(
      (b) => b.insertAll(_db.items, [for (final i in items) i.toCompanion()]),
    );
  });
}
