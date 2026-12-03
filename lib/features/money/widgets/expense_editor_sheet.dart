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
import '../../input/widgets/chip_editors.dart';
import '../category_style.dart';
import '../providers.dart';
import 'expense_delete.dart';

/// Opens the add/edit expense sheet ([expense] null = new; the `prefill`
/// values preset a new one). Returns true when it was saved.
Future<bool> showExpenseEditor(
  BuildContext context, {
  Expense? expense,
  int? prefillAmountMinor,
  String? prefillCurrency,
  String? prefillNote,
  ExpenseCategory? prefillCategory,
}) async =>
    await showEditorSheet<bool>(
      context,
      (_) => ExpenseEditorSheet(
        expense: expense,
        prefillAmountMinor: prefillAmountMinor,
        prefillCurrency: prefillCurrency,
        prefillNote: prefillNote,
        prefillCategory: prefillCategory,
      ),
    ) ??
    false;

/// Amount, category, note and date of one expense. New expenses use the
/// settings currency; edited ones keep their own.
class ExpenseEditorSheet extends ConsumerStatefulWidget {
  const ExpenseEditorSheet({
    super.key,
    this.expense,
    this.prefillAmountMinor,
    this.prefillCurrency,
    this.prefillNote,
    this.prefillCategory,
  });

  final Expense? expense;
  final int? prefillAmountMinor;
  final String? prefillCurrency;
  final String? prefillNote;
  final ExpenseCategory? prefillCategory;

  @override
  ConsumerState<ExpenseEditorSheet> createState() => _ExpenseEditorState();
}

class _ExpenseEditorState extends ConsumerState<ExpenseEditorSheet> {
  late final TextEditingController _amount;
  late final TextEditingController _note;
  late ExpenseCategory _category;
  late MoneyKind _kind;
  late LocalDate _date;
  late final String _currency;
  bool _saving = false;
  String? _error;
  int? _minutes;

  @override
  void initState() {
    super.initState();
    final e = widget.expense;
    _currency =
        e?.currency ??
        widget.prefillCurrency ??
        ref.read(settingsProvider).value?.currency ??
        'MYR';
    final minor = e?.amountMinor ?? widget.prefillAmountMinor;
    _amount = TextEditingController(
      text: minor == null ? '' : amountToText(minor, _currency),
    );
    _note = TextEditingController(text: e?.note ?? widget.prefillNote ?? '');
    _category = e?.category ?? widget.prefillCategory ?? ExpenseCategory.food;
    _kind = e?.kind ?? MoneyKind.expense;
    _date = LocalDate.fromDateTime(e?.spentAt ?? ref.read(clockProvider).now());
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final minor = amountFromText(_amount.text, _currency);
    if (minor == null) {
      setState(() => _error = l10n.moneyAmountInvalid);
      return;
    }
    final now = ref.read(clockProvider).now();
    final old = widget.expense;
    // Keep the time of day: the original one when editing, now when new.
    final originalTime = old?.spentAt ?? now;
    final minutes = _minutes ?? MinutesOfDay.fromDateTime(originalTime);
    final note = _note.text.trim();
    final income = _kind == MoneyKind.income;
    final expense = Expense(
      id: old?.id ?? ref.read(idGeneratorProvider)(),
      amountMinor: minor,
      currency: _currency,
      kind: _kind,
      category: income ? ExpenseCategory.other : _category,
      note: note.isEmpty ? null : note,
      spentAt: _minutes == null && _date == LocalDate.fromDateTime(originalTime)
          ? originalTime
          : _date.toDateTime(minutes),
      createdAt: old?.createdAt ?? now,
    );
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await ref
          .read(moneyActionsProvider)
          .save(expense, previous: old);
      if (!mounted) return;
      if (saved && ModalRoute.isCurrentOf(context) == true) {
        Haptics.success();
        Navigator.pop(context, true);
        return;
      }
      setState(() {
        _saving = false;
        if (!saved) _error = l10n.moneyEntryChanged;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = l10n.itemSaveFailed;
      });
    }
  }

  /// Closes the sheet and deletes the entry as it was opened, with Undo.
  void _delete() {
    final expense = widget.expense;
    if (expense == null || _saving) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(moneyActionsProvider);
    Navigator.pop(context, false);
    deleteExpenseWithUndo(
      messenger: messenger,
      l10n: l10n,
      actions: actions,
      expense: expense,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final income = _kind == MoneyKind.income;
    final isNew = widget.expense == null;
    return IgnorePointer(
      ignoring: _saving,
      child: EditorSheet(
        title: switch ((isNew, income)) {
          (true, false) => l10n.moneyNewTitle,
          (false, false) => l10n.moneyEditTitle,
          (true, true) => l10n.moneyNewIncomeTitle,
          (false, true) => l10n.moneyEditIncomeTitle,
        },
        error: _error,
        onSave: _saving ? null : _save,
        leadingAction: isNew
            ? null
            : KeyedSubtree(
                key: const ValueKey('expenseDelete'),
                child: DeleteStampButton(onPressed: _saving ? null : _delete),
              ),
        children: [
          SegmentedButton<MoneyKind>(
            key: const ValueKey('expenseKind'),
            showSelectedIcon: false,
            expandedInsets: EdgeInsets.zero,
            segments: [
              ButtonSegment(
                value: MoneyKind.expense,
                label: Text(l10n.typeExpense),
              ),
              ButtonSegment(
                value: MoneyKind.income,
                label: Text(l10n.typeIncome),
              ),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          const SizedBox(height: SelaSpacing.lg),
          TextField(
            key: const ValueKey('expenseAmount'),
            controller: _amount,
            autofocus: widget.expense == null && _amount.text.isEmpty,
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
          if (!income) ...[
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
          ],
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
          TimeOfDayTile(
            key: const ValueKey('expenseTime'),
            label: l10n.previewFieldTime,
            minutes:
                _minutes ??
                MinutesOfDay.fromDateTime(
                  widget.expense?.spentAt ?? ref.read(clockProvider).now(),
                ),
            onChanged: (m) => setState(() => _minutes = m),
          ),
        ],
      ),
    );
  }
}
