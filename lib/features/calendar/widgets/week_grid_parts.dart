import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/engines/stacked_week_layout.dart';
import '../../../domain/entities/time_types.dart';
import 'week_page.dart' show weekGutter, weekHourHeight;

/// The sticky row of weekday names and date badges (today filled brand).
class WeekHeaderRow extends StatelessWidget {
  const WeekHeaderRow({super.key, required this.dates, required this.today});

  final List<LocalDate> dates;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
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
              child: Semantics(
                button: true,
                label: [
                  Fmt.longDate(context, d),
                  if (d == today) l10n.a11yToday,
                ].join(', '),
                onTap: () => context.push(AppRoutes.day(d)),
                excludeSemantics: true,
                child: InkWell(
                  key: ValueKey('week-day-${d.toIso()}'),
                  borderRadius: BorderRadius.circular(SelaRadii.block),
                  onTap: () => context.push(AppRoutes.day(d)),
                  child: Column(
                    children: [
                      Text(
                        Fmt.weekday(context, d.weekday),
                        style: SelaType.display(
                          13,
                          color: d == today ? t.ink : t.inkMuted,
                          tracking: 0.8,
                        ),
                      ),
                      const SizedBox(height: SelaSpacing.xs),
                      Container(
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 30,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(SelaRadii.pill),
                          color: d == today ? t.brand : null,
                        ),
                        child: Text(
                          '${d.day}',
                          style: SelaType.time(
                            18,
                            color: d == today ? t.onBrand : t.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Hour labels down the left of the week grid.
class WeekHourGutter extends StatelessWidget {
  const WeekHourGutter({
    super.key,
    required this.startHour,
    required this.endHour,
    this.scale,
  });

  final int startHour;
  final int endHour;
  final StackedWeekLayout? scale;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final style = SelaType.display(11, color: t.inkMuted);
    double y(int h) => scale == null
        ? (h - startHour) * weekHourHeight
        : scale!.y(h * 60) - scale!.y(startHour * 60);
    return SizedBox(
      width: weekGutter,
      height: y(endHour),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var h = startHour; h <= endHour; h++)
            Positioned(
              top: y(h) - 7,
              right: SelaSpacing.xs,
              child: Text(MinutesOfDay.format(h * 60), style: style),
            ),
        ],
      ),
    );
  }
}
