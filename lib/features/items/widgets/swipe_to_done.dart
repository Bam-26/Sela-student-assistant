import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/entities/item.dart';
import 'item_feedback.dart';

/// Swipe a task to the right to toggle done. The row stays in place (the
/// list updates from the repository), so nothing is actually dismissed.
class SwipeToDone extends ConsumerWidget {
  const SwipeToDone({
    super.key,
    required this.item,
    required this.child,
    this.onToggle,
    this.gestureId,
  });
  final Future<void> Function()? onToggle;
  final String? gestureId;

  final Item item;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (item.type != ItemType.task) return child;
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    return Dismissible(
      key: ValueKey('swipe-${gestureId ?? item.id}'),
      direction: DismissDirection.startToEnd,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: SelaSpacing.lg),
        decoration: BoxDecoration(
          color: t.success.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(SelaRadii.block),
        ),
        child: Row(
          children: [
            Icon(item.done ? Icons.replay : Icons.check, color: t.success),
            const SizedBox(width: SelaSpacing.sm),
            Text(
              item.done ? l10n.actionMarkUndone : l10n.actionMarkDone,
              style: TextStyle(color: t.success, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
      confirmDismiss: (_) async {
        if (onToggle != null) {
          await onToggle!();
        } else {
          await toggleItemWithUndo(context, ref, item);
        }
        return false;
      },
      child: child,
    );
  }
}
