import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/stempel.dart';
import '../../../domain/engines/money_summary.dart';
import '../../../domain/entities/expense.dart';
import '../../../domain/entities/time_types.dart';
import '../../input/widgets/chip_editors.dart' show categoryLabel;
import '../providers.dart';
import 'expense_delete.dart';
import 'expense_editor_sheet.dart';

/// Transactions from a single day, grouped next to a shared date stub.
class ExpenseDaySection extends StatelessWidget {
  const ExpenseDaySection({
    super.key,
    required this.day,
    this.readOnly = false,
  });

  final ExpenseDay day;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    const stubWidth = 50.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: SelaSpacing.sm),
      child: Material(
        color: t.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: t.line),
          borderRadius: BorderRadius.circular(3),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: stubWidth,
              child: ColoredBox(
                color: t.surfaceAlt,
                child: Semantics(
                  label: Fmt.longDate(context, day.date),
                  excludeSemantics: true,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${day.date.day}',
                          style: SelaType.display(23, color: t.ink, height: 1),
                        ),
                        // Day and month read as one date stamp.
                        const SizedBox(height: 2),
                        Text(
                          DateFormat.MMM(locale)
                              .format(day.date.toDateTime())
                              .toUpperCase(),
                          style: SelaType.display(
                            13,
                            color: t.inkMuted,
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const PositionedDirectional(
              start: stubWidth,
              top: 0,
              bottom: 0,
              width: 2,
              child: RotatedBox(quarterTurns: 1, child: DashedLine()),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: stubWidth + 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final expense in day.expenses)
                    ExpenseTile(
                      key: ValueKey(expense.id),
                      expense: expense,
                      readOnly: readOnly,
                      divider: expense.id != day.expenses.first.id,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ExpenseTile extends ConsumerWidget {
  const ExpenseTile({
    super.key,
    required this.expense,
    required this.readOnly,
    required this.divider,
  });

  final Expense expense;
  final bool readOnly, divider;

  Future<void> _delete(BuildContext context, WidgetRef ref) =>
      deleteExpenseWithUndo(
        messenger: ScaffoldMessenger.of(context),
        l10n: AppLocalizations.of(context),
        actions: ref.read(moneyActionsProvider),
        expense: expense,
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final income = expense.isIncome;
    final kindLabel = income
        ? l10n.typeIncome
        : categoryLabel(l10n, expense.category);
    final amount = Fmt.money(context, expense.amountMinor, expense.currency);
    final time = MinutesOfDay.format(
      MinutesOfDay.fromDateTime(expense.spentAt),
    );
    final row = InkWell(
      onTap: readOnly
          ? null
          : () => showExpenseEditor(context, expense: expense),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (divider) const DashedLine(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          expense.note ?? kindLabel,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          expense.note == null ? time : '$kindLabel · $time',
                          style: TextStyle(fontSize: 12, color: t.inkMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: SelaSpacing.sm),
                  Expanded(
                    child: Text(
                      income ? '+$amount' : '−$amount',
                      textAlign: TextAlign.end,
                      style: SelaType.mono(
                        13,
                        color: income ? t.success : t.ink,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    if (readOnly) return row;
    return Dismissible(
      key: ValueKey('expense-${expense.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: SelaSpacing.xl),
        decoration: BoxDecoration(
          color: t.danger.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(SelaRadii.block),
        ),
        child: Icon(Icons.delete_outline, color: t.danger),
      ),
      confirmDismiss: (_) async {
        await _delete(context, ref);
        // The stream removes the row only after storage accepts the deletion.
        return false;
      },
      child: row,
    );
  }
}
