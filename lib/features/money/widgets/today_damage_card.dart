import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/stempel.dart';
import '../../../domain/entities/expense.dart';
import 'expense_day_list.dart';

/// Receipt with today's spending total and each expense logged today.
/// Rows can be tapped to edit and swiped to delete, like the history.
class TodayDamageCard extends StatelessWidget {
  const TodayDamageCard({
    super.key,
    required this.totalMinor,
    required this.expenses,
    required this.currency,
  });

  /// Today's spending in [currency].
  final int totalMinor;

  /// Today's expenses, newest first.
  final List<Expense> expenses;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final label = l10n.moneyTodaySpending;
    final amount = Fmt.money(context, totalMinor, currency);
    return ReceiptPaper(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            key: const ValueKey('moneyTotal-today'),
            container: true,
            label: '$label $amount',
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
                const SizedBox(width: SelaSpacing.sm),
                Text(
                  amount,
                  style: SelaType.mono(
                    20,
                    color: t.ink,
                    weight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: SelaSpacing.sm),
          const DashedLine(),
          if (expenses.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: SelaSpacing.sm),
              child: Text(
                l10n.moneyTodayNone,
                key: const ValueKey('moneyTodayNone'),
                style: TextStyle(color: t.inkMuted),
              ),
            ),
          for (final expense in expenses)
            ExpenseTile(
              key: ValueKey('today-${expense.id}'),
              expense: expense,
              readOnly: false,
              divider: expense.id != expenses.first.id,
            ),
        ],
      ),
    );
  }
}
