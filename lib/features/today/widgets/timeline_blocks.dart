import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/engines/free_slot_finder.dart';
import '../../../domain/entities/item.dart';
import '../../items/widgets/done_check.dart';
import 'dashed_border.dart';

/// Tinted block with a 4 px colored bar on the left (DESIGN "timeline").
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

  /// Defaults to the 14% tint of [color] over the surface.
  final Color? fill;
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final radius = BorderRadius.circular(SelaRadii.block);
    return Material(
      color: fill ?? CoursePalette.tint(color, background: t.surface),
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: color),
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
  Widget build(BuildContext context) => Semantics(
    label: label,
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SelaSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(SelaRadii.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    ),
  );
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
    return TintedBlock(
      key: ValueKey('item-${item.id}'),
      color: isTask ? t.sunny : t.brand,
      fill: isTask ? t.surface : t.brandSoft,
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
            )
          else
            Padding(
              padding: const EdgeInsets.all(SelaSpacing.sm),
              child: Icon(Icons.event_outlined, color: t.brand, size: 20),
            ),
        ],
      ),
    );
  }
}

/// A free gap: dashed outline, "Free 13:00–15:00 · 2h". Tap to fill it.
class FreeSlotBlock extends StatelessWidget {
  const FreeSlotBlock({super.key, required this.range, this.onTap});

  final MinuteRange range;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    return DashedBorder(
      color: t.inkMuted.withValues(alpha: 0.5),
      radius: SelaRadii.block,
      child: InkWell(
        borderRadius: BorderRadius.circular(SelaRadii.block),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SelaSpacing.md,
              vertical: SelaSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.freeSlot(
                      Fmt.timeRange(range.start, range.end),
                      Fmt.duration(l10n, range.end - range.start),
                    ),
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: t.inkMuted),
                  ),
                ),
                Icon(Icons.add, size: 18, color: t.inkMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
