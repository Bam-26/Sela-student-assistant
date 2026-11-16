import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/async_states.dart';
import '../../../domain/engines/day_summary.dart';
import '../../../domain/engines/month_grid.dart';
import '../../../domain/entities/time_types.dart';
import '../../today/providers.dart';
import 'calendar_paging.dart';
import 'month_cell.dart';

/// Width of the academic-week column on the left of the month grid.
const double monthWeekGutter = 28;

/// Horizontally swipeable months. Shows the month of [focus]; reports the
/// 1st of the month swiped to through [onFocusChanged].
class MonthView extends StatefulWidget {
  const MonthView({
    super.key,
    required this.focus,
    required this.onFocusChanged,
  });

  final LocalDate focus;
  final ValueChanged<LocalDate> onFocusChanged;

  @override
  State<MonthView> createState() => _MonthViewState();
}

class _MonthViewState extends State<MonthView> {
  late final PageController _controller = PageController(
    initialPage: monthIndex(widget.focus.year, widget.focus.month),
  );

  @override
  void didUpdateWidget(MonthView old) {
    super.didUpdateWidget(old);
    if (old.focus != widget.focus) {
      goToPage(
        context,
        _controller,
        monthIndex(widget.focus.year, widget.focus.month),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageView.builder(
    key: const ValueKey('monthPager'),
    controller: _controller,
    onPageChanged: (i) {
      final (year, month) = monthOfIndex(i);
      widget.onFocusChanged(LocalDate(year, month, 1));
    },
    itemBuilder: (context, i) {
      final (year, month) = monthOfIndex(i);
      return _MonthPage(year: year, month: month);
    },
  );
}

class _MonthPage extends ConsumerWidget {
  const _MonthPage({required this.year, required this.month});

  final int year;
  final int month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sourceAsync = ref.watch(scheduleSourceProvider);
    final source = sourceAsync.value;
    final today = ref.watch(todayProvider);
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final labelStyle = SelaType.mono(10, color: t.inkMuted);
    final weekdayStyle = SelaType.display(13, color: t.inkMuted, tracking: 0.8);
    if (source == null) {
      return sourceAsync.hasError
          ? ErrorState(onRetry: () => retryScheduleSource(ref))
          : const LoadingState();
    }

    final rows = monthGrid(year, month);
    final occurrences = source.engine.occurrencesBetween(
      rows.first.first,
      rows.last.last,
    );
    final s = source.settings;
    DaySummary summary(LocalDate date) => summarizeDay(
      date: date,
      occurrences: occurrences.where((o) => o.date == date),
      items: source.items,
      windowStart: s.activeStartMinutes,
      windowEnd: s.activeWindowEnd,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SelaSpacing.sm,
        0,
        SelaSpacing.md,
        SelaSpacing.md,
      ),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: monthWeekGutter,
                child: Text(
                  l10n.calendarWeekGutter,
                  textAlign: TextAlign.center,
                  style: labelStyle,
                ),
              ),
              for (var d = 1; d <= 7; d++)
                Expanded(
                  child: Text(
                    Fmt.weekday(context, d),
                    textAlign: TextAlign.center,
                    style: weekdayStyle,
                  ),
                ),
            ],
          ),
          const SizedBox(height: SelaSpacing.sm),
          for (final row in rows)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: monthWeekGutter,
                    child: Center(
                      child: Text(
                        '${source.academicWeekOf(row.first) ?? ''}',
                        style: labelStyle,
                      ),
                    ),
                  ),
                  for (final date in row)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: MonthCell(
                          date: date,
                          summary: summary(date),
                          inMonth: date.month == month,
                          isToday: date == today,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
