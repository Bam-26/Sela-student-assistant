import '../entities/suggestion_feedback.dart';
import '../entities/time_types.dart';

/// Reactions to suggestions (accepted / later / dismissed), per day.
abstract interface class SuggestionFeedbackRepository {
  Stream<List<SuggestionFeedback>> watchForDate(LocalDate date);

  Future<List<SuggestionFeedback>> getForDate(LocalDate date);

  Future<List<SuggestionFeedback>> getAll();

  Future<void> add(SuggestionFeedback feedback);

  /// Deletes feedback older than [date] (housekeeping).
  Future<void> deleteBefore(LocalDate date);

  Future<void> replaceAll(List<SuggestionFeedback> feedback);
}
