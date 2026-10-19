import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/editor_sheet.dart';
import '../../../core/widgets/pickers.dart';
import '../../../domain/entities/class_session.dart';

/// Edits a weekly class: weekday, start/end, venue and week range.
/// Pops with the edited [ClassSession].
class SessionEditor extends StatefulWidget {
  const SessionEditor({
    super.key,
    required this.initial,
    required this.weekCount,
  });

  final ClassSession initial;

  /// Semester length; bounds the week pickers.
  final int weekCount;

  @override
  State<SessionEditor> createState() => _SessionEditorState();
}

class _SessionEditorState extends State<SessionEditor> {
  late ClassSession _s = widget.initial.copyWith(
    weekStart: widget.initial.weekStart.clamp(1, _maxWeek),
    weekEnd: widget.initial.weekEnd.clamp(1, _maxWeek),
  );
  late final _venue = TextEditingController(text: widget.initial.venue ?? '');

  int get _maxWeek => widget.weekCount < 1 ? 1 : widget.weekCount;

  @override
  void dispose() {
    _venue.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final timesOk = _s.endMinutes > _s.startMinutes;
    final weeksOk = _s.weekStart <= _s.weekEnd;
    final weeks = [for (var w = 1; w <= _maxWeek; w++) w];
    return EditorSheet(
      title: l10n.sessionEditTitle,
      error: timesOk ? null : l10n.errorEndBeforeStart,
      onSave: timesOk && weeksOk
          ? () {
              final venue = _venue.text.trim();
              Navigator.pop(
                context,
                _s.copyWith(venue: venue.isEmpty ? null : venue),
              );
            }
          : null,
      children: [
        DropdownButtonFormField<int>(
          key: const ValueKey('sessionWeekday'),
          initialValue: _s.weekday,
          decoration: InputDecoration(labelText: l10n.labelWeekday),
          items: [
            for (var d = 1; d <= 7; d++)
              DropdownMenuItem(
                value: d,
                child: Text(Fmt.weekday(context, d, short: false)),
              ),
          ],
          onChanged: (d) => setState(() => _s = _s.copyWith(weekday: d)),
        ),
        const SizedBox(height: SelaSpacing.sm),
        TimeOfDayTile(
          label: l10n.labelStart,
          minutes: _s.startMinutes,
          onChanged: (m) => setState(() {
            final length = _s.endMinutes - _s.startMinutes;
            _s = _s.copyWith(
              startMinutes: m,
              endMinutes: (m + (length > 0 ? length : 60)).clamp(0, 24 * 60),
            );
          }),
        ),
        TimeOfDayTile(
          label: l10n.labelEnd,
          icon: Icons.schedule_outlined,
          minutes: _s.endMinutes,
          onChanged: (m) => setState(() => _s = _s.copyWith(endMinutes: m)),
        ),
        TextField(
          key: const ValueKey('sessionVenue'),
          controller: _venue,
          decoration: InputDecoration(labelText: l10n.labelVenue),
        ),
        const SizedBox(height: SelaSpacing.md),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: _s.weekStart,
                decoration: InputDecoration(labelText: l10n.labelWeekStart),
                items: [
                  for (final w in weeks)
                    DropdownMenuItem(value: w, child: Text('$w')),
                ],
                onChanged: (w) => setState(
                  () => _s = _s.copyWith(
                    weekStart: w,
                    weekEnd: w! > _s.weekEnd ? w : _s.weekEnd,
                  ),
                ),
              ),
            ),
            const SizedBox(width: SelaSpacing.md),
            Expanded(
              child: DropdownButtonFormField<int>(
                key: ValueKey('weekEnd-${_s.weekEnd}'),
                initialValue: _s.weekEnd,
                decoration: InputDecoration(labelText: l10n.labelWeekEnd),
                items: [
                  for (final w in weeks.where((w) => w >= _s.weekStart))
                    DropdownMenuItem(value: w, child: Text('$w')),
                ],
                onChanged: (w) => setState(() => _s = _s.copyWith(weekEnd: w)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
