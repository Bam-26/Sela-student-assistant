import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/stempel.dart';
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

/// Full-width deadline tickets, with the date on the left tear-off stub.
class DueSoonRow extends ConsumerWidget {
  const DueSoonRow({super.key, required this.items, required this.now});

  final List<Item> items;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, item) in items.indexed) ...[
          if (index > 0) const SizedBox(height: SelaSpacing.md),
          Builder(
            builder: (context) {
              final overdue = isOverdue(item, now);
              final due = LocalDate.fromDateTime(item.dueAt!);
              final days = due.differenceInDays(LocalDate.fromDateTime(now));
              final color = overdue ? t.danger : t.ink;
              final stubColor = overdue ? t.danger : t.chrome;
              final onStub =
                  ThemeData.estimateBrightnessForColor(stubColor) ==
                      Brightness.dark
                  ? Colors.white
                  : SelaTokens.light.ink;
              final status = overdue && days < 0
                  ? l10n.dueLateDays(-days)
                  : days > 1
                  ? l10n.dueInDays(days)
                  : dueLabel(context, item, now);
              return Ticket(
                key: ValueKey('due-${item.id}'),
                fill: t.surface,
                stubColor: stubColor,
                stubWidth: 60,
                minHeight: 80,
                radius: SelaRadii.pill,
                side: BorderSide(color: color, width: 1.5),
                edgeNotches: true,
                tearColor: t.line,
                bodyPadding: const EdgeInsets.symmetric(
                  horizontal: SelaSpacing.md,
                  vertical: SelaSpacing.sm,
                ),
                onTap: () => showItemEditor(context, item: item),
                onLongPress: () => showItemMenu(context, ref, item),
                stub: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: SelaSpacing.sm,
                    horizontal: SelaSpacing.sm,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        Fmt.weekday(context, due.weekday),
                        style: SelaType.display(
                          11,
                          color: onStub,
                          weight: FontWeight.w600,
                          tracking: 1,
                        ),
                      ),
                      Text(
                        DateFormat('dd', locale).format(due.toDateTime()),
                        style: SelaType.time(28, color: onStub),
                      ),
                      Text(
                        DateFormat.MMM(locale).format(due.toDateTime()),
                        style: SelaType.display(
                          11,
                          color: onStub,
                          weight: FontWeight.w600,
                          tracking: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                body: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.typeTask,
                      style: SelaType.display(
                        11,
                        color: t.inkMuted,
                        weight: FontWeight.w600,
                        tracking: 1.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.title,
                      style: SelaType.display(
                        20,
                        color: t.ink,
                        weight: FontWeight.w600,
                        tracking: 0,
                        height: 1.15,
                      ).copyWith(fontFeatures: const []),
                    ),
                    const SizedBox(height: SelaSpacing.xs),
                    Text(
                      status,
                      style: text.bodySmall?.copyWith(
                        color: overdue ? t.danger : t.inkMuted,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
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
