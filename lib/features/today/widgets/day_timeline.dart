import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/engines/class_occurrence.dart';
import '../../../domain/engines/timeline_builder.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/time_types.dart';
import '../../items/providers.dart';
import '../../items/widgets/item_editor_sheet.dart';
import '../../items/widgets/item_menu.dart';
import '../../items/widgets/swipe_to_done.dart';
import '../../schedule/widgets/class_occurrence_sheet.dart';
import 'class_block.dart';
import 'timeline_blocks.dart';
import 'timeline_rail.dart';

/// Width of the time column on the left of the timeline.
const double timelineGutter = 48;

/// The vertical timeline of one day (Today; Calendar reuses it for any date).
///
/// Reads like a transit line: each class is a stretch in its course color,
/// tasks are stations, free time is dotted. Shows [entries] in order with
/// their start time on the left; a now-line when [now] falls on [date].
/// Tapping a class opens its occurrence sheet,
/// tapping a task/event opens the edit sheet, swiping a task toggles done,
/// long-pressing opens the item menu, tapping a free slot adds a task there.
class DayTimeline extends ConsumerWidget {
  const DayTimeline({
    super.key,
    required this.date,
    required this.entries,
    this.now,
  });

  final LocalDate date;
  final List<TimelineEntry> entries;
  final DateTime? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = now;
    final nowMinutes = n != null && LocalDate.fromDateTime(n) == date
        ? MinutesOfDay.fromDateTime(n)
        : null;
    final rows = <Widget>[];
    var nowPlaced = nowMinutes == null;
    for (final e in entries) {
      if (!nowPlaced && e.startMinutes > nowMinutes!) {
        rows.add(NowLine(minutes: nowMinutes));
        nowPlaced = true;
      }
      final (mark, color) = _railOf(context, e);
      rows.add(
        _Row(
          // A free slot's text already says its time.
          time: e.kind == TimelineEntryKind.freeSlot
              ? null
              : MinutesOfDay.format(e.startMinutes),
          mark: mark,
          color: color,
          child: _block(context, ref, e),
        ),
      );
    }
    if (!nowPlaced) rows.add(NowLine(minutes: nowMinutes!));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  (RailMark, Color) _railOf(BuildContext context, TimelineEntry e) {
    final t = SelaTokens.of(context);
    switch (e.kind) {
      case TimelineEntryKind.classOccurrence:
        final o = e.occurrence!;
        final gone =
            o.status == OccurrenceStatus.cancelled ||
            o.status == OccurrenceStatus.movedAway;
        return (
          gone ? RailMark.hollowBar : RailMark.bar,
          CoursePalette.colorAt(o.course.colorIndex),
        );
      case TimelineEntryKind.event:
        return (RailMark.bar, t.brand);
      case TimelineEntryKind.task:
        return e.item!.done
            ? (RailMark.stationDone, t.success)
            : (RailMark.station, t.ink);
      case TimelineEntryKind.freeSlot:
        return (RailMark.gap, t.inkMuted);
    }
  }

  Widget _block(BuildContext context, WidgetRef ref, TimelineEntry e) {
    switch (e.kind) {
      case TimelineEntryKind.classOccurrence:
        final o = e.occurrence!;
        return ClassBlock(
          occurrence: o,
          onTap: () => showClassOccurrenceSheet(context, o),
        );
      case TimelineEntryKind.event:
      case TimelineEntryKind.task:
        final item = e.item!;
        return SwipeToDone(
          item: item,
          child: ItemBlock(
            item: item,
            range: e.range,
            onTap: () => showItemEditor(context, item: item),
            onLongPress: () => showItemMenu(context, ref, item),
            onToggleDone: () => ref.read(itemActionsProvider).toggleDone(item),
          ),
        );
      case TimelineEntryKind.freeSlot:
        return FreeSlotBlock(
          key: ValueKey('free-${e.startMinutes}'),
          range: e.range,
          onTap: () => showItemEditor(
            context,
            type: ItemType.task,
            date: date,
            startMinutes: e.startMinutes,
            endMinutes: e.endMinutes - e.startMinutes > 60
                ? e.startMinutes + 60
                : e.endMinutes,
          ),
        );
    }
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.time,
    required this.mark,
    required this.color,
    required this.child,
  });

  final String? time;
  final RailMark mark;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final time = this.time;
    // A Stack, so the rail follows the row's height without measuring twice.
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: timelineGutter + timelineRailWidth + SelaSpacing.xs,
          ),
          child: child,
        ),
        if (time != null)
          Positioned(
            left: 0,
            top: SelaSpacing.sm,
            width: timelineGutter,
            child: Text(
              time,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: t.inkMuted),
            ),
          ),
        Positioned(
          left: timelineGutter,
          top: 0,
          bottom: 0,
          width: timelineRailWidth,
          child: TimelineRail(mark: mark, color: color),
        ),
      ],
    );
  }
}

/// The "now" indicator: current time in the gutter, a dot and a line.
class NowLine extends StatelessWidget {
  const NowLine({required this.minutes})
    : super(key: const ValueKey('nowLine'));

  final int minutes;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: '${l10n.nowLabel} ${MinutesOfDay.format(minutes)}',
      child: Padding(
        padding: const EdgeInsets.only(bottom: SelaSpacing.sm),
        child: Row(
          children: [
            SizedBox(
              width: timelineGutter,
              child: Text(
                MinutesOfDay.format(minutes),
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: t.danger, fontWeight: FontWeight.w700),
              ),
            ),
            SizedBox(
              width: timelineRailWidth,
              child: Center(
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: t.danger,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            Expanded(child: Container(height: 2, color: t.danger)),
          ],
        ),
      ),
    );
  }
}
