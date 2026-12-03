import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/sela_snack_bar.dart';
import '../../../core/widgets/stempel.dart';
import '../../../domain/engines/timeline_builder.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/item_change.dart';
import '../../../domain/entities/time_types.dart';
import '../../../domain/entities/work_session.dart';
import '../../items/providers.dart';
import '../../items/widgets/item_editor_sheet.dart';
import '../../items/widgets/item_menu.dart';
import '../../items/widgets/swipe_to_done.dart';
import '../../items/widgets/work_session_sheet.dart';
import '../../items/work_session_actions.dart';
import '../../schedule/widgets/class_occurrence_sheet.dart';
import '../day_changes.dart';
import 'class_block.dart';
import 'timeline_blocks.dart';

/// The vertical timeline of one day (Today; Calendar reuses it for any date).
///
/// A stack of tear-off tickets in time order. The next class is printed
/// larger, and a changed class carries a stamp. Shows a now-line when [now]
/// falls on [date]. Tapping a class opens its occurrence sheet,
/// tapping a task/event opens the edit sheet, swiping a task toggles done,
/// long-pressing opens the item menu, tapping a free slot adds a task there.
class DayTimeline extends ConsumerWidget {
  const DayTimeline({
    super.key,
    required this.date,
    required this.entries,
    this.now,
  });

  final LocalDate date;
  final List<TimelineEntry> entries;
  final DateTime? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = now;
    final nowMinutes = n != null && LocalDate.fromDateTime(n) == date
        ? MinutesOfDay.fromDateTime(n)
        : null;
    final next = nowMinutes == null
        ? null
        : nextClassIndex(entries, nowMinutes);
    final rows = <Widget>[];
    var nowPlaced = nowMinutes == null;
    for (final (i, e) in entries.indexed) {
      // Keep the marker above a row until its full time range has ended.
      if (!nowPlaced && e.endMinutes > nowMinutes!) {
        rows.add(NowLine(minutes: nowMinutes));
        nowPlaced = true;
      }
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: SelaSpacing.sm),
          child: _block(context, ref, e, big: i == next),
        ),
      );
    }
    if (!nowPlaced) rows.add(NowLine(minutes: nowMinutes!));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  Future<void> _toggleSession(
    BuildContext context,
    WidgetRef ref,
    Item item,
    WorkSession session,
  ) async {
    try {
      final saved = await ref
          .read(workSessionActionsProvider)
          .save(
            item,
            session.copyWith(done: !session.done),
            allowWarnings: true,
          );
      if (!context.mounted) return;
      final change = ItemChange(before: [item], after: [saved]);
      ScaffoldMessenger.of(context).showSnackBar(
        selaSnackBar(
          content: Text(
            Localizations.localeOf(context).languageCode == 'id'
                ? (session.done ? 'Sesi dibuka kembali' : 'Sesi selesai')
                : (session.done ? 'Session reopened' : 'Session done'),
          ),
          action: SnackBarAction(
            label: AppLocalizations.of(context).actionUndo,
            onPressed: () => ref.read(itemActionsProvider).undo(change),
          ),
        ),
      );
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          selaSnackBar(
            content: Text(AppLocalizations.of(context).itemSaveFailed),
          ),
        );
      }
    }
  }

  Widget _block(
    BuildContext context,
    WidgetRef ref,
    TimelineEntry e, {
    required bool big,
  }) {
    switch (e.kind) {
      case TimelineEntryKind.classOccurrence:
        final o = e.occurrence!;
        return ClassBlock(
          occurrence: o,
          big: big,
          onTap: () => showClassOccurrenceSheet(context, o),
        );
      case TimelineEntryKind.event:
      case TimelineEntryKind.task:
        final item = e.item!;
        if (e.session case final session?) {
          final displayed = item.copyWith(done: item.done || session.done);
          return SwipeToDone(
            item: displayed,
            gestureId: '${item.id}-${session.id}',
            onToggle: () => _toggleSession(context, ref, item, session),
            child: ItemBlock(
              item: displayed,
              range: e.range,
              onTap: () =>
                  showWorkSessionEditor(context, task: item, session: session),
              onLongPress: () => showItemEditor(context, item: item),
              onToggleDone: () => _toggleSession(context, ref, item, session),
            ),
          );
        }
        return SwipeToDone(
          item: item,
          child: ItemBlock(
            item: item,
            range: e.range,
            onTap: () => showItemEditor(context, item: item),
            onLongPress: () => showItemMenu(context, ref, item),
            onToggleDone: () => ref.read(itemActionsProvider).toggleDone(item),
          ),
        );
      case TimelineEntryKind.freeSlot:
        return FreeSlotBlock(
          key: ValueKey('free-${e.startMinutes}'),
          range: e.range,
          onTap: () => showItemEditor(
            context,
            type: ItemType.task,
            date: date,
            startMinutes: e.startMinutes,
            endMinutes: e.endMinutes - e.startMinutes > 60
                ? e.startMinutes + 60
                : e.endMinutes,
          ),
        );
    }
  }
}

/// The "now" indicator: the current time, then a red tear line.
class NowLine extends StatelessWidget {
  const NowLine({required this.minutes})
    : super(key: const ValueKey('nowLine'));

  final int minutes;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: '${l10n.nowLabel} ${MinutesOfDay.format(minutes)}',
      child: Padding(
        padding: const EdgeInsets.only(bottom: SelaSpacing.sm),
        child: Row(
          children: [
            Text(
              MinutesOfDay.format(minutes),
              style: SelaType.mono(
                12,
                color: t.danger,
                weight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: SelaSpacing.sm),
            Expanded(
              child: SizedBox(
                height: 2,
                child: CustomPaint(
                  painter: PerforationPainter(color: t.danger),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
