import 'package:drift/drift.dart';

import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../db/database.dart';
import '../db/mappers.dart';

class DriftExpenseRepository implements ExpenseRepository {
  DriftExpenseRepository(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$ExpensesTable, ExpenseRow> _query({
    DateTime? from,
    DateTime? to,
  }) {
    final query = _db.select(_db.expenses)
      ..orderBy([
        (t) => OrderingTerm.desc(t.spentAt),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    if (from != null && to != null) {
      query.where(
        (t) =>
            t.spentAt.isBiggerOrEqualValue(from.millisecondsSinceEpoch) &
            t.spentAt.isSmallerThanValue(to.millisecondsSinceEpoch),
      );
    }
    return query;
  }

  List<Expense> _map(List<ExpenseRow> rows) => [
    for (final r in rows) r.toEntity(),
  ];

  @override
  Stream<List<Expense>> watchAll() => _query().watch().map(_map);

  @override
  Stream<List<Expense>> watchBetween(DateTime from, DateTime to) =>
      _query(from: from, to: to).watch().map(_map);

  @override
  Future<List<Expense>> getAll() => _query().get().then(_map);

  @override
  Future<Expense?> getById(String id) async {
    final row = await (_db.select(
      _db.expenses,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row?.toEntity();
  }

  @override
  Future<void> save(Expense expense) =>
      _db.into(_db.expenses).insertOnConflictUpdate(expense.toCompanion());

  @override
  Future<void> delete(String id) =>
      (_db.delete(_db.expenses)..where((t) => t.id.equals(id))).go();

  @override
  Future<void> replaceAll(List<Expense> expenses) => _db.transaction(() async {
    await _db.delete(_db.expenses).go();
    await _db.batch(
      (b) => b.insertAll(_db.expenses, [
        for (final e in expenses) e.toCompanion(),
      ]),
    );
  });
}
