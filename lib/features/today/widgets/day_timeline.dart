import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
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

/// Width of the time column on the left of the timeline.
const double timelineGutter = 52;

/// The vertical timeline of one day (Today; Calendar reuses it for any date).
///
/// Shows [entries] in order with their start time on the left; a now-line
/// when [now] falls on [date]. Tapping a class opens its occurrence sheet,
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
      rows.add(
        _Row(
          time: MinutesOfDay.format(e.startMinutes),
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
  const _Row({required this.time, required this.child});

  final String time;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: SelaSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: timelineGutter,
            child: Padding(
              padding: const EdgeInsets.only(top: SelaSpacing.sm),
              child: Text(
                time,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: t.inkMuted),
              ),
            ),
          ),
          Expanded(child: child),
        ],
      ),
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
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: t.danger,
                shape: BoxShape.circle,
              ),
            ),
            Expanded(child: Container(height: 2, color: t.danger)),
          ],
        ),
      ),
    );
  }
}
