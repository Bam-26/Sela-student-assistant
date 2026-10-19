import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../domain/entities/item.dart';
import '../providers.dart';
import 'item_editor_sheet.dart';

enum ItemMenuAction { toggleDone, edit, moveTomorrow, moveSomeday, delete }

/// Long-press actions for a task/event: done, edit, move to tomorrow,
/// move to Someday, delete (with undo).
Future<void> showItemMenu(
  BuildContext context,
  WidgetRef ref,
  Item item,
) async {
  final l10n = AppLocalizations.of(context);
  final dated = item.type == ItemType.task || item.type == ItemType.event;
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
  final l10n = AppLocalizations.of(context);
  final actions = ref.read(itemActionsProvider);
  final messenger = ScaffoldMessenger.maybeOf(context);
  void say(String text, {VoidCallback? undo}) {
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          action: undo == null
              ? null
              : SnackBarAction(label: l10n.actionUndo, onPressed: undo),
        ),
      );
  }

  switch (action) {
    case ItemMenuAction.toggleDone:
      await actions.toggleDone(item);
    case ItemMenuAction.edit:
      await showItemEditor(context, item: item);
    case ItemMenuAction.moveTomorrow:
      await actions.moveToTomorrow(item);
      say(l10n.msgMovedTomorrow, undo: () => actions.restore(item));
    case ItemMenuAction.moveSomeday:
      await actions.moveToSomeday(item);
      say(l10n.msgMovedSomeday, undo: () => actions.restore(item));
    case ItemMenuAction.delete:
      await actions.delete(item);
      say(l10n.msgDeleted, undo: () => actions.restore(item));
  }
}
