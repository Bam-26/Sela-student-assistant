import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/router.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/engines/day_summary.dart';
import '../../../domain/entities/time_types.dart';

/// One day in the month grid: day number, up to 3 square marks + "+n",
/// a deadline corner, a heat tint by busy-ness; today is printed solid.
/// Days outside the month are muted. Tapping opens the Day page.
class MonthCell extends StatelessWidget {
  const MonthCell({
    super.key,
    required this.date,
    required this.summary,
    required this.inMonth,
    required this.isToday,
  });

  final LocalDate date;
  final DaySummary summary;
  final bool inMonth;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final heat = Color.lerp(
      t.surface,
      t.brandSoft,
      summary.busyness.clamp(0.0, 1.0),
    )!;
    void open() => context.push(AppRoutes.day(date));
    // One spoken label instead of a bare "24" plus dots.
    final label = [
      Fmt.longDate(context, date),
      if (isToday) l10n.a11yToday,
      if (summary.hasDeadline) l10n.calendarDeadline,
      l10n.a11yDayItems(summary.markers.length),
    ].join(', ');
    final fill = isToday ? t.brand : (inMonth ? heat : Colors.transparent);
    return Semantics(
      button: true,
      label: label,
      onTap: open,
      excludeSemantics: true,
      child: Opacity(
        opacity: inMonth ? 1 : 0.4,
        child: Material(
          color: fill,
          borderRadius: BorderRadius.circular(6),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('month-day-${date.toIso()}'),
            onTap: open,
            child: Stack(
              children: [
                Align(
                  alignment: const Alignment(0, -0.55),
                  child: Text(
                    '${date.day}',
                    style: SelaType.time(
                      16,
                      color: isToday
                          ? t.onBrand
                          : (inMonth ? t.ink : t.inkMuted),
                    ),
                  ),
                ),
                if (summary.hasDeadline)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      key: ValueKey('deadline-${date.toIso()}'),
                      width: 8,
                      height: 8,
                      // Red would vanish on today's solid fill.
                      color: isToday ? t.onBrand : t.danger,
                    ),
                  ),
                Align(
                  alignment: const Alignment(0, 0.65),
                  child: _Dots(summary: summary, onToday: isToday),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.summary, required this.onToday});

  final DaySummary summary;
  final bool onToday;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    Color colorOf(DayMarker m) => switch (m.kind) {
      DayMarkerKind.course => CoursePalette.colorAt(m.colorIndex ?? 0),
      // Today is navy (light) or yellow (dark): these would vanish on it.
      DayMarkerKind.event || DayMarkerKind.task when onToday => t.onBrand,
      DayMarkerKind.event => t.ink,
      DayMarkerKind.task => t.sunny,
    };
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final m in summary.dots)
            Container(
              width: 6,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              color: colorOf(m),
            ),
          if (summary.overflow > 0)
            Padding(
              padding: const EdgeInsets.only(left: 1),
              child: Text(
                l10n.calendarMoreDots(summary.overflow),
                style: SelaType.mono(
                  9,
                  color: onToday ? t.onBrand : t.inkMuted,
                  weight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
