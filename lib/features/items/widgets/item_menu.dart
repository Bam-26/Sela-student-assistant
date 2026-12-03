import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/time_types.dart';
import '../providers.dart';
import 'item_editor_sheet.dart';
import 'item_feedback.dart';

enum ItemMenuAction { toggleDone, edit, moveTomorrow, moveSomeday, delete }

/// Long-press actions for a task/event: done, edit, move to tomorrow,
/// move to Someday, delete (with undo).
Future<void> showItemMenu(
  BuildContext context,
  WidgetRef ref,
  Item item,
) async {
  final l10n = AppLocalizations.of(context);
  final dated =
      item.type == ItemType.task ||
      (item.type == ItemType.event && item.repeat == null);
  final action = await showModalBottomSheet<ItemMenuAction>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(
              item.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const Divider(),
          for (final (action, icon, label) in [
            if (item.type == ItemType.task)
              (
                ItemMenuAction.toggleDone,
                item.done ? Icons.replay : Icons.check_circle_outline,
                item.done ? l10n.actionMarkUndone : l10n.actionMarkDone,
              ),
            (ItemMenuAction.edit, Icons.edit_outlined, l10n.actionEdit),
            if (dated) ...[
              (
                ItemMenuAction.moveTomorrow,
                Icons.wb_twilight_outlined,
                l10n.actionMoveTomorrow,
              ),
              (
                ItemMenuAction.moveSomeday,
                Icons.bookmark_border,
                l10n.actionMoveSomeday,
              ),
            ],
            (ItemMenuAction.delete, Icons.delete_outline, l10n.actionDelete),
          ])
            ListTile(
              key: ValueKey('menu-${action.name}'),
              leading: Icon(icon),
              title: Text(label),
              onTap: () => Navigator.pop(context, action),
            ),
        ],
      ),
    ),
  );
  if (action == null || !context.mounted) return;
  await runItemAction(context, ref, item, action);
}

/// Performs [action] on [item] and confirms it with a snackbar.
Future<void> runItemAction(
  BuildContext context,
  WidgetRef ref,
  Item item,
  ItemMenuAction action,
) async {
  final occurrenceDate = item.type == ItemType.event && item.startAt != null
      ? LocalDate.fromDateTime(item.startAt!)
      : null;
  if (item.type == ItemType.event &&
      item.repeat != null &&
      action != ItemMenuAction.edit) {
    final saved = await ref.read(itemRepositoryProvider).getById(item.id);
    if (saved == null || !context.mounted) return;
    item = saved;
  }
  final l10n = AppLocalizations.of(context);
  final actions = ref.read(itemActionsProvider);
  final messenger = ScaffoldMessenger.maybeOf(context);
  switch (action) {
    case ItemMenuAction.toggleDone:
      await toggleItemWithUndo(context, ref, item);
    case ItemMenuAction.edit:
      await showItemEditor(context, item: item);
    case ItemMenuAction.moveTomorrow:
      final change = await actions.changeMove(item);
      if (messenger != null) {
        showItemChange(messenger, actions, change, l10n, l10n.msgMovedTomorrow);
      }
    case ItemMenuAction.moveSomeday:
      final change = await actions.changeMove(item, someday: true);
      if (messenger != null) {
        showItemChange(messenger, actions, change, l10n, l10n.msgMovedSomeday);
      }
    case ItemMenuAction.delete:
      await deleteItemWithUndo(
        context,
        ref,
        item,
        occurrenceDate: occurrenceDate,
      );
  }
}
