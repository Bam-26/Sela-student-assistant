import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/engines/class_occurrence.dart';
import '../../../domain/engines/timeline_builder.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/time_types.dart';

/// A compact block in the week grid, printed solid in the course (or type)
/// color with the code and time. A changed class gets a red edge; one that
/// no longer happens here turns white and is struck through. Text clips when
/// the block is short.
class WeekBlock extends StatelessWidget {
  const WeekBlock({
    super.key,
    required this.entry,
    this.onTap,
    this.onLongPress,
  });

  final TimelineEntry entry;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final e = entry;
    final o = e.occurrence;
    final item = e.item;
    final color = switch (e.kind) {
      TimelineEntryKind.classOccurrence => CoursePalette.colorAt(
        o!.course.colorIndex,
      ),
      // Navy in light, near-white in dark: apart from tasks either way.
      TimelineEntryKind.event => t.ink,
      _ => t.sunny,
    };
    final struck =
        (o != null &&
            (o.status == OccurrenceStatus.cancelled ||
                o.status == OccurrenceStatus.movedAway)) ||
        (item != null &&
            item.type == ItemType.task &&
            (item.done || e.session?.done == true));
    final changed = o != null && o.status != OccurrenceStatus.normal;
    final fill = struck ? t.surface : color;
    final on = struck ? t.inkMuted : CoursePalette.onColor(fill);
    final label = o != null ? o.course.code : item?.title ?? '';
    final detail = [
      Fmt.timeRange(e.startMinutes, e.endMinutes),
      ?o?.venue,
    ].join(' · ');
    final decoration = struck ? TextDecoration.lineThrough : null;
    // Strike-through and color are silent, so the status is spoken too.
    final l10n = AppLocalizations.of(context);
    final status = switch (o?.status) {
      OccurrenceStatus.cancelled => l10n.badgeCancelled,
      OccurrenceStatus.movedAway ||
      OccurrenceStatus.movedHere => l10n.badgeMoved,
      OccurrenceStatus.venueChanged => l10n.badgeRoomChanged,
      OccurrenceStatus.extra => l10n.badgeReplacement,
      OccurrenceStatus.normal => null,
      null => item != null && item.done ? l10n.a11yDone : null,
    };
    return Semantics(
      button: onTap != null,
      label: [
        if (o != null) '${o.course.code} ${o.course.title}' else label,
        detail,
        ?status,
      ].join(', '),
      onTap: onTap,
      onLongPress: onLongPress,
      excludeSemantics: true,
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SelaRadii.pill),
          side: changed
              ? BorderSide(color: t.danger, width: 2)
              : (struck ? BorderSide(color: t.line) : BorderSide.none),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: SizedBox.expand(
            child: ClipRect(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 3, 2, 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: SelaType.display(
                          13,
                          color: on,
                          tracking: 0.2,
                          height: 1.1,
                        ).copyWith(decoration: decoration),
                      ),
                    ),
                    Text(
                      MinutesOfDay.format(e.startMinutes),
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: SelaType.mono(
                        10,
                        color: on,
                      ).copyWith(decoration: decoration),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Faint grid behind a day column: hour lines plus very faint 15-min lines.
class WeekGridPainter extends CustomPainter {
  WeekGridPainter({
    required this.line,
    required this.hourHeight,
    this.positions,
  });

  final Color line;
  final double hourHeight;
  final List<double>? positions;

  @override
  void paint(Canvas canvas, Size size) {
    final hour = Paint()
      ..color = line
      ..strokeWidth = 1;
    final quarter = Paint()
      ..color = line.withValues(alpha: 0.35)
      ..strokeWidth = 0.5;
    final step = hourHeight / 4;
    for (
      var i = 0;
      positions != null ? i < positions!.length : i * step <= size.height;
      i++
    ) {
      final y = positions != null ? positions![i] : i * step;
      if (y > size.height) break;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        i % (positions != null ? 2 : 4) == 0 ? hour : quarter,
      );
    }
    canvas.drawLine(Offset.zero, Offset(0, size.height), hour);
  }

  @override
  bool shouldRepaint(WeekGridPainter old) =>
      old.line != line ||
      old.hourHeight != hourHeight ||
      old.positions != positions;
}
