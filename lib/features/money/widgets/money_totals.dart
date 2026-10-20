import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/engines/money_summary.dart';

/// Today / this week / this month as three playful stat cards.
class MoneyTotalsRow extends StatelessWidget {
  const MoneyTotalsRow({
    super.key,
    required this.totals,
    required this.currency,
  });

  final MoneyTotals totals;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final cards = [
      (
        'today',
        l10n.moneyToday,
        totals.today,
        t.sunny,
        Icons.wb_sunny_outlined,
      ),
      (
        'week',
        l10n.moneyWeek,
        totals.week,
        CoursePalette.colorAt(3),
        Icons.view_week_outlined,
      ),
      (
        'month',
        l10n.moneyMonth,
        totals.month,
        t.brand,
        Icons.calendar_month_outlined,
      ),
    ];
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (key, label, amount, color, icon))
              in cards.indexed) ...[
            if (i > 0) const SizedBox(width: SelaSpacing.sm),
            Expanded(
              child: _StatCard(
                key: ValueKey('moneyTotal-$key'),
                label: label,
                amount: Fmt.money(context, amount, currency),
                color: color,
                icon: icon,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    super.key,
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  final String label;
  final String amount;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: '$label $amount',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: CoursePalette.tint(color, background: t.surface),
          borderRadius: BorderRadius.circular(SelaRadii.card),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(SelaSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(
                    icon,
                    size: 16,
                    color: CoursePalette.onColor(color),
                  ),
                ),
              ),
              const SizedBox(height: SelaSpacing.sm),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.labelMedium?.copyWith(color: t.inkMuted),
              ),
              const SizedBox(height: SelaSpacing.xs),
              const Spacer(),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  amount,
                  maxLines: 1,
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: t.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
