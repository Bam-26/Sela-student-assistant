import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/stempel.dart';
import '../../../domain/engines/money_summary.dart';

/// The top of the receipt: today's total printed big, then this week and
/// this month as receipt lines.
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
    String money(int minor) => Fmt.money(context, minor, currency);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Total(
          key: const ValueKey('moneyTotal-today'),
          label: l10n.moneyToday,
          amount: money(totals.today),
          big: true,
        ),
        const SizedBox(height: SelaSpacing.md),
        const DashedLine(),
        const SizedBox(height: SelaSpacing.sm),
        _Total(
          key: const ValueKey('moneyTotal-week'),
          label: l10n.moneyWeek,
          amount: money(totals.week),
        ),
        _Total(
          key: const ValueKey('moneyTotal-month'),
          label: l10n.moneyMonth,
          amount: money(totals.month),
        ),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({
    super.key,
    required this.label,
    required this.amount,
    this.big = false,
  });

  final String label;
  final String amount;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final labelText = Text(
      label,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: SelaType.display(
        big ? 18 : 16,
        color: big ? t.inkMuted : t.ink,
        weight: FontWeight.w600,
        tracking: 0.8,
      ),
    );
    return Semantics(
      container: true,
      label: '$label $amount',
      excludeSemantics: true,
      child: big
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                labelText,
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    amount,
                    maxLines: 1,
                    style: SelaType.mono(
                      40,
                      color: t.ink,
                      weight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            )
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: SelaSpacing.xs),
              child: Row(
                children: [
                  Expanded(child: labelText),
                  const SizedBox(width: SelaSpacing.sm),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        amount,
                        maxLines: 1,
                        style: SelaType.mono(16, color: t.ink),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
