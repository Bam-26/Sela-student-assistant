import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/engines/class_occurrence.dart';
import '../../../domain/engines/timeline_builder.dart';
import '../../../domain/entities/item.dart';

/// A compact block in the week grid: tint fill, 4 px bar in the course (or
/// type) color, a bold label and the time. Text clips when the block is short.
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
    final text = Theme.of(context).textTheme;
    final e = entry;
    final o = e.occurrence;
    final item = e.item;
    final color = switch (e.kind) {
      TimelineEntryKind.classOccurrence => CoursePalette.colorAt(
        o!.course.colorIndex,
      ),
      TimelineEntryKind.event => t.brand,
      _ => t.sunny,
    };
    final struck =
        (o != null &&
            (o.status == OccurrenceStatus.cancelled ||
                o.status == OccurrenceStatus.movedAway)) ||
        (item != null && item.type == ItemType.task && item.done);
    final label = o != null ? o.course.code : item?.title ?? '';
    final detail = [
      Fmt.timeRange(e.startMinutes, e.endMinutes),
      ?o?.venue,
    ].join(' · ');
    final decoration = struck ? TextDecoration.lineThrough : null;
    // Strike-through and fading are silent, so the status is spoken too.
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
      child: Opacity(
        opacity: struck ? 0.55 : 1,
        child: Material(
          color: CoursePalette.tint(color, background: t.surface),
          borderRadius: BorderRadius.circular(10),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 4, color: color),
                Expanded(
                  child: ClipRect(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(4, 3, 2, 2),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: label,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                decoration: decoration,
                              ),
                            ),
                            TextSpan(
                              text: '\n$detail',
                              style: TextStyle(
                                color: t.inkMuted,
                                decoration: decoration,
                              ),
                            ),
                          ],
                        ),
                        overflow: TextOverflow.fade,
                        softWrap: true,
                        style: text.labelSmall?.copyWith(color: t.ink),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Faint grid behind a day column: hour lines plus very faint 15-min lines.
class WeekGridPainter extends CustomPainter {
  WeekGridPainter({required this.line, required this.hourHeight});

  final Color line;
  final double hourHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final hour = Paint()
      ..color = line
      ..strokeWidth = 1;
    final quarter = Paint()
      ..color = line.withValues(alpha: 0.35)
      ..strokeWidth = 0.5;
    final step = hourHeight / 4;
    for (var i = 0; i * step <= size.height; i++) {
      final y = i * step;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        i % 4 == 0 ? hour : quarter,
      );
    }
    canvas.drawLine(Offset.zero, Offset(0, size.height), hour);
  }

  @override
  bool shouldRepaint(WeekGridPainter old) =>
      old.line != line || old.hourHeight != hourHeight;
}
