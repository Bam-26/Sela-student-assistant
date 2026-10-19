import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/editor_sheet.dart';
import '../../../core/widgets/pickers.dart';
import '../../../domain/entities/time_types.dart';

/// A one-off class slot: date, times, venue, note.
typedef ClassSlot = ({
  LocalDate date,
  int startMinutes,
  int endMinutes,
  String? venue,
  String? note,
});

/// Picks a date/time/venue for a moved or replacement class.
/// Pops with a [ClassSlot].
class ClassSlotEditor extends StatefulWidget {
  const ClassSlotEditor({
    super.key,
    required this.title,
    required this.date,
    required this.startMinutes,
    required this.endMinutes,
    this.venue,
    this.withNote = false,
  });

  final String title;
  final LocalDate date;
  final int startMinutes;
  final int endMinutes;
  final String? venue;
  final bool withNote;

  @override
  State<ClassSlotEditor> createState() => _ClassSlotEditorState();
}

class _ClassSlotEditorState extends State<ClassSlotEditor> {
  late LocalDate _date = widget.date;
  late int _start = widget.startMinutes;
  late int _end = widget.endMinutes;
  late final _venue = TextEditingController(text: widget.venue ?? '');
  final _note = TextEditingController();

  @override
  void dispose() {
    _venue.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ok = _end > _start;
    return EditorSheet(
      title: widget.title,
      error: ok ? null : l10n.errorEndBeforeStart,
      onSave: ok
          ? () {
              final venue = _venue.text.trim();
              final note = _note.text.trim();
              final ClassSlot slot = (
                date: _date,
                startMinutes: _start,
                endMinutes: _end,
                venue: venue.isEmpty ? null : venue,
                note: note.isEmpty ? null : note,
              );
              Navigator.pop(context, slot);
            }
          : null,
      children: [
        DateTile(
          label: l10n.labelDate,
          date: _date,
          onChanged: (d) => setState(() => _date = d),
        ),
        TimeOfDayTile(
          label: l10n.labelStart,
          minutes: _start,
          onChanged: (m) => setState(() {
            final length = _end - _start;
            _start = m;
            _end = (m + (length > 0 ? length : 60)).clamp(0, 24 * 60);
          }),
        ),
        TimeOfDayTile(
          label: l10n.labelEnd,
          icon: Icons.schedule_outlined,
          minutes: _end,
          onChanged: (m) => setState(() => _end = m),
        ),
        TextField(
          key: const ValueKey('slotVenue'),
          controller: _venue,
          decoration: InputDecoration(labelText: l10n.labelVenue),
        ),
        if (widget.withNote) ...[
          const SizedBox(height: SelaSpacing.md),
          TextField(
            controller: _note,
            decoration: InputDecoration(labelText: l10n.labelNote),
          ),
        ],
      ],
    );
  }
}
