import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/async_states.dart';
import '../../../domain/engines/overlap_layout.dart';
import '../../../domain/engines/timeline_builder.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/time_types.dart';
import '../../items/widgets/item_editor_sheet.dart';
import '../../items/widgets/item_menu.dart';
import '../../schedule/widgets/class_occurrence_sheet.dart';
import '../../today/providers.dart';
import 'week_block.dart';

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
    final now = ref.watch(nowProvider);
    final today = LocalDate.fromDateTime(now);
    final dates = [for (final d in weekdays) monday.addDays(d - 1)];
    if (source == null) {
      return sourceAsync.hasError ? const ErrorState() : const LoadingState();
    }

    final entries = {
      for (final date in dates)
        date: scheduledEntries(
          date: date,
          occurrences: source.engine.occurrencesOn(date),
          items: source.items,
        ),
    };
    // Active hours, stretched to fit anything scheduled outside them.
    var first = source.settings.activeStartMinutes;
    var last = source.settings.activeEndMinutes;
    for (final list in entries.values) {
      for (final e in list) {
        first = math.min(first, e.startMinutes);
        last = math.max(last, e.endMinutes);
      }
    }
    final startHour = (first ~/ 60).clamp(0, 23);
    final endHour = ((last + 59) ~/ 60).clamp(startHour + 1, 24);
    final height = (endHour - startHour) * weekHourHeight;

    return Column(
      children: [
        _HeaderRow(dates: dates, today: today),
        Expanded(
          child: SingleChildScrollView(
            key: PageStorageKey('week-scroll-${monday.toIso()}'),
            padding: const EdgeInsets.only(
              top: SelaSpacing.sm,
              bottom: SelaSpacing.lg,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HourGutter(startHour: startHour, endHour: endHour),
                for (final date in dates)
                  Expanded(
                    child: SizedBox(
                      height: height,
                      child: _DayColumn(
                        date: date,
                        entries: entries[date]!,
                        startMinutes: startHour * 60,
                        isToday: date == today,
                        nowMinutes: date == today
                            ? MinutesOfDay.fromDateTime(now)
                            : null,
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

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.dates, required this.today});

  final List<LocalDate> dates;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.only(bottom: SelaSpacing.sm),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.line)),
      ),
      child: Row(
        children: [
          const SizedBox(width: weekGutter),
          for (final d in dates)
            Expanded(
              child: InkWell(
                key: ValueKey('week-day-${d.toIso()}'),
                borderRadius: BorderRadius.circular(SelaRadii.block),
                onTap: () => context.push(AppRoutes.day(d)),
                child: Column(
                  children: [
                    Text(
                      Fmt.weekday(context, d.weekday),
                      style: text.labelSmall?.copyWith(
                        color: d == today ? t.brand : t.inkMuted,
                      ),
                    ),
                    const SizedBox(height: SelaSpacing.xs),
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: d == today ? t.brand : null,
                      ),
                      child: Text(
                        '${d.day}',
                        style: text.labelLarge?.copyWith(
                          color: d == today ? Colors.white : t.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HourGutter extends StatelessWidget {
  const _HourGutter({required this.startHour, required this.endHour});

  final int startHour;
  final int endHour;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final style = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: t.inkMuted);
    return SizedBox(
      width: weekGutter,
      height: (endHour - startHour) * weekHourHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var h = startHour; h <= endHour; h++)
            Positioned(
              top: (h - startHour) * weekHourHeight - 7,
              right: SelaSpacing.sm,
              child: Text(MinutesOfDay.format(h * 60), style: style),
            ),
        ],
      ),
    );
  }
}

class _DayColumn extends ConsumerWidget {
  const _DayColumn({
    required this.date,
    required this.entries,
    required this.startMinutes,
    required this.isToday,
    this.nowMinutes,
  });

  final LocalDate date;
  final List<TimelineEntry> entries;
  final int startMinutes;
  final bool isToday;
  final int? nowMinutes;

  double _y(int minutes) => (minutes - startMinutes) / 60 * weekHourHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final slots = packColumns([for (final e in entries) e.range]);
    final now = nowMinutes;
    return LayoutBuilder(
      builder: (context, box) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: GestureDetector(
              key: ValueKey('week-empty-${date.toIso()}'),
              behavior: HitTestBehavior.opaque,
              onTapUp: (d) => _addAt(context, d.localPosition.dy),
              child: CustomPaint(
                painter: WeekGridPainter(
                  line: t.line,
                  hourHeight: weekHourHeight,
                ),
                child: isToday
                    ? ColoredBox(color: t.brandSoft.withValues(alpha: 0.4))
                    : const SizedBox.expand(),
              ),
            ),
          ),
          for (var i = 0; i < entries.length; i++)
            _positioned(context, ref, entries[i], slots[i], box.maxWidth),
          if (now != null && now >= startMinutes && _y(now) <= box.maxHeight)
            Positioned(
              top: _y(now) - 4,
              left: -4,
              right: 0,
              child: Semantics(
                label: '${l10n.nowLabel} ${MinutesOfDay.format(now)}',
                child: Row(
                  key: const ValueKey('weekNowLine'),
                  children: [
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
            ),
        ],
      ),
    );
  }

  Widget _positioned(
    BuildContext context,
    WidgetRef ref,
    TimelineEntry e,
    OverlapSlot slot,
    double width,
  ) {
    final colWidth = width / slot.columns;
    final minutes = math.max(e.durationMinutes, weekSnapMinutes);
    final o = e.occurrence;
    final item = e.item;
    final label = o?.course.code ?? item?.id ?? '';
    return Positioned(
      key: ValueKey(
        'week-block-$label-${date.toIso()}-${e.startMinutes}-${o?.status.name}',
      ),
      top: _y(e.startMinutes) + 1,
      height: minutes / 60 * weekHourHeight - 2,
      left: colWidth * slot.column + 1,
      width: colWidth - 2,
      child: WeekBlock(
        entry: e,
        onTap: o != null
            ? () => showClassOccurrenceSheet(context, o)
            : () => showItemEditor(context, item: item),
        onLongPress: item == null
            ? null
            : () => showItemMenu(context, ref, item),
      ),
    );
  }

  /// Opens the add sheet as a task at the tapped time (snapped, 1 h).
  void _addAt(BuildContext context, double dy) {
    final raw = startMinutes + (dy / weekHourHeight * 60).floor();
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
