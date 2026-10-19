import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/sela_mascot.dart';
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
    padding: const EdgeInsets.only(top: SelaSpacing.xl, bottom: SelaSpacing.sm),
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
            color: overdue ? t.danger.withValues(alpha: 0.12) : t.brandSoft,
            shape: const StadiumBorder(),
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

/// The pinned bottom bar: "Tell Sela anything…" pill plus a "+" button.
/// For now both open the manual add sheet (smart input comes later).
class SelaInputBar extends StatelessWidget {
  const SelaInputBar({super.key, required this.onOpen, required this.mood});

  final VoidCallback onOpen;
  final SelaMood mood;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SelaSpacing.lg,
        SelaSpacing.sm,
        SelaSpacing.lg,
        SelaSpacing.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: Material(
              key: const ValueKey('inputBar'),
              color: t.surface,
              elevation: 2,
              shadowColor: Colors.black26,
              shape: StadiumBorder(side: BorderSide(color: t.line)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onOpen,
                child: SizedBox(
                  height: 56,
                  child: Row(
                    children: [
                      const SizedBox(width: SelaSpacing.md),
                      SelaMascot(
                        mood: mood,
                        size: SelaMascotSize.inline,
                        animate: false,
                      ),
                      const SizedBox(width: SelaSpacing.md),
                      Expanded(
                        child: Text(
                          l10n.inputHint,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: t.inkMuted),
                        ),
                      ),
                      Icon(Icons.arrow_upward_rounded, color: t.brand),
                      const SizedBox(width: SelaSpacing.lg),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: SelaSpacing.sm),
          IconButton.filled(
            key: const ValueKey('addButton'),
            tooltip: l10n.actionAdd,
            iconSize: 28,
            constraints: const BoxConstraints.tightFor(width: 56, height: 56),
            onPressed: onOpen,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
