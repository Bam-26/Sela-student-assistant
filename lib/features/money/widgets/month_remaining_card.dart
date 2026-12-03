import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/stempel.dart';
import '../../../domain/engines/money_summary.dart';
import '../../../domain/engines/month_remaining.dart';
import '../../../domain/entities/expense.dart';
import 'category_bars.dart';
import 'remaining_bar.dart';

/// This month's income left after spending, as a bar that shrinks to the
/// left, followed by the month's spending per category.
class MonthRemainingCard extends StatelessWidget {
  const MonthRemainingCard({
    super.key,
    required this.remaining,
    required this.categories,
    required this.currency,
    this.onCategoryTap,
  });

  final MonthRemaining remaining;
  final List<CategoryTotal> categories;
  final String currency;
  final ValueChanged<ExpenseCategory>? onCategoryTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final level = remaining.level;
    final color = switch (level) {
      RemainingLevel.noIncome || RemainingLevel.healthy => t.ink,
      RemainingLevel.low => t.warning,
      RemainingLevel.critical || RemainingLevel.over => t.danger,
    };
    final over = level == RemainingLevel.over;
    final label = over ? l10n.moneyOverBudget : l10n.moneyRemaining;
    final amount = Fmt.money(context, remaining.left.abs(), currency);
    final shown = over ? '−$amount' : amount;
    final message = switch (level) {
      RemainingLevel.noIncome => l10n.moneyRemainingNoIncome,
      RemainingLevel.healthy => null,
      RemainingLevel.low => l10n.moneyRemainingLow,
      RemainingLevel.critical => l10n.moneyRemainingCritical,
      RemainingLevel.over => l10n.moneyRemainingOver(amount),
    };
    return Material(
      color: t.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: t.line),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          SelaSpacing.lg,
          SelaSpacing.lg,
          SelaSpacing.lg,
          SelaSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              key: const ValueKey('moneyRemaining'),
              container: true,
              label: level == RemainingLevel.noIncome
                  ? label
                  : '$label $shown, ${remaining.percent}%',
              excludeSemantics: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: SelaType.display(
                        14,
                        color: t.inkMuted,
                        weight: FontWeight.w600,
                        tracking: 0.8,
                      ),
                    ),
                  ),
                  if (level != RemainingLevel.noIncome) ...[
                    const SizedBox(width: SelaSpacing.sm),
                    Text(
                      shown,
                      key: const ValueKey('moneyRemainingAmount'),
                      style: SelaType.mono(
                        20,
                        color: color,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (level != RemainingLevel.noIncome) ...[
              const SizedBox(height: SelaSpacing.sm),
              RemainingBar(
                fraction: remaining.fraction,
                percent: remaining.percent,
                color: color,
                track: over ? t.danger.withValues(alpha: 0.18) : t.surfaceAlt,
              ),
            ],
            if (message != null)
              Padding(
                padding: const EdgeInsets.only(top: SelaSpacing.sm),
                child: Text(
                  message,
                  key: const ValueKey('moneyRemainingMessage'),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: level == RemainingLevel.noIncome
                        ? FontWeight.w400
                        : FontWeight.w600,
                    color: level == RemainingLevel.noIncome
                        ? t.inkMuted
                        : color,
                  ),
                ),
              ),
            const SizedBox(height: SelaSpacing.md),
            const DashedLine(),
            ExpansionTile(
              key: const ValueKey('moneyCurrentCategories'),
              title: Text(l10n.moneyByCategory),
              tilePadding: EdgeInsets.zero,
              shape: const Border(),
              collapsedShape: const Border(),
              children: [
                CategoryBars(
                  categories: categories,
                  currency: currency,
                  onTap: onCategoryTap,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
