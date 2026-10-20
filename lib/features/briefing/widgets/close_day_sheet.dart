import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/editor_sheet.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../../../domain/engines/close_day.dart';
import '../../../domain/entities/expense.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/time_types.dart';
import '../../../domain/parsing/money_parser.dart';
import '../../../domain/parsing/quick_expense.dart';
import '../../items/providers.dart';
import '../providers.dart';

/// Opens the "Close the day" sheet (SPEC F10).
Future<void> showCloseDaySheet(BuildContext context) =>
    showEditorSheet<void>(context, (_) => const CloseDaySheet());

/// Today's tasks checklist, "Move unfinished to tomorrow", a quick expense
/// field and tomorrow's summary.
class CloseDaySheet extends ConsumerStatefulWidget {
  const CloseDaySheet({super.key});

  @override
  ConsumerState<CloseDaySheet> createState() => _CloseDaySheetState();
}

class _CloseDaySheetState extends ConsumerState<CloseDaySheet> {
  final _spend = TextEditingController();
  String? _spendMessage;
  bool _spendError = false;
  int? _moved;

  @override
  void dispose() {
    _spend.dispose();
    super.dispose();
  }

  Future<void> _moveAll(List<Item> tasks) async {
    final actions = ref.read(itemActionsProvider);
    final open = unfinished(tasks);
    for (final t in open) {
      await actions.moveToTomorrow(t);
    }
    if (mounted) setState(() => _moved = open.length);
  }

  Future<void> _logSpend() async {
    final l10n = AppLocalizations.of(context);
    final settings = ref.read(settingsProvider).value;
    final parsed = parseQuickExpense(_spend.text, settings?.currency ?? 'MYR');
    if (parsed == null) {
      setState(() {
        _spendError = true;
        _spendMessage = l10n.problemNeedsAmount;
      });
      return;
    }
    final now = ref.read(clockProvider).now();
    await ref
        .read(expenseRepositoryProvider)
        .save(
          Expense(
            id: ref.read(idGeneratorProvider)(),
            amountMinor: parsed.amountMinor,
            currency: parsed.currency,
            category: parsed.category,
            note: parsed.note,
            spentAt: now,
            createdAt: now,
          ),
        );
    _spend.clear();
    if (mounted) {
      setState(() {
        _spendError = false;
        _spendMessage = l10n.closeDaySpendLogged(
          formatMoney(parsed.amountMinor, parsed.currency),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final text = Theme.of(context).textTheme;
    final today = LocalDate.fromDateTime(ref.watch(nowProvider));
    final lang = Localizations.localeOf(context).languageCode;
    final composer = ref.watch(briefingComposerProvider(lang)).value;
    final items = ref.watch(itemsProvider).value ?? const <Item>[];
    final tasks = closeDayTasks(items, today);
    final open = unfinished(tasks);
    final actions = ref.read(itemActionsProvider);

    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(
        top: SelaSpacing.xl,
        bottom: SelaSpacing.sm,
      ),
      child: Text(title, style: text.labelLarge?.copyWith(color: t.inkMuted)),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          SelaSpacing.xl,
          0,
          SelaSpacing.xl,
          SelaSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const SelaMascot(
                  mood: SelaMood.night,
                  size: SelaMascotSize.card,
                  animate: false,
                ),
                const SizedBox(width: SelaSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.closeDayTitle, style: text.titleLarge),
                      if (composer != null)
                        Text(
                          composer.closeDay(today).body,
                          key: const ValueKey('closeDayLine'),
                          style: text.bodyMedium?.copyWith(color: t.inkMuted),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            section(l10n.closeDayTasks),
            if (tasks.isEmpty)
              Text(l10n.closeDayNoTasks, style: text.bodyMedium),
            for (final task in tasks)
              _TaskRow(
                key: ValueKey('closeDayTask-${task.id}'),
                task: task,
                onToggle: () => actions.toggleDone(task),
                onMove: () => actions.moveToTomorrow(task),
              ),
            if (open.isNotEmpty) ...[
              const SizedBox(height: SelaSpacing.sm),
              FilledButton.tonalIcon(
                key: const ValueKey('closeDayMoveAll'),
                onPressed: () => _moveAll(tasks),
                icon: const Icon(Icons.east),
                label: Text(l10n.closeDayMoveAll),
              ),
            ],
            if (_moved case final n?)
              Padding(
                padding: const EdgeInsets.only(top: SelaSpacing.sm),
                child: Text(
                  l10n.closeDayMoved(n),
                  style: text.bodySmall?.copyWith(color: t.success),
                ),
              ),
            section(l10n.closeDaySpendTitle),
            TextField(
              key: const ValueKey('closeDaySpend'),
              controller: _spend,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _logSpend(),
              decoration: InputDecoration(
                hintText: l10n.closeDaySpendHint,
                suffixIcon: IconButton(
                  key: const ValueKey('closeDaySpendAdd'),
                  tooltip: l10n.actionSave,
                  icon: const Icon(Icons.add),
                  onPressed: _logSpend,
                ),
              ),
            ),
            if (_spendMessage case final m?)
              Padding(
                padding: const EdgeInsets.only(top: SelaSpacing.xs),
                child: Text(
                  m,
                  style: text.bodySmall?.copyWith(
                    color: _spendError ? t.danger : t.success,
                  ),
                ),
              ),
            section(l10n.closeDayTomorrow),
            if (composer != null)
              Container(
                padding: const EdgeInsets.all(SelaSpacing.lg),
                decoration: BoxDecoration(
                  color: t.brandSoft,
                  borderRadius: BorderRadius.circular(SelaRadii.card),
                ),
                child: Text(
                  composer.tomorrowSummary(today).body,
                  key: const ValueKey('closeDayTomorrow'),
                  style: text.bodyMedium,
                ),
              ),
            const SizedBox(height: SelaSpacing.xl),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.closeDayDone),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onMove,
  });

  final Item task;
  final VoidCallback onToggle;
  final VoidCallback onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    return Row(
      children: [
        Checkbox(
          value: task.done,
          onChanged: (_) => onToggle(),
          semanticLabel: l10n.actionMarkDone,
        ),
        Expanded(
          child: Text(
            task.title,
            style: TextStyle(
              decoration: task.done ? TextDecoration.lineThrough : null,
              color: task.done ? t.inkMuted : t.ink,
            ),
          ),
        ),
        if (!task.done)
          IconButton(
            tooltip: l10n.actionMoveTomorrow,
            icon: const Icon(Icons.redo),
            onPressed: onMove,
          ),
      ],
    );
  }
}
