import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/router.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/engines/day_summary.dart';
import '../../../domain/entities/time_types.dart';

/// One rounded day in the month grid: day number, up to 3 dots + "+n",
/// a deadline marker, a heat tint by busy-ness and a ring for today.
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
    final text = Theme.of(context).textTheme;
    final heat = Color.lerp(
      t.surfaceAlt,
      t.brandSoft,
      summary.busyness.clamp(0.0, 1.0),
    )!;
    final radius = BorderRadius.circular(SelaRadii.block);
    void open() => context.push(AppRoutes.day(date));
    // One spoken label instead of a bare "24" plus dots.
    final label = [
      Fmt.longDate(context, date),
      if (isToday) l10n.a11yToday,
      if (summary.hasDeadline) l10n.calendarDeadline,
      l10n.a11yDayItems(summary.markers.length),
    ].join(', ');
    return Semantics(
      button: true,
      label: label,
      onTap: open,
      excludeSemantics: true,
      child: Opacity(
        opacity: inMonth ? 1 : 0.4,
        child: Material(
          color: inMonth ? heat : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: isToday
                ? BorderSide(color: t.brand, width: 2)
                : BorderSide.none,
          ),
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
                    style: text.labelLarge?.copyWith(
                      color: isToday ? t.brand : (inMonth ? t.ink : t.inkMuted),
                      fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
                if (summary.hasDeadline)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      key: ValueKey('deadline-${date.toIso()}'),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: t.danger,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                Align(
                  alignment: const Alignment(0, 0.65),
                  child: _Dots(summary: summary),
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
  const _Dots({required this.summary});

  final DaySummary summary;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    Color colorOf(DayMarker m) => switch (m.kind) {
      DayMarkerKind.course => CoursePalette.colorAt(m.colorIndex ?? 0),
      DayMarkerKind.event => t.brand,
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
              decoration: BoxDecoration(
                color: colorOf(m),
                shape: BoxShape.circle,
              ),
            ),
          if (summary.overflow > 0)
            Padding(
              padding: const EdgeInsets.only(left: 1),
              child: Text(
                l10n.calendarMoreDots(summary.overflow),
                style: TextStyle(
                  fontSize: 9,
                  height: 1,
                  color: t.inkMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
