import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/haptics.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/engines/money_summary.dart';
import '../../../domain/entities/expense.dart';
import '../../../domain/entities/time_types.dart';
import '../../input/widgets/chip_editors.dart' show categoryLabel;
import '../category_style.dart';
import '../providers.dart';
import 'expense_editor_sheet.dart';

/// "Today" / "Yesterday" / "Mon 19 Oct" + the day's total, then its
/// expenses (swipe left to delete, tap to edit).
class ExpenseDaySection extends StatelessWidget {
  const ExpenseDaySection({
    super.key,
    required this.day,
    required this.today,
    required this.currency,
  });

  final ExpenseDay day;
  final LocalDate today;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final label = switch (today.differenceInDays(day.date)) {
      0 => l10n.dayToday,
      1 => l10n.dayYesterday,
      _ => Fmt.date(context, day.date),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            SelaSpacing.xs,
            SelaSpacing.lg,
            SelaSpacing.xs,
            SelaSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: SelaType.display(
                    17,
                    color: t.inkMuted,
                    weight: FontWeight.w600,
                    tracking: 0.8,
                  ),
                ),
              ),
              Text(
                Fmt.money(context, day.totalMinor, currency),
                key: ValueKey('dayTotal-${day.date.toIso()}'),
                style: SelaType.mono(13, color: t.inkMuted),
              ),
            ],
          ),
        ),
        for (final e in day.expenses) ExpenseTile(expense: e),
      ],
    );
  }
}

class ExpenseTile extends ConsumerWidget {
  const ExpenseTile({super.key, required this.expense});

  final Expense expense;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(moneyActionsProvider);
    Haptics.delete();
    await actions.delete(expense.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            expense.isIncome ? l10n.moneyIncomeDeleted : l10n.moneyDeleted,
          ),
          action: SnackBarAction(
            label: l10n.actionUndo,
            onPressed: () => actions.save(expense),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final income = expense.isIncome;
    final color = income ? t.success : CategoryStyle.color(expense.category);
    final kindLabel = income
        ? l10n.typeIncome
        : categoryLabel(l10n, expense.category);
    final amount = Fmt.money(context, expense.amountMinor, expense.currency);
    final title = expense.note ?? kindLabel;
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
      onDismissed: (_) => _delete(context, ref),
      child: Card(
        margin: const EdgeInsets.only(bottom: SelaSpacing.sm),
        child: ListTile(
          onTap: () => showExpenseEditor(context, expense: expense),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              income
                  ? Icons.savings_outlined
                  : CategoryStyle.icon(expense.category),
              color: CoursePalette.onColor(color),
            ),
          ),
          title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: expense.note == null
              ? null
              : Text(kindLabel, style: TextStyle(color: t.inkMuted)),
          trailing: Text(
            income ? '+$amount' : amount,
            style: SelaType.mono(
              15,
              color: income ? t.success : t.ink,
              weight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
