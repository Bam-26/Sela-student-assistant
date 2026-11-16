import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/engines/timeline_builder.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/time_types.dart';
import '../../items/widgets/item_editor_sheet.dart';
import '../../items/widgets/item_menu.dart';
import '../../items/widgets/task_tile.dart';

/// Section title used on Today ("Due soon", "Unscheduled today").
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: SelaSpacing.lg, bottom: SelaSpacing.sm),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// "Today" / "Tomorrow" / "Thu" / "Overdue" for a task's due date.
String dueLabel(BuildContext context, Item item, DateTime now) {
  final l10n = AppLocalizations.of(context);
  if (isOverdue(item, now)) return l10n.dueOverdue;
  final due = LocalDate.fromDateTime(item.dueAt!);
  final days = due.differenceInDays(LocalDate.fromDateTime(now));
  if (days == 0) return l10n.dueToday;
  if (days == 1) return l10n.dueTomorrow;
  return Fmt.weekday(context, due.weekday);
}

/// Horizontal chips for tasks due within a few days; overdue ones in red.
class DueSoonRow extends ConsumerWidget {
  const DueSoonRow({super.key, required this.items, required this.now});

  final List<Item> items;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = SelaTokens.of(context);
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: SelaSpacing.sm),
        itemBuilder: (context, i) {
          final item = items[i];
          final overdue = isOverdue(item, now);
          final color = overdue ? t.danger : t.brand;
          return Material(
            key: ValueKey('due-${item.id}'),
            color: t.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SelaRadii.block),
              side: overdue
                  ? BorderSide(color: t.danger, width: 2)
                  : BorderSide.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => showItemEditor(context, item: item),
              onLongPress: () => showItemMenu(context, ref, item),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: SelaSpacing.lg),
                child: Center(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: item.title,
                          style: TextStyle(color: t.ink),
                        ),
                        TextSpan(
                          text: ' · ${dueLabel(context, item, now)}',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Tasks due today that have no time yet.
class UnscheduledList extends StatelessWidget {
  const UnscheduledList({super.key, required this.items});

  final List<Item> items;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final item in items)
        TaskTile(item: item, subtitle: item.tags.map((t) => '#$t').join(' ')),
    ],
  );
}
