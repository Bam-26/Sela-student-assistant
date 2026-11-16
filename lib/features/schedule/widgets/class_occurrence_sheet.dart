import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/editor_sheet.dart';
import '../../../domain/engines/class_occurrence.dart';
import '../../../domain/engines/occurrence_changes.dart';
import '../providers.dart';
import 'class_slot_editor.dart';

/// Opens the "this week only" actions for [occurrence] (used by Today and
/// Calendar): cancel, move, change room, or undo an existing change.
Future<void> showClassOccurrenceSheet(
  BuildContext context,
  ClassOccurrence occurrence,
) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (_) => ClassOccurrenceSheet(occurrence: occurrence),
);

class ClassOccurrenceSheet extends ConsumerWidget {
  const ClassOccurrenceSheet({super.key, required this.occurrence});

  final ClassOccurrence occurrence;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final o = occurrence;
    final t = SelaTokens.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: CoursePalette.colorAt(o.course.colorIndex),
                borderRadius: BorderRadius.circular(SelaRadii.pill),
              ),
            ),
            title: Text(
              '${o.course.code} · ${o.course.title}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            subtitle: Text(
              '${Fmt.date(context, o.date)} '
              '${Fmt.timeRange(o.startMinutes, o.endMinutes)} · '
              '${o.venue ?? l10n.venueTbc}',
              style: TextStyle(color: t.inkMuted),
            ),
          ),
          const Divider(),
          for (final action in actionsFor(o))
            ListTile(
              key: ValueKey('occ-${action.name}'),
              leading: Icon(_icon(action)),
              title: Text(_label(l10n, action)),
              onTap: () => _run(context, ref, action),
            ),
          const SizedBox(height: SelaSpacing.sm),
        ],
      ),
    );
  }

  static IconData _icon(OccurrenceAction a) => switch (a) {
    OccurrenceAction.cancel => Icons.event_busy_outlined,
    OccurrenceAction.move => Icons.update,
    OccurrenceAction.changeRoom => Icons.meeting_room_outlined,
    OccurrenceAction.undo => Icons.undo,
  };

  static String _label(AppLocalizations l10n, OccurrenceAction a) =>
      switch (a) {
        OccurrenceAction.cancel => l10n.occCancel,
        OccurrenceAction.move => l10n.occMove,
        OccurrenceAction.changeRoom => l10n.occRoom,
        OccurrenceAction.undo => l10n.occUndo,
      };

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    OccurrenceAction action,
  ) async {
    final actions = ref.read(timetableActionsProvider);
    final id = ref.read(idGeneratorProvider)();
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final o = occurrence;
    switch (action) {
      case OccurrenceAction.cancel:
        await actions.saveException(cancelOccurrence(o, id));
      case OccurrenceAction.undo:
        await actions.deleteException(o.exceptionId!);
      case OccurrenceAction.move:
        final slot = await showEditorSheet<ClassSlot>(
          context,
          (_) => ClassSlotEditor(
            title: l10n.occMoveTitle,
            date: o.date,
            startMinutes: o.startMinutes,
            endMinutes: o.endMinutes,
            venue: o.venue,
          ),
        );
        if (slot == null) return;
        await actions.saveException(
          moveOccurrence(
            o,
            id,
            newDate: slot.date,
            newStartMinutes: slot.startMinutes,
            newEndMinutes: slot.endMinutes,
            newVenue: slot.venue,
          ),
        );
      case OccurrenceAction.changeRoom:
        if (!context.mounted) return;
        final venue = await showDialog<String>(
          context: context,
          builder: (_) => _RoomDialog(initial: o.venue ?? ''),
        );
        if (venue == null || venue.trim().isEmpty) return;
        await actions.saveException(changeRoom(o, id, venue));
    }
    if (navigator.mounted) navigator.pop();
  }
}

class _RoomDialog extends StatefulWidget {
  const _RoomDialog({required this.initial});

  final String initial;

  @override
  State<_RoomDialog> createState() => _RoomDialogState();
}

class _RoomDialogState extends State<_RoomDialog> {
  late final _venue = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _venue.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.occRoomTitle),
      content: TextField(
        key: const ValueKey('roomField'),
        controller: _venue,
        autofocus: true,
        decoration: InputDecoration(labelText: l10n.occNewVenue),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const ValueKey('roomSave'),
          onPressed: () => Navigator.pop(context, _venue.text),
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}
