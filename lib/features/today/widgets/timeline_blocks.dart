import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/engines/free_slot_finder.dart';
import '../../../domain/entities/item.dart';
import '../../items/widgets/done_check.dart';

/// One tappable stop beside the route line: no box, the rail carries the color.
class RouteStop extends StatelessWidget {
  const RouteStop({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(SelaRadii.block),
    onTap: onTap,
    onLongPress: onLongPress,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          SelaSpacing.sm,
          SelaSpacing.sm,
          SelaSpacing.xs,
          SelaSpacing.lg,
        ),
        child: child,
      ),
    ),
  );
}

/// A row with a short colored route mark on its left (Close the day).
class TintedBlock extends StatelessWidget {
  const TintedBlock({
    super.key,
    required this.color,
    required this.child,
    this.fill,
    this.onTap,
    this.onLongPress,
  });

  final Color color;

  /// Defaults to no fill.
  final Color? fill;
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(SelaRadii.block);
    return Material(
      color: fill ?? Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 6,
                margin: const EdgeInsets.symmetric(vertical: SelaSpacing.xs),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(SelaRadii.pill),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    SelaSpacing.md,
                    SelaSpacing.sm,
                    SelaSpacing.sm,
                    SelaSpacing.sm,
                  ),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small rounded label ("Cancelled", "Moved", …).
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return Semantics(
      label: label,
      excludeSemantics: true,
      // The hue goes on a dot: amber text on a tint fails contrast.
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: SelaSpacing.sm,
          vertical: 2,
        ),
        decoration: BoxDecoration(
          color: t.surfaceAlt,
          borderRadius: BorderRadius.circular(SelaRadii.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: SelaSpacing.xs),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: t.ink, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// [style] struck through and muted when [struck].
TextStyle? struckStyle(TextStyle? style, bool struck, Color muted) => struck
    ? style?.copyWith(decoration: TextDecoration.lineThrough, color: muted)
    : style;

/// A scheduled task (with a done check) or an event.
class ItemBlock extends StatelessWidget {
  const ItemBlock({
    super.key,
    required this.item,
    required this.range,
    this.onTap,
    this.onLongPress,
    this.onToggleDone,
  });

  final Item item;
  final MinuteRange range;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onToggleDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final text = Theme.of(context).textTheme;
    final isTask = item.type == ItemType.task;
    final struck = isTask && item.done;
    final meta = [
      Fmt.timeRange(range.start, range.end),
      if (item.location case final loc? when loc.isNotEmpty) loc,
    ].join(' · ');
    return RouteStop(
      key: ValueKey('item-${item.id}'),
      onTap: onTap,
      onLongPress: onLongPress,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: struckStyle(
                    text.titleSmall?.copyWith(
                      color: t.ink,
                      fontWeight: FontWeight.w600,
                    ),
                    struck,
                    t.inkMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(meta, style: text.bodySmall?.copyWith(color: t.inkMuted)),
              ],
            ),
          ),
          if (isTask)
            DoneCheck(
              done: item.done,
              onChanged: onToggleDone ?? () {},
              semanticLabel: l10n.actionMarkDone,
            ),
        ],
      ),
    );
  }
}

/// A free gap, "Free 13:00–15:00 · 2h", in brand ink beside the dotted line;
/// longer gaps take more room. Tap to fill it.
class FreeSlotBlock extends StatelessWidget {
  const FreeSlotBlock({super.key, required this.range, this.onTap});

  final MinuteRange range;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final minutes = range.end - range.start;
    return InkWell(
      borderRadius: BorderRadius.circular(SelaRadii.block),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: (minutes * 0.6).clamp(48.0, 96.0),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SelaSpacing.sm,
            vertical: SelaSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.freeSlot(
                    Fmt.timeRange(range.start, range.end),
                    Fmt.duration(l10n, minutes),
                  ),
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: t.brand),
                ),
              ),
              Icon(Icons.add, size: 18, color: t.brand),
            ],
          ),
        ),
      ),
    );
  }
}
