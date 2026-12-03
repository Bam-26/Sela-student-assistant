import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/item_change.dart';
import '../../domain/parsing/parse_outcome.dart';
import '../items/providers.dart';
import '../money/providers.dart';
import '../schedule/providers.dart';

/// How to take back what the smart input just saved (snackbar Undo).
/// Every undo is compare-and-swap: it returns false when the saved thing
/// has changed since, and then nothing is touched. The actions are read
/// now, so Undo still works after the input bar is gone.
Future<bool> Function()? undoForOutcome(WidgetRef ref, ParseOutcome outcome) {
  switch (outcome) {
    case ItemOutcome(:final item, :final previous):
      final actions = ref.read(itemActionsProvider);
      return () => actions.undo(ItemChange(before: [?previous], after: [item]));
    case ItemCancellationOutcome(:final change):
      final actions = ref.read(itemActionsProvider);
      return () => actions.undo(change);
    case ExpenseOutcome(:final expense):
      final actions = ref.read(moneyActionsProvider);
      return () => actions.delete(expense);
    case ClassChangeOutcome(:final exception, :final previous):
      final actions = ref.read(timetableActionsProvider);
      return () => actions.undoException(exception, previous: previous);
    case ProblemOutcome():
      return null;
  }
}
