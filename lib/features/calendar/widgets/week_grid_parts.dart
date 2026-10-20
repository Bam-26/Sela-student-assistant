import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/router.dart';
import '../../../core/theme/tokens.dart';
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
    final text = Theme.of(context).textTheme;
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
  });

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
