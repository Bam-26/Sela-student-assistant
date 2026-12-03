import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/async_states.dart';
import '../../../domain/engines/money_summary.dart';
import '../../../domain/entities/app_settings.dart';
import '../../../domain/entities/time_types.dart';
import '../../briefing/providers.dart';
import '../providers.dart';
import '../widgets/category_detail_sheet.dart';
import '../widgets/expense_day_list.dart';
import '../widgets/money_period_card.dart';
import '../widgets/money_period_switch.dart';

/// Every transaction, a week or a calendar month at a time, opened from
/// Money's "All transactions" row.
class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(moneyViewProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moneyTransactions)),
      body: AsyncBody(
        value: view,
        onRetry: () {
          if (ref.read(settingsProvider).hasError) {
            ref.invalidate(settingsProvider);
          }
          ref.invalidate(expensesProvider);
        },
        data: (v) => _History(
          key: ValueKey(v.period),
          view: v,
          // Saved as the default view, so Transactions reopens the same way.
          onPeriodChanged: (period) => ref
              .read(settingsProvider.notifier)
              .edit((s) => s.copyWith(moneyPeriod: period)),
        ),
      ),
    );
  }
}

class _History extends StatefulWidget {
  const _History({
    super.key,
    required this.view,
    required this.onPeriodChanged,
  });

  final MoneyView view;
  final ValueChanged<MoneyPeriod> onPeriodChanged;

  @override
  State<_History> createState() => _HistoryState();
}

class _HistoryState extends State<_History> {
  LocalDate? _anchor;

  void _selectPeriod(LocalDate date) {
    final view = widget.view;
    final today = view.today;
    final isCurrent = switch (view.period) {
      MoneyPeriod.week => date.mondayOfWeek == today.mondayOfWeek,
      MoneyPeriod.month => date.year == today.year && date.month == today.month,
    };
    setState(() => _anchor = isCurrent ? null : date);
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final history = moneyHistory(
      view.expenses,
      _anchor ?? view.today,
      view.period,
      0,
      view.currency,
    );
    return ListView(
      key: const ValueKey('transactionsList'),
      padding: const EdgeInsets.fromLTRB(
        SelaSpacing.md,
        SelaSpacing.sm,
        SelaSpacing.md,
        SelaSpacing.xl,
      ),
      children: [
        MoneyPeriodSwitch(
          value: view.period,
          onChanged: widget.onPeriodChanged,
          expand: true,
        ),
        const SizedBox(height: SelaSpacing.md),
        MoneyPeriodCard(
          history: history,
          period: view.period,
          currency: view.currency,
          onPrevious: () => _selectPeriod(history.start.addDays(-1)),
          onNext: () => _selectPeriod(history.last.addDays(1)),
          onCategoryTap: (category) => showCategoryDetail(
            context,
            category: category,
            month: history.start,
            currency: view.currency,
          ),
        ),
        const SizedBox(height: SelaSpacing.md),
        if (history.days.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: SelaSpacing.lg),
            child: Text(
              l10n.moneyPeriodEmpty,
              textAlign: TextAlign.center,
              style: TextStyle(color: t.inkMuted),
            ),
          ),
        for (final day in history.days)
          ExpenseDaySection(
            key: ValueKey('expenseDay-${day.date.toIso()}'),
            day: day,
          ),
      ],
    );
  }
}
