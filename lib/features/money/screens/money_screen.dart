import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/empty_state.dart';
import '../../briefing/providers.dart';
import '../providers.dart';
import '../widgets/category_detail_sheet.dart';
import '../widgets/expense_editor_sheet.dart';
import '../widgets/month_remaining_card.dart';
import '../widgets/today_damage_card.dart';

/// Today's spending and what is left of this month's income. The full
/// history is one tap away on Transactions.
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
        onRetry: () {
          if (ref.read(settingsProvider).hasError) {
            ref.invalidate(settingsProvider);
          }
          ref.invalidate(expensesProvider);
        },
        data: (v) => _MoneyList(view: v, onAdd: add),
      ),
    );
  }
}

class _MoneyList extends StatelessWidget {
  const _MoneyList({required this.view, required this.onAdd});

  final MoneyView view;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (view.isEmpty) {
      return EmptyState(
        message: l10n.emptyMoney,
        action: FilledButton.tonalIcon(
          key: const ValueKey('moneyAddEmpty'),
          onPressed: onAdd,
          icon: const Icon(Icons.add),
          label: Text(l10n.moneyAdd),
        ),
      );
    }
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
        _SectionTitle(l10n.moneyTodayDamage),
        TodayDamageCard(
          totalMinor: view.totals.today,
          expenses: view.todayExpenses,
          currency: view.currency,
        ),
        const SizedBox(height: SelaSpacing.lg),
        _SectionTitle(l10n.moneyMonth),
        MonthRemainingCard(
          remaining: view.remaining,
          categories: view.categories,
          currency: view.currency,
          onCategoryTap: (category) => showCategoryDetail(
            context,
            category: category,
            month: view.today,
            currency: view.currency,
          ),
        ),
        const SizedBox(height: SelaSpacing.md),
        const _AllTransactionsRow(),
      ],
    );
  }
}

/// A section heading on the Money page.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: SelaSpacing.sm),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: SelaType.display(22, color: SelaTokens.of(context).ink),
      ),
    ),
  );
}

/// Opens the full Week | Month history.
class _AllTransactionsRow extends StatelessWidget {
  const _AllTransactionsRow();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    return Material(
      color: t.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: t.ink, width: 1.5),
        borderRadius: BorderRadius.circular(SelaRadii.block),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('moneyAllTransactions'),
        onTap: () => context.push(AppRoutes.transactions),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SelaSpacing.md,
            vertical: SelaSpacing.md,
          ),
          child: Row(
            children: [
              Icon(Icons.receipt_long_outlined, color: t.ink),
              const SizedBox(width: SelaSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.moneyAllTransactions,
                      style: SelaType.display(17, color: t.ink),
                    ),
                    Text(
                      l10n.moneyAllTransactionsHint,
                      style: TextStyle(fontSize: 12, color: t.inkMuted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: t.ink),
            ],
          ),
        ),
      ),
    );
  }
}
