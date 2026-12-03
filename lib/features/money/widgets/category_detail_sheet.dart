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
import '../../briefing/providers.dart';
import '../../input/widgets/chip_editors.dart' show categoryLabel;
import '../category_style.dart';
import 'expense_day_list.dart';

/// Opens what was spent in [category] during [month]'s calendar month.
Future<void> showCategoryDetail(
  BuildContext context, {
  required ExpenseCategory category,
  required LocalDate month,
  required String currency,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.7,
    minChildSize: 0.4,
    maxChildSize: 0.95,
    builder: (context, scroll) => CategoryDetailSheet(
      category: category,
      month: month,
      currency: currency,
      scrollController: scroll,
    ),
  ),
);

/// One category's expenses for a month, grouped by day. Live: editing or
/// deleting a row (tap / swipe, as in Transactions) updates the list.
class CategoryDetailSheet extends ConsumerWidget {
  const CategoryDetailSheet({
    super.key,
    required this.category,
    required this.month,
    required this.currency,
    this.scrollController,
  });

  final ExpenseCategory category;
  final LocalDate month;
  final String currency;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final expenses = ref.watch(expensesProvider).value ?? const <Expense>[];
    final days = categoryDays(expenses, month, category, currency);
    final total = days.fold(0, (sum, d) => sum + d.totalMinor);
    final color = CategoryStyle.color(category);
    // Its own messenger: a row's "Deleted · Undo" would otherwise show on
    // the Money screen behind this sheet, out of reach.
    return ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: _list(context, l10n, t, locale, days, total, color),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    AppLocalizations l10n,
    SelaTokens t,
    String locale,
    List<ExpenseDay> days,
    int total,
    Color color,
  ) {
    return ListView(
      key: ValueKey('categoryDetail-${category.name}'),
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(
        SelaSpacing.md,
        0,
        SelaSpacing.md,
        SelaSpacing.xl,
      ),
      children: [
        Row(
          children: [
            Icon(CategoryStyle.icon(category), color: color),
            const SizedBox(width: SelaSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    categoryLabel(l10n, category),
                    style: SelaType.display(22, color: t.ink),
                  ),
                  Text(
                    DateFormat.yMMMM(locale).format(month.toDateTime()),
                    style: TextStyle(fontSize: 13, color: t.inkMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: SelaSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  l10n.moneySpent,
                  style: SelaType.display(13, color: t.inkMuted),
                ),
                Text(
                  Fmt.money(context, total, currency),
                  key: const ValueKey('categoryDetailTotal'),
                  style: SelaType.mono(
                    16,
                    color: t.ink,
                    weight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: SelaSpacing.md),
        const DashedLine(),
        const SizedBox(height: SelaSpacing.md),
        if (days.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: SelaSpacing.lg),
            child: Text(
              l10n.categoryDetailEmpty,
              textAlign: TextAlign.center,
              style: TextStyle(color: t.inkMuted),
            ),
          ),
        for (final day in days)
          ExpenseDaySection(
            key: ValueKey('categoryDay-${day.date.toIso()}'),
            day: day,
          ),
      ],
    );
  }
}
