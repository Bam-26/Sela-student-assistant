import 'package:flutter/material.dart';

import '../../../core/haptics.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/sela_snack_bar.dart';
import '../../../domain/entities/expense.dart';
import '../providers.dart';

/// Deletes [expense] and offers Undo in a snackbar. Used by the swipe on a
/// transaction row and by Delete in the edit sheet. Pass the messenger and
/// strings read before any route closes, so the snackbar still shows.
Future<void> deleteExpenseWithUndo({
  required ScaffoldMessengerState messenger,
  required AppLocalizations l10n,
  required MoneyActions actions,
  required Expense expense,
}) async {
  void show(String message, {SnackBarAction? action}) {
    if (!messenger.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(selaSnackBar(content: Text(message), action: action));
  }

  try {
    if (!await actions.delete(expense)) {
      show(l10n.moneyEntryChanged);
      return;
    }
  } on Object {
    show(l10n.moneyDeleteFailed);
    return;
  }

  Haptics.delete();
  show(
    expense.isIncome ? l10n.moneyIncomeDeleted : l10n.moneyDeleted,
    action: SnackBarAction(
      label: l10n.actionUndo,
      onPressed: () async {
        try {
          if (!await actions.save(expense)) show(l10n.itemUndoFailed);
        } on Object {
          show(l10n.itemSaveFailed);
        }
      },
    ),
  );
}
