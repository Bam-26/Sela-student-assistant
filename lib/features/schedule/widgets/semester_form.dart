import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/sela_date_picker.dart';
import '../../../core/widgets/stempel.dart';
import '../../../domain/engines/week_list.dart';
import '../../../domain/entities/semester.dart';
import '../../../domain/entities/time_types.dart';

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
    final t = SelaTokens.of(context);
    final label = SelaType.mono(11, color: t.inkMuted);
    final date = Padding(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.semesterWeek1.toUpperCase(), style: label),
          const SizedBox(height: 9),
          TextButton(
            key: const ValueKey('semesterWeek1'),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size.fromHeight(44),
            ),
            onPressed: () async {
              final initial = _value.week1Monday.toDateTime();
              final picked = await showSelaDatePicker(
                context: context,
                initialDate: initial,
                firstDate: DateTime(initial.year - 2),
                lastDate: DateTime(initial.year + 3),
                selectableDayPredicate: (d) => d.weekday == DateTime.monday,
              );
              if (picked != null && mounted) {
                _set(
                  _value.copyWith(
                    week1Monday: LocalDate.fromDateTime(picked).mondayOfWeek,
                  ),
                );
              }
            },
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    Fmt.date(context, _value.week1Monday),
                    style: SelaType.display(24, color: t.ink),
                  ),
                ),
                const Icon(Icons.chevron_right, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
    final weeks = Padding(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.semesterWeeks.toUpperCase(), style: label),
          const SizedBox(height: 9),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: l10n.semesterWeeksFewer,
                icon: const Icon(Icons.remove, size: 18),
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                padding: EdgeInsets.zero,
                onPressed: _value.weekCount > 1
                    ? () =>
                          _set(_value.copyWith(weekCount: _value.weekCount - 1))
                    : null,
              ),
              Expanded(
                child: Text(
                  '${_value.weekCount}',
                  textAlign: TextAlign.center,
                  style: SelaType.display(28, color: t.ink),
                ),
              ),
              IconButton(
                tooltip: l10n.semesterWeeksMore,
                icon: const Icon(Icons.add, size: 18),
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                padding: EdgeInsets.zero,
                onPressed: _value.weekCount < 30
                    ? () =>
                          _set(_value.copyWith(weekCount: _value.weekCount + 1))
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.semesterName.toUpperCase(), style: label),
              TextField(
                key: const ValueKey('semesterName'),
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                style: SelaType.display(27, color: t.ink),
                decoration: InputDecoration(
                  hintText: l10n.semesterNameHint,
                  filled: false,
                  contentPadding: const EdgeInsets.fromLTRB(0, 6, 0, 10),
                  border: UnderlineInputBorder(
                    borderSide: BorderSide(color: t.line),
                  ),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: t.line),
                  ),
                ),
                onChanged: (text) => _set(_value.copyWith(name: text.trim())),
              ),
            ],
          ),
        ),
        const DashedLine(),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 300 ||
                MediaQuery.textScalerOf(context).scale(14) > 17) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [date, const DashedLine(), weeks],
              );
            }
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 6, child: date),
                  SizedBox(
                    width: 1,
                    child: CustomPaint(
                      painter: PerforationPainter(
                        color: t.line,
                        vertical: true,
                      ),
                    ),
                  ),
                  Expanded(flex: 5, child: weeks),
                ],
              ),
            );
          },
        ),
        const DashedLine(),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.semesterBreaks.toUpperCase(), style: label),
              const SizedBox(height: 10),
              TextField(
                controller: _breaks,
                keyboardType: TextInputType.text,
                decoration: InputDecoration(hintText: l10n.semesterBreaksHint),
                onChanged: (text) =>
                    _set(_value.copyWith(breakWeeks: parseWeekList(text))),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
