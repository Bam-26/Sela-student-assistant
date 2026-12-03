import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/async_states.dart';
import '../../../domain/engines/stacked_week_layout.dart';
import '../../../domain/engines/timeline_builder.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/time_types.dart';
import '../../items/widgets/item_editor_sheet.dart';
import '../../items/widgets/item_menu.dart';
import '../../items/widgets/work_session_sheet.dart';
import '../../schedule/widgets/class_occurrence_sheet.dart';
import '../../today/providers.dart';
import 'week_block.dart';
import 'week_grid_parts.dart';
import 'week_now_line.dart';

/// Width of the hour labels column (DESIGN: 44 px).
const double weekGutter = 44;

/// Height of one hour in the week grid.
const double weekHourHeight = 56;

/// Minutes a tap on an empty spot snaps to (DESIGN: 15-min grid).
const int weekSnapMinutes = 15;

/// One week: a sticky header with the day badges, then a vertically
/// scrolling time grid with the blocks of each day in [weekdays].
class WeekPage extends ConsumerWidget {
  const WeekPage({super.key, required this.monday, required this.weekdays});

  final LocalDate monday;

  /// ISO weekdays to show as columns.
  final List<int> weekdays;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sourceAsync = ref.watch(scheduleSourceProvider);
    final source = sourceAsync.value;
    // The date only: just today's column follows the minute (now-line).
    final today = ref.watch(todayProvider);
    final dates = [for (final d in weekdays) monday.addDays(d - 1)];
    if (source == null) {
      return sourceAsync.hasError
          ? ErrorState(onRetry: () => retryScheduleSource(ref))
          : const LoadingState();
    }

    final entries = {for (final date in dates) date: source.entriesOn(date)};
    // Active hours, stretched to fit anything scheduled outside them.
    var first = source.settings.activeStartMinutes;
    var last = source.settings.activeWindowEnd;
    for (final list in entries.values) {
      for (final e in list) {
        first = math.min(first, e.startMinutes);
        last = math.max(last, e.endMinutes);
      }
    }
    final startHour = (first ~/ 60).clamp(0, 23);
    final endHour = ((last + 59) ~/ 60).clamp(startHour + 1, 24);
    final scale = StackedWeekLayout([
      for (final date in dates) [for (final e in entries[date]!) e.range],
    ], minimumHeight: MediaQuery.textScalerOf(context).scale(68));
    final height = scale.y(endHour * 60) - scale.y(startHour * 60);

    return Column(
      children: [
        WeekHeaderRow(dates: dates, today: today),
        Expanded(
          child: SingleChildScrollView(
            key: PageStorageKey('week-scroll-${monday.toIso()}'),
            padding: const EdgeInsets.only(
              top: SelaSpacing.sm,
              bottom: SelaSpacing.lg,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WeekHourGutter(
                      startHour: startHour,
                      endHour: endHour,
                      scale: scale,
                    ),
                    for (final date in dates)
                      Expanded(
                        child: SizedBox(
                          height: height,
                          child: _DayColumn(
                            date: date,
                            scale: scale,
                            groups: scale.stacks[dates.indexOf(date)],
                            entries: entries[date]!,
                            startMinutes: startHour * 60,
                            isToday: date == today,
                          ),
                        ),
                      ),
                  ],
                ),
                // Drawn over the blocks; taps go through to the grid.
                if (dates.contains(today))
                  Positioned.fill(
                    child: IgnorePointer(
                      child: WeekNowLine(
                        scale: scale,
                        startMinutes: startHour * 60,
                        height: height,
                        todayIndex: dates.indexOf(today),
                        columns: dates.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DayColumn extends ConsumerWidget {
  const _DayColumn({
    required this.date,
    required this.entries,
    required this.startMinutes,
    required this.isToday,
    required this.scale,
    required this.groups,
  });

  final LocalDate date;
  final List<TimelineEntry> entries;
  final int startMinutes;
  final bool isToday;
  final StackedWeekLayout scale;
  final List<WeekStack> groups;

  double _y(int minutes) => scale.y(minutes) - scale.y(startMinutes);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, box) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Semantics(
              button: true,
              label: '${l10n.actionAdd}, ${Fmt.longDate(context, date)}',
              onTap: () => _addAt(context, 0),
              excludeSemantics: true,
              child: GestureDetector(
                key: ValueKey('week-empty-${date.toIso()}'),
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => _addAt(context, d.localPosition.dy),
                // The grid is drawn over the column's paper.
                child: CustomPaint(
                  foregroundPainter: WeekGridPainter(
                    line: t.line,
                    hourHeight: weekHourHeight,
                    positions: [
                      for (var m = startMinutes; m <= 1440; m += 30) _y(m),
                    ],
                  ),
                  child: ColoredBox(
                    color: isToday
                        ? t.brandSoft.withValues(alpha: 0.25)
                        : t.surface.withValues(alpha: 0.4),
                  ),
                ),
              ),
            ),
          ),
          for (final group in groups)
            for (var j = 0; j < group.indices.length; j++)
              _positioned(
                context,
                ref,
                entries[group.indices[j]],
                group,
                j,
                box.maxWidth,
              ),
        ],
      ),
    );
  }

  Widget _positioned(
    BuildContext context,
    WidgetRef ref,
    TimelineEntry e,
    WeekStack group,
    int index,
    double width,
  ) {
    final cardHeight = (_y(group.end) - _y(group.start)) / group.indices.length;
    final o = e.occurrence;
    final item = e.item;
    final label = o?.course.code ?? '${item?.id}-${e.session?.id}';
    return Positioned(
      key: ValueKey(
        'week-block-$label-${date.toIso()}-${e.startMinutes}-${o?.status.name}',
      ),
      top: _y(group.start) + index * cardHeight + 2,
      height: cardHeight - 4,
      left: 3,
      width: width - 6,
      child: WeekBlock(
        entry: e,
        onTap: o != null
            ? () => showClassOccurrenceSheet(context, o)
            : e.session != null && item != null
            ? () =>
                  showWorkSessionEditor(context, task: item, session: e.session)
            : () => showItemEditor(context, item: item),
        onLongPress: item == null
            ? null
            : () => showItemMenu(context, ref, item),
      ),
    );
  }

  /// Opens the add sheet as a task at the tapped time (snapped, 1 h).
  void _addAt(BuildContext context, double dy) {
    final raw = scale.minuteAt(dy + scale.y(startMinutes));
    final start = (raw ~/ weekSnapMinutes * weekSnapMinutes).clamp(
      0,
      MinutesOfDay.perDay - weekSnapMinutes,
    );
    showItemEditor(
      context,
      type: ItemType.task,
      date: date,
      startMinutes: start,
      endMinutes: math.min(start + 60, MinutesOfDay.perDay),
    );
  }
}
