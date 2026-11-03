import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/engines/close_day.dart';
import '../../../domain/entities/expense.dart';
import '../../../domain/parsing/quick_expense.dart';
import '../../input/widgets/chip_editors.dart' show categoryLabel;
import '../../money/category_style.dart';
import '../providers.dart';
import 'close_day_tomorrow.dart' show closeDaySectionStyle;

/// Rows shown before "+n more".
const closeDaySpendRows = 3;

/// Today's total, the latest expenses and a one-line quick add. The keyboard
/// stays open after adding, ready for the next entry.
class CloseDaySpending extends ConsumerStatefulWidget {
  const CloseDaySpending({super.key});

  @override
  ConsumerState<CloseDaySpending> createState() => _CloseDaySpendingState();
}

class _CloseDaySpendingState extends ConsumerState<CloseDaySpending> {
  final _field = TextEditingController();
  final _focus = FocusNode();
  bool _invalid = false;

  /// The row to animate in; rows already there when the sheet opens don't.
  String? _justAdded;

  @override
  void dispose() {
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final settings = ref.read(settingsProvider).value;
    final parsed = parseQuickExpense(_field.text, settings?.currency ?? 'MYR');
    if (parsed == null) {
      setState(() => _invalid = true);
      return;
    }
    final now = ref.read(clockProvider).now();
    final id = ref.read(idGeneratorProvider)();
    await ref
        .read(expenseRepositoryProvider)
        .save(
          Expense(
            id: id,
            amountMinor: parsed.amountMinor,
            currency: parsed.currency,
            category: parsed.category,
            note: parsed.note,
            spentAt: now,
            createdAt: now,
          ),
        );
    if (!mounted) return;
    _field.clear();
    _focus.requestFocus();
    setState(() {
      _invalid = false;
      _justAdded = id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final text = Theme.of(context).textTheme;
    final today = ref.watch(todayProvider);
    final currency = ref.watch(
      settingsProvider.select((s) => s.value?.currency ?? 'MYR'),
    );
    final all = ref.watch(expensesProvider).value ?? const <Expense>[];
    final expenses = expensesOn(all, today);
    final hidden = expenses.length - closeDaySpendRows;
    final motion = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: SelaSpacing.xl),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.closeDaySpendTitle,
                style: closeDaySectionStyle(context),
              ),
            ),
            const SizedBox(width: SelaSpacing.sm),
            Semantics(
              liveRegion: true,
              child: Text(
                Fmt.money(context, totalIn(expenses, currency), currency),
                key: const ValueKey('closeDaySpendTotal'),
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: SelaSpacing.sm),
        AnimatedSize(
          duration: motion,
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final e in expenses.take(closeDaySpendRows))
                _SpendRow(
                  key: ValueKey('closeDaySpend-${e.id}'),
                  expense: e,
                  fadeIn: e.id == _justAdded ? motion : Duration.zero,
                ),
              if (hidden > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: SelaSpacing.xs),
                  child: Text(
                    l10n.closeDaySpendMore(hidden),
                    key: const ValueKey('closeDaySpendMore'),
                    style: text.bodySmall?.copyWith(color: t.inkMuted),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: SelaSpacing.sm),
        TextField(
          key: const ValueKey('closeDaySpend'),
          controller: _field,
          focusNode: _focus,
          textInputAction: TextInputAction.done,
          // Without this, "done" would close the keyboard.
          onEditingComplete: () {},
          onSubmitted: (_) => _add(),
          decoration: InputDecoration(
            labelText: l10n.closeDaySpendField,
            helperText: l10n.closeDaySpendHint,
            errorText: _invalid ? l10n.problemNeedsAmount : null,
            suffixIcon: IconButton(
              key: const ValueKey('closeDaySpendAdd'),
              tooltip: l10n.actionAdd,
              icon: const Icon(Icons.add),
              onPressed: _add,
            ),
          ),
        ),
      ],
    );
  }
}

class _SpendRow extends StatelessWidget {
  const _SpendRow({super.key, required this.expense, required this.fadeIn});

  final Expense expense;
  final Duration fadeIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final text = Theme.of(context).textTheme;
    final e = expense;
    final note = e.note;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: fadeIn == Duration.zero ? 1 : 0, end: 1),
      duration: fadeIn,
      builder: (_, value, child) => Opacity(opacity: value, child: child),
      child: Padding(
        padding: const EdgeInsets.only(bottom: SelaSpacing.xs),
        child: Row(
          children: [
            Icon(CategoryStyle.icon(e.category), size: 18, color: t.inkMuted),
            const SizedBox(width: SelaSpacing.sm),
            Expanded(
              child: Text(
                note == null || note.isEmpty
                    ? categoryLabel(l10n, e.category)
                    : note,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium,
              ),
            ),
            const SizedBox(width: SelaSpacing.sm),
            Text(
              Fmt.money(context, e.amountMinor, e.currency),
              style: text.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
