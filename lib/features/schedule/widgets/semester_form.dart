import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/pickers.dart';
import '../../../domain/engines/week_list.dart';
import '../../../domain/entities/semester.dart';

/// Name, Monday of week 1, number of weeks and break weeks of a semester.
/// Reports every change through [onChanged].
class SemesterForm extends StatefulWidget {
  const SemesterForm({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  final Semester initial;
  final ValueChanged<Semester> onChanged;

  @override
  State<SemesterForm> createState() => _SemesterFormState();
}

class _SemesterFormState extends State<SemesterForm> {
  late Semester _value = widget.initial;
  late final _name = TextEditingController(text: widget.initial.name);
  late final _breaks = TextEditingController(
    text: formatWeekList(widget.initial.breakWeeks),
  );

  @override
  void dispose() {
    _name.dispose();
    _breaks.dispose();
    super.dispose();
  }

  void _set(Semester value) {
    setState(() => _value = value);
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('semesterName'),
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.semesterName,
            hintText: l10n.semesterNameHint,
          ),
          onChanged: (text) => _set(_value.copyWith(name: text.trim())),
        ),
        const SizedBox(height: SelaSpacing.sm),
        DateTile(
          label: l10n.semesterWeek1,
          date: _value.week1Monday,
          selectable: (d) => d.weekday == DateTime.monday,
          onChanged: (d) => _set(_value.copyWith(week1Monday: d.mondayOfWeek)),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.date_range_outlined),
          title: Text(l10n.semesterWeeks),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: l10n.semesterWeeksFewer,
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: _value.weekCount > 1
                    ? () =>
                          _set(_value.copyWith(weekCount: _value.weekCount - 1))
                    : null,
              ),
              Text(
                '${_value.weekCount}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              IconButton(
                tooltip: l10n.semesterWeeksMore,
                icon: const Icon(Icons.add_circle_outline),
                onPressed: _value.weekCount < 30
                    ? () =>
                          _set(_value.copyWith(weekCount: _value.weekCount + 1))
                    : null,
              ),
            ],
          ),
        ),
        TextField(
          controller: _breaks,
          keyboardType: TextInputType.text,
          decoration: InputDecoration(
            labelText: l10n.semesterBreaks,
            hintText: l10n.semesterBreaksHint,
          ),
          onChanged: (text) =>
              _set(_value.copyWith(breakWeeks: parseWeekList(text))),
        ),
      ],
    );
  }
}
