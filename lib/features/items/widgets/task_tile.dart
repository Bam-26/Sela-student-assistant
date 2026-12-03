import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/entities/item.dart';
import 'done_check.dart';
import 'item_editor_sheet.dart';
import 'item_feedback.dart';
import 'item_menu.dart';
import 'repeat_summary.dart';
import 'swipe_to_done.dart';

/// A task row for lists: done check, title, optional subtitle. Tap edits,
/// swipe right toggles done, long-press opens the item menu.
class TaskTile extends ConsumerWidget {
  const TaskTile({
    super.key,
    required this.item,
    this.subtitle,
    this.overdue = false,
  });

  final Item item;
  final String? subtitle;
  final bool overdue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final sub = [
      if (subtitle?.isNotEmpty ?? false) subtitle!,
      if (item.repeat != null) repeatSummary(context, item.repeat),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: SelaSpacing.sm),
      child: SwipeToDone(
        item: item,
        child: Material(
          key: ValueKey('task-${item.id}'),
          color: t.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SelaRadii.block),
            side: BorderSide(color: t.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => showItemEditor(context, item: item),
            onLongPress: () => showItemMenu(context, ref, item),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: SelaSpacing.xs),
              child: Row(
                children: [
                  DoneCheck(
                    done: item.done,
                    semanticLabel: l10n.actionMarkDone,
                    onChanged: () => toggleItemWithUndo(context, ref, item),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: SelaSpacing.sm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: text.bodyLarge?.copyWith(
                              color: item.done ? t.inkMuted : t.ink,
                              decoration: item.done
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          if (sub.isNotEmpty)
                            Text(
                              sub,
                              style: text.bodySmall?.copyWith(
                                color: overdue ? t.danger : t.inkMuted,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
