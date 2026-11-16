import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/stempel.dart';
import '../../briefing/providers.dart';
import '../providers.dart';
import '../widgets/category_bars.dart';
import '../widgets/expense_day_list.dart';
import '../widgets/expense_editor_sheet.dart';
import '../widgets/money_totals.dart';

/// Money tab (SPEC F11): today / week / month totals, this month by
/// category, expenses grouped by day (swipe to delete, tap to edit) and a
/// "+" quick add.
class MoneyScreen extends ConsumerWidget {
  const MoneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(moneyViewProvider);
    final isEmpty = view.value?.isEmpty ?? true;

    void add() => showExpenseEditor(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabMoney)),
      floatingActionButton: isEmpty
          ? null
          : FloatingActionButton.extended(
              key: const ValueKey('moneyAdd'),
              onPressed: add,
              icon: const Icon(Icons.add),
              label: Text(l10n.moneyAdd),
            ),
      body: AsyncBody(
        value: view,
        onRetry: () => ref.invalidate(expensesProvider),
        data: (v) => v.isEmpty
            ? EmptyState(
                message: l10n.emptyMoney,
                action: FilledButton.tonalIcon(
                  key: const ValueKey('moneyAddEmpty'),
                  onPressed: add,
                  icon: const Icon(Icons.add),
                  label: Text(l10n.moneyAdd),
                ),
              )
            : _MoneyList(view: v),
      ),
    );
  }
}

class _MoneyList extends StatelessWidget {
  const _MoneyList({required this.view});

  final MoneyView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    return ListView(
      key: const ValueKey('moneyList'),
      padding: const EdgeInsets.fromLTRB(
        SelaSpacing.md,
        SelaSpacing.sm,
        SelaSpacing.md,
        // Room for the extended FAB.
        96,
      ),
      children: [
        // Totals and categories printed as one till receipt.
        ReceiptPaper(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MoneyTotalsRow(totals: view.totals, currency: view.currency),
              if (view.totals.monthIncome > 0) ...[
                const SizedBox(height: SelaSpacing.xs),
                Text(
                  l10n.moneyIncomeMonth(
                    Fmt.money(context, view.totals.monthIncome, view.currency),
                  ),
                  key: const ValueKey('moneyIncomeMonth'),
                  style: SelaType.mono(
                    14,
                    color: t.success,
                    weight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: SelaSpacing.md),
              const DashedLine(),
              const SizedBox(height: SelaSpacing.md),
              Text(
                l10n.moneyByCategory,
                style: SelaType.display(18, color: t.ink, tracking: 0.8),
              ),
              const SizedBox(height: SelaSpacing.md),
              CategoryBars(
                categories: view.categories,
                currency: view.currency,
              ),
            ],
          ),
        ),
        for (final day in view.days)
          ExpenseDaySection(
            key: ValueKey('expenseDay-${day.date.toIso()}'),
            day: day,
            today: view.today,
            currency: view.currency,
          ),
      ],
    );
  }
}
