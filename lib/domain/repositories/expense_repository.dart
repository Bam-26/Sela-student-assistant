import '../entities/expense.dart';

/// Logged expenses. Lists are ordered by `spentAt`, newest first.
abstract interface class ExpenseRepository {
  Stream<List<Expense>> watchAll();

  /// Expenses with `from <= spentAt < to`.
  Stream<List<Expense>> watchBetween(DateTime from, DateTime to);

  Future<List<Expense>> getAll();

  Future<Expense?> getById(String id);

  /// Inserts or replaces (by id).
  Future<void> save(Expense expense);

  Future<void> delete(String id);

  Future<void> replaceAll(List<Expense> expenses);
}
