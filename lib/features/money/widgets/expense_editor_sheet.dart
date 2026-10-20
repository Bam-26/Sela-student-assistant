import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/haptics.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/editor_sheet.dart';
import '../../../core/widgets/pickers.dart';
import '../../../domain/entities/expense.dart';
import '../../../domain/entities/time_types.dart';
import '../../../domain/parsing/money_parser.dart';
import '../../input/widgets/chip_editors.dart';
import '../category_style.dart';
import '../providers.dart';

/// Opens the add/edit expense sheet ([expense] null = new).
Future<void> showExpenseEditor(BuildContext context, {Expense? expense}) =>
    showEditorSheet<void>(context, (_) => ExpenseEditorSheet(expense: expense));

/// Amount, category, note and date of one expense. New expenses use the
/// settings currency; edited ones keep their own.
class ExpenseEditorSheet extends ConsumerStatefulWidget {
  const ExpenseEditorSheet({super.key, this.expense});

  final Expense? expense;

  @override
  ConsumerState<ExpenseEditorSheet> createState() => _ExpenseEditorState();
}

class _ExpenseEditorState extends ConsumerState<ExpenseEditorSheet> {
  late final TextEditingController _amount;
  late final TextEditingController _note;
  late ExpenseCategory _category;
  late LocalDate _date;
  late final String _currency;
  bool _showError = false;

  @override
  void initState() {
    super.initState();
    final e = widget.expense;
    _currency =
        e?.currency ?? ref.read(settingsProvider).value?.currency ?? 'MYR';
    _amount = TextEditingController(
      text: e == null ? '' : _amountText(e.amountMinor, e.currency),
    );
    _note = TextEditingController(text: e?.note ?? '');
    _category = e?.category ?? ExpenseCategory.food;
    _date = LocalDate.fromDateTime(e?.spentAt ?? ref.read(clockProvider).now());
  }

  static String _amountText(int minor, String currency) {
    final decimals = currencyDecimals(currency);
    var scale = 1;
    for (var i = 0; i < decimals; i++) {
      scale *= 10;
    }
    return (minor / scale).toStringAsFixed(decimals);
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final minor = amountFromText(_amount.text, _currency);
    if (minor == null) {
      setState(() => _showError = true);
      return;
    }
    final now = ref.read(clockProvider).now();
    final old = widget.expense;
    // Keep the time of day: the original one when editing, now when new.
    final minutes = MinutesOfDay.fromDateTime(old?.spentAt ?? now);
    final note = _note.text.trim();
    final expense = Expense(
      id: old?.id ?? ref.read(idGeneratorProvider)(),
      amountMinor: minor,
      currency: _currency,
      category: _category,
      note: note.isEmpty ? null : note,
      spentAt: old == null && _date == LocalDate.fromDateTime(now)
          ? now
          : _date.toDateTime(minutes),
      createdAt: old?.createdAt ?? now,
    );
    await ref.read(moneyActionsProvider).save(expense);
    Haptics.success();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    return EditorSheet(
      title: widget.expense == null ? l10n.moneyNewTitle : l10n.moneyEditTitle,
      error: _showError ? l10n.moneyAmountInvalid : null,
      onSave: _save,
      children: [
        TextField(
          key: const ValueKey('expenseAmount'),
          controller: _amount,
          autofocus: widget.expense == null,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          ],
          style: Theme.of(context).textTheme.titleLarge,
          decoration: InputDecoration(
            labelText: l10n.moneyAmount,
            prefixText: '$_currency ',
          ),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: SelaSpacing.lg),
        Text(l10n.labelCategory, style: TextStyle(color: t.inkMuted)),
        const SizedBox(height: SelaSpacing.sm),
        Wrap(
          spacing: SelaSpacing.sm,
          runSpacing: SelaSpacing.sm,
          children: [
            for (final c in ExpenseCategory.values)
              ChoiceChip(
                key: ValueKey('expenseCategory-${c.name}'),
                avatar: Icon(
                  CategoryStyle.icon(c),
                  size: 18,
                  color: CategoryStyle.color(c),
                ),
                label: Text(categoryLabel(l10n, c)),
                selected: _category == c,
                onSelected: (_) {
                  Haptics.select();
                  setState(() => _category = c);
                },
              ),
          ],
        ),
        const SizedBox(height: SelaSpacing.lg),
        TextField(
          key: const ValueKey('expenseNote'),
          controller: _note,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.moneyNote),
        ),
        DateTile(
          label: l10n.moneyDate,
          date: _date,
          onChanged: (d) => setState(() => _date = d),
        ),
      ],
    );
  }
}
