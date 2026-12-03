import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/widgets/sela_snack_bar.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/item_change.dart';
import '../../../domain/entities/time_types.dart';
import '../providers.dart';
import 'repeat_delete_dialog.dart';

Future<void> toggleItemWithUndo(
  BuildContext context,
  WidgetRef ref,
  Item item,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final actions = ref.read(itemActionsProvider);
  try {
    final change = await actions.changeDone(item);
    if (!context.mounted) return;
    final next = change?.after
        .where((i) => i.id == item.id && !i.done)
        .firstOrNull;
    final message = next?.repeat != null && next?.dueAt != null
        ? l10n.taskNext(Fmt.date(context, LocalDate.fromDateTime(next!.dueAt!)))
        : item.done
        ? l10n.taskReopened
        : l10n.taskCompleted;
    showItemChange(messenger, actions, change, l10n, message);
  } on Object {
    messenger.showSnackBar(selaSnackBar(content: Text(l10n.itemSaveFailed)));
  }
}

void showItemChange(
  ScaffoldMessengerState messenger,
  ItemActions actions,
  ItemChange? change,
  AppLocalizations l10n,
  String message,
) {
  if (change != null) {
    showUndoFeedback(messenger, l10n, message, () => actions.undo(change));
    return;
  }
  _showFeedback(messenger, l10n.itemChanged);
}

void showItemSaved(
  ScaffoldMessengerState messenger,
  ItemActions actions,
  AppLocalizations l10n,
  Item saved, {
  Item? previous,
}) {
  final label = switch (saved.type) {
    ItemType.task => l10n.typeTask,
    ItemType.event => l10n.typeEvent,
    ItemType.note => l10n.typeNote,
    ItemType.someday => l10n.typeSomeday,
  };
  showItemChange(
    messenger,
    actions,
    ItemChange(before: [?previous], after: [saved]),
    l10n,
    l10n.inputSaved(label),
  );
}

void showUndoFeedback(
  ScaffoldMessengerState messenger,
  AppLocalizations l10n,
  String message,
  Future<bool> Function() undo,
) {
  _showFeedback(
    messenger,
    message,
    action: SnackBarAction(
      label: l10n.actionUndo,
      onPressed: () async {
        var restored = false;
        try {
          restored = await undo();
        } on Object {
          // A failed reversal uses the same feedback as a stale Undo.
        }
        if (!restored) _showFeedback(messenger, l10n.itemUndoFailed);
      },
    ),
  );
}

void _showFeedback(
  ScaffoldMessengerState messenger,
  String message, {
  SnackBarAction? action,
}) {
  if (!messenger.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(selaSnackBar(content: Text(message), action: action));
}

/// Returns true when the item was changed. Cancelling keeps it untouched.
Future<bool> deleteItemWithUndo(
  BuildContext context,
  WidgetRef ref,
  Item item, {
  LocalDate? occurrenceDate,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final actions = ref.read(itemActionsProvider);
  var one = false;
  if (item.type == ItemType.someday) {
    if (!await confirmWishDelete(context, item)) return false;
    if (!context.mounted) return false;
  }
  if (item.repeat != null &&
      (item.type == ItemType.task || item.type == ItemType.event)) {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => RepeatDeleteDialog(
        taskTitle: item.title,
        isEvent: item.type == ItemType.event,
      ),
    );
    if (result == null || !context.mounted) return false;
    one = result;
  }
  try {
    final change = await actions.changeDelete(
      item,
      onlyOccurrence: one,
      occurrenceDate: occurrenceDate,
    );
    showItemChange(messenger, actions, change, l10n, l10n.msgDeleted);
    return change != null;
  } on Object {
    messenger.showSnackBar(selaSnackBar(content: Text(l10n.itemSaveFailed)));
    return false;
  }
}

Future<bool> confirmWishDelete(BuildContext context, Item item) async {
  final l10n = AppLocalizations.of(context);
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('${l10n.actionDelete}?'),
          content: Text(item.title),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              key: const ValueKey('wishDeleteConfirm'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.actionDelete),
            ),
          ],
        ),
      ) ??
      false;
}
