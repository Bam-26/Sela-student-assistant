import 'package:drift/drift.dart';

import '../../domain/entities/rules_doc.dart';
import '../../domain/repositories/rules_repository.dart';
import '../db/database.dart';

class DriftRulesRepository implements RulesRepository {
  DriftRulesRepository(this._db);

  static const _rowId = 1;

  final AppDatabase _db;

  SimpleSelectStatement<$RulesDocTableTable, RulesDocRow> get _row =>
      _db.select(_db.rulesDocTable)..where((t) => t.id.equals(_rowId));

  RulesDoc? _map(RulesDocRow? row) => row == null
      ? null
      : RulesDoc(
          markdown: row.markdown,
          updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt),
        );

  @override
  Stream<RulesDoc?> watch() => _row.watchSingleOrNull().map(_map);

  @override
  Future<RulesDoc?> load() async => _map(await _row.getSingleOrNull());

  @override
  Future<void> save(RulesDoc doc) => _db
      .into(_db.rulesDocTable)
      .insertOnConflictUpdate(
        RulesDocTableCompanion.insert(
          id: const Value(_rowId),
          markdown: doc.markdown,
          updatedAt: doc.updatedAt.millisecondsSinceEpoch,
        ),
      );

  @override
  Future<void> clear() => _db.delete(_db.rulesDocTable).go();
}
