import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/stempel.dart';
import '../../../domain/engines/free_slot_finder.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/time_types.dart';
import '../../items/widgets/done_check.dart';

/// A row with a short colored edge on its left (Close the day).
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
              Container(width: 8, color: color),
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

/// A stamped label ("Cancelled", "Moved", …).
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.color = SelaStamp.red,
    this.angle = -0.08,
  });

  final String label;
  final Color color;
  final double angle;

  @override
  Widget build(BuildContext context) =>
      StampLabel(label: label, color: color, angle: angle);
}

/// [style] struck through and muted when [struck].
TextStyle? struckStyle(TextStyle? style, bool struck, Color muted) => struck
    ? style?.copyWith(decoration: TextDecoration.lineThrough, color: muted)
    : style;

/// A scheduled task or suggested rest uses a paper ticket. Other events use
/// an ink ticket.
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

  // Accepted rest suggestions use a stable ID independent of the title.
  static final _restId = RegExp(r'^sela-\d{4}-\d{2}-\d{2}-rest-\d+$');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final text = Theme.of(context).textTheme;
    final isTask = item.type == ItemType.task;
    final struck = isTask && item.done;
    final paper = isTask || _restId.hasMatch(item.id);
    final fill = paper ? (struck ? t.surfaceAlt : t.surface) : t.ink;
    final on = paper ? (struck ? t.inkMuted : t.ink) : t.surface;
    final meta = [
      Fmt.timeRange(range.start, range.end),
      if (item.location case final loc? when loc.isNotEmpty) loc,
    ].join(' · ');
    return Ticket(
      key: ValueKey('item-${item.id}'),
      fill: fill,
      tearColor: on.withValues(alpha: 0.45),
      onTap: onTap,
      onLongPress: onLongPress,
      stub: TicketTime(
        time: MinutesOfDay.format(range.start),
        color: on,
        struck: struck,
      ),
      body: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: struckStyle(
                    text.titleSmall?.copyWith(color: on),
                    struck,
                    t.inkMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  meta,
                  style: text.bodySmall?.copyWith(
                    color: on.withValues(alpha: 0.85),
                  ),
                ),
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

/// A free gap, "Free 13:00–15:00 · 2h": a ticket not printed yet, drawn in
/// dashes on the page. Longer gaps take more room. Tap to fill it.
class FreeSlotBlock extends StatelessWidget {
  const FreeSlotBlock({super.key, required this.range, this.onTap});

  final MinuteRange range;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final minutes = range.end - range.start;
    return Ticket(
      fill: Colors.transparent,
      outline: t.inkMuted,
      minHeight: (minutes * 0.5).clamp(56.0, 92.0),
      onTap: onTap,
      stub: Icon(Icons.add, size: 22, color: t.inkMuted),
      body: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          l10n.freeSlot(
            Fmt.timeRange(range.start, range.end),
            Fmt.duration(l10n, minutes),
          ),
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ),
    );
  }
}
