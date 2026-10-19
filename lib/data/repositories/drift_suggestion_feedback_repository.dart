import 'package:drift/drift.dart';

import '../../domain/entities/suggestion_feedback.dart';
import '../../domain/entities/time_types.dart';
import '../../domain/repositories/suggestion_feedback_repository.dart';
import '../db/database.dart';
import '../db/mappers.dart';

class DriftSuggestionFeedbackRepository
    implements SuggestionFeedbackRepository {
  DriftSuggestionFeedbackRepository(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$SuggestionFeedbackTableTable, SuggestionFeedbackRow>
  _query([LocalDate? date]) {
    final query = _db.select(_db.suggestionFeedbackTable)
      ..orderBy([
        (t) => OrderingTerm.asc(t.date),
        (t) => OrderingTerm.asc(t.slotStart),
      ]);
    if (date != null) query.where((t) => t.date.equals(date.toIso()));
    return query;
  }

  List<SuggestionFeedback> _map(List<SuggestionFeedbackRow> rows) => [
    for (final r in rows) r.toEntity(),
  ];

  @override
  Stream<List<SuggestionFeedback>> watchForDate(LocalDate date) =>
      _query(date).watch().map(_map);

  @override
  Future<List<SuggestionFeedback>> getForDate(LocalDate date) =>
      _query(date).get().then(_map);

  @override
  Future<List<SuggestionFeedback>> getAll() => _query().get().then(_map);

  @override
  Future<void> add(SuggestionFeedback feedback) => _db
      .into(_db.suggestionFeedbackTable)
      .insertOnConflictUpdate(feedback.toCompanion());

  @override
  Future<void> deleteBefore(LocalDate date) => (_db.delete(
    _db.suggestionFeedbackTable,
  )..where((t) => t.date.isSmallerThanValue(date.toIso()))).go();

  @override
  Future<void> replaceAll(List<SuggestionFeedback> feedback) =>
      _db.transaction(() async {
        await _db.delete(_db.suggestionFeedbackTable).go();
        await _db.batch(
          (b) => b.insertAll(_db.suggestionFeedbackTable, [
            for (final f in feedback) f.toCompanion(),
          ]),
        );
      });
}
