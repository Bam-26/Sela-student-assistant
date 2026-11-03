import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../../../domain/engines/close_day.dart';
import '../../../domain/entities/item.dart';
import '../../items/providers.dart';
import '../../today/providers.dart';
import 'close_day_spending.dart';
import 'close_day_tomorrow.dart';

/// Opens the "Close the day" sheet (SPEC F10).
Future<void> showCloseDaySheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (_, controller) => CloseDaySheet(scrollController: controller),
      ),
    );

/// Today's checklist, today's spending and a structured list of tomorrow,
/// built from the data rather than the notification text.
class CloseDaySheet extends ConsumerStatefulWidget {
  const CloseDaySheet({super.key, this.scrollController});

  final ScrollController? scrollController;

  @override
  ConsumerState<CloseDaySheet> createState() => _CloseDaySheetState();
}

class _CloseDaySheetState extends ConsumerState<CloseDaySheet> {
  int? _moved;

  Future<void> _moveAll(List<Item> tasks) async {
    final actions = ref.read(itemActionsProvider);
    final open = unfinished(tasks);
    for (final t in open) {
      await actions.moveToTomorrow(t);
    }
    if (mounted) setState(() => _moved = open.length);
  }

  void _seeTomorrow() {
    final router = GoRouter.of(context);
    final tomorrow = ref.read(todayProvider).addDays(1);
    Navigator.of(context).pop();
    router.push(AppRoutes.day(tomorrow));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final today = ref.watch(todayProvider);
    final tomorrow = today.addDays(1);
    final source = ref.watch(scheduleSourceProvider).value;
    final items = ref.watch(itemsProvider).value ?? const <Item>[];
    final tasks = closeDayTasks(items, today);
    final rows = source == null
        ? null
        : tomorrowRows(
            tomorrow: tomorrow,
            occurrences: source.engine.occurrencesOn(tomorrow),
            items: source.items,
            now: ref.read(clockProvider).now(),
          );
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: widget.scrollController,
              padding: const EdgeInsets.fromLTRB(
                SelaSpacing.xl,
                0,
                SelaSpacing.xl,
                SelaSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(
                    l10n,
                    text,
                    tasks.isNotEmpty && unfinished(tasks).isEmpty
                        ? SelaMood.cheerful
                        : SelaMood.night,
                  ),
                  _TodaySection(
                    tasks: tasks,
                    moved: _moved,
                    onMoveAll: () => _moveAll(tasks),
                  ),
                  const CloseDaySpending(),
                  if (rows != null)
                    CloseDayTomorrow(
                      date: tomorrow,
                      rows: rows,
                      onSeeTomorrow: _seeTomorrow,
                    ),
                ],
              ),
            ),
          ),
          // Keeps the fields in view on small screens while typing.
          if (keyboard == 0)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  SelaSpacing.xl,
                  SelaSpacing.sm,
                  SelaSpacing.xl,
                  SelaSpacing.lg,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const ValueKey('closeDayDone'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.closeDayDone),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _header(AppLocalizations l10n, TextTheme text, SelaMood mood) => Row(
    children: [
      SelaMascot(
        mood: mood,
        size: SelaMascotSize.card,
        animate: false,
      ),
      const SizedBox(width: SelaSpacing.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.closeDayTitle, style: text.titleLarge),
            Text(
              Fmt.date(context, ref.watch(todayProvider)),
              key: const ValueKey('closeDayDate'),
              style: text.bodyMedium?.copyWith(
                color: SelaTokens.of(context).inkMuted,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _TodaySection extends ConsumerWidget {
  const _TodaySection({
    required this.tasks,
    required this.moved,
    required this.onMoveAll,
  });

  final List<Item> tasks;
  final int? moved;
  final VoidCallback onMoveAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final text = Theme.of(context).textTheme;
    final actions = ref.read(itemActionsProvider);
    final hasOpen = unfinished(tasks).isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: SelaSpacing.xl),
        // The button drops under the title when both don't fit on one line.
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l10n.closeDayTasks, style: closeDaySectionStyle(context)),
              if (hasOpen)
                TextButton(
                  key: const ValueKey('closeDayMoveAll'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    tapTargetSize: MaterialTapTargetSize.padded,
                  ),
                  onPressed: onMoveAll,
                  child: Text(l10n.closeDayMoveAll),
                ),
            ],
          ),
        ),
        if (tasks.isEmpty)
          Padding(
            key: const ValueKey('closeDayNoTasks'),
            padding: const EdgeInsets.symmetric(vertical: SelaSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_circle_outline, size: 20, color: t.inkMuted),
                const SizedBox(width: SelaSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.closeDayNoTasks,
                    style: text.bodyMedium?.copyWith(color: t.inkMuted),
                  ),
                ),
              ],
            ),
          ),
        for (final task in tasks)
          _TaskRow(
            key: ValueKey('closeDayTask-${task.id}'),
            task: task,
            onToggle: () => actions.toggleDone(task),
            onMove: () => actions.moveToTomorrow(task),
          ),
        if (moved case final n?)
          Padding(
            padding: const EdgeInsets.only(top: SelaSpacing.sm),
            child: Text(
              l10n.closeDayMoved(n),
              style: text.bodySmall?.copyWith(color: t.success),
            ),
          ),
      ],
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
