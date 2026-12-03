import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/segment_switch.dart';
import '../../../domain/engines/inbox_queries.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/time_types.dart';
import '../../items/providers.dart';
import '../../items/widgets/item_editor_sheet.dart';
import '../../items/widgets/task_tile.dart';
import '../../schedule/providers.dart';
import '../widgets/task_summary_receipt.dart';

class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key, this.initialFilter = InboxFilter.open});
  final InboxFilter initialFilter;
  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  late InboxFilter _filter = widget.initialFilter;
  @override
  void didUpdateWidget(InboxScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialFilter != widget.initialFilter) {
      _filter = widget.initialFilter;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(nowProvider);
    final data = ref.watch(itemsProvider);
    final all = data.value ?? const <Item>[];
    final open = all.where((i) => i.type == ItemType.task && !i.done).toList();
    final rows = inboxItems(all, _filter, now);
    final t = SelaTokens.of(context);
    final courses = ref.watch(coursesProvider).value ?? const [];
    String filterLabel(InboxFilter filter) => switch (filter) {
      InboxFilter.open => l10n.inboxOpen,
      InboxFilter.undated => l10n.inboxNoDate,
      InboxFilter.upcoming => l10n.inboxUpcoming,
      InboxFilter.overdue => l10n.inboxOverdue,
      InboxFilter.done => l10n.inboxDone,
    };
    String groupLabel(TaskGroup group) => switch (group) {
      TaskGroup.overdue => l10n.inboxOverdue,
      TaskGroup.today => l10n.inboxToday,
      TaskGroup.undated => l10n.inboxNoDate,
      TaskGroup.upcoming => l10n.inboxUpcoming,
      TaskGroup.completed => l10n.inboxCompleted,
    };
    String metadata(Item item) => [
      taskDate(item) == null
          ? l10n.inboxNoDate
          : Fmt.date(context, LocalDate.fromDateTime(taskDate(item)!)),
      ...item.tags.map((t) => '#$t'),
      for (final course in courses.where((c) => c.id == item.courseId))
        course.code,
    ].join(' · ');
    final grouped = {
      for (final group in TaskGroup.values)
        group: rows.where((i) => taskGroup(i, now) == group).toList(),
    };
    final entries = <Object>[
      for (final group in TaskGroup.values)
        if (grouped[group]!.isNotEmpty) ...[group, ...grouped[group]!],
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabTasks),
        actions: [
          IconButton(
            key: const ValueKey('inboxSearch'),
            tooltip: l10n.searchTitle,
            icon: const Icon(Icons.search),
            onPressed: () => context.push('${AppRoutes.search}?from=tasks'),
          ),
          IconButton(
            key: const ValueKey('inboxAdd'),
            tooltip: l10n.itemAddTitle,
            icon: const Icon(Icons.add),
            onPressed: () => showItemEditor(context),
          ),
        ],
      ),
      body: !data.hasValue
          ? (data.hasError
                ? ErrorState(onRetry: () => ref.invalidate(itemsProvider))
                : const LoadingState())
          : ListView.builder(
              // Same edges as Money, so both receipts sit in one place.
              padding: const EdgeInsets.fromLTRB(
                SelaSpacing.md,
                SelaSpacing.sm,
                SelaSpacing.md,
                SelaSpacing.lg,
              ),
              itemCount: 1 + (entries.isEmpty ? 1 : entries.length),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TaskSummaryReceipt(
                        open: open.length,
                        undated: open.where((i) => taskDate(i) == null).length,
                        overdue: open
                            .where(
                              (i) => taskGroup(i, now) == TaskGroup.overdue,
                            )
                            .length,
                      ),
                      const SizedBox(height: SelaSpacing.lg),
                      // One row, whatever the language or text size.
                      SegmentSwitch<InboxFilter>(
                        values: InboxFilter.values,
                        value: _filter,
                        label: filterLabel,
                        keyOf: (f) => 'inboxFilter-${f.name}',
                        expand: true,
                        onChanged: (f) => setState(() => _filter = f),
                      ),
                    ],
                  );
                }
                if (rows.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: SelaSpacing.xxl,
                    ),
                    child: Text(switch (_filter) {
                      InboxFilter.undated => l10n.inboxEmptyUndated,
                      InboxFilter.overdue => l10n.inboxCaughtUp,
                      InboxFilter.done => l10n.inboxEmptyDone,
                      _ => l10n.inboxEmpty,
                    }, textAlign: TextAlign.center),
                  );
                }
                final entry = entries[index - 1];
                if (entry is TaskGroup) {
                  return Padding(
                    padding: const EdgeInsets.only(
                      top: SelaSpacing.lg,
                      bottom: SelaSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            groupLabel(entry),
                            style: SelaType.display(17, color: t.inkMuted),
                          ),
                        ),
                        Text(
                          '${grouped[entry]!.length}',
                          style: SelaType.mono(12, color: t.inkMuted),
                        ),
                      ],
                    ),
                  );
                }
                final item = entry as Item;
                return TaskTile(
                  item: item,
                  subtitle: metadata(item),
                  overdue: taskGroup(item, now) == TaskGroup.overdue,
                );
              },
            ),
    );
  }
}
