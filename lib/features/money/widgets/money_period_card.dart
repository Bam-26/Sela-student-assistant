import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/stempel.dart';
import '../../../domain/engines/money_summary.dart';
import '../../../domain/entities/app_settings.dart';
import '../../../domain/entities/expense.dart';
import '../../input/widgets/chip_editors.dart' show categoryLabel;

class MoneyPeriodCard extends StatelessWidget {
  const MoneyPeriodCard({
    super.key,
    required this.history,
    required this.period,
    required this.currency,
    required this.onPrevious,
    required this.onNext,
    this.onCategoryTap,
  });

  final MoneyHistory history;
  final MoneyPeriod period;
  final String currency;
  final VoidCallback onPrevious, onNext;

  /// Tapping a category row opens that category's expenses for this month.
  final ValueChanged<ExpenseCategory>? onCategoryTap;

  @override
  Widget build(BuildContext context) {
    const categoryInset = EdgeInsets.symmetric(horizontal: SelaSpacing.md);
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final start = history.start.toDateTime();
    final end = history.last.toDateTime();
    final heading = switch (period) {
      MoneyPeriod.month => DateFormat.yMMMM(locale).format(start),
      MoneyPeriod.week =>
        '${(start.year == end.year ? DateFormat.MMMd(locale) : DateFormat.yMMMd(locale)).format(start)}'
            ' – ${DateFormat.yMMMd(locale).format(end)}',
    };

    return Material(
      color: t.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: t.line),
        borderRadius: BorderRadius.circular(3),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ColoredBox(
            color: t.chrome,
            child: Row(
              children: [
                IconButton(
                  key: const ValueKey('moneyPreviousPeriod'),
                  tooltip: l10n.moneyPreviousPeriod,
                  onPressed: onPrevious,
                  icon: Icon(Icons.chevron_left, color: t.onChrome),
                ),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      heading,
                      key: const ValueKey('moneyPeriodLabel'),
                      textAlign: TextAlign.center,
                      style: SelaType.display(21, color: t.onChrome),
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('moneyNextPeriod'),
                  tooltip: l10n.moneyNextPeriod,
                  onPressed: onNext,
                  icon: Icon(Icons.chevron_right, color: t.onChrome),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(SelaSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _PeriodTotal(
                    label: l10n.moneySpent,
                    amount: Fmt.money(context, history.spent, currency),
                    amountKey: const ValueKey('moneyPeriodSpent'),
                    color: t.ink,
                  ),
                ),
                const SizedBox(width: SelaSpacing.sm),
                Expanded(
                  child: _PeriodTotal(
                    label: l10n.typeIncome,
                    amount: Fmt.money(context, history.income, currency),
                    amountKey: const ValueKey('moneyPeriodIncome'),
                    color: t.success,
                  ),
                ),
              ],
            ),
          ),
          if (period == MoneyPeriod.month) ...[
            const DashedLine(),
            ExpansionTile(
              key: ValueKey(('moneyPeriodCategories', history.start)),
              dense: true,
              title: Text(l10n.moneyHistoryCategory),
              shape: const Border(),
              collapsedShape: const Border(),
              tilePadding: categoryInset,
              childrenPadding: categoryInset.copyWith(bottom: SelaSpacing.md),
              expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (history.categories.isEmpty)
                  Text(l10n.moneyNoCategory)
                else
                  for (final category in history.categories)
                    InkWell(
                      key: ValueKey('periodCategory-${category.category.name}'),
                      onTap: onCategoryTap == null
                          ? null
                          : () => onCategoryTap!(category.category),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                categoryLabel(l10n, category.category),
                              ),
                            ),
                            const SizedBox(width: SelaSpacing.sm),
                            Expanded(
                              child: Text(
                                Fmt.money(
                                  context,
                                  category.amountMinor,
                                  currency,
                                ),
                                textAlign: TextAlign.end,
                                style: SelaType.mono(13, color: t.ink),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PeriodTotal extends StatelessWidget {
  const _PeriodTotal({
    required this.label,
    required this.amount,
    required this.amountKey,
    required this.color,
  });

  final String label, amount;
  final Key amountKey;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return Column(
      children: [
        Text(label, style: SelaType.display(16, color: t.inkMuted)),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            amount,
            key: amountKey,
            style: SelaType.mono(16, color: color, weight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}
