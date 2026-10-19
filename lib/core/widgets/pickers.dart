import 'package:flutter/material.dart';

import '../../domain/entities/time_types.dart';
import '../format.dart';
import '../l10n/app_localizations.dart';
import '../theme/tokens.dart';

/// Monday..Sunday chips; any combination can be selected (incl. Saturday).
class StudyDaysPicker extends StatelessWidget {
  const StudyDaysPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: SelaSpacing.sm,
      runSpacing: SelaSpacing.sm,
      children: [
        for (var day = 1; day <= 7; day++)
          FilterChip(
            key: ValueKey('studyDay-$day'),
            label: Text(Fmt.weekday(context, day)),
            selected: selected.contains(day),
            onSelected: (on) => onChanged(
              on ? {...selected, day} : ({...selected}..remove(day)),
            ),
          ),
      ],
    );
  }
}

/// A list tile showing a time of day (`HH:mm`); tap opens the time picker.
class TimeOfDayTile extends StatelessWidget {
  const TimeOfDayTile({
    super.key,
    required this.label,
    required this.minutes,
    required this.onChanged,
    this.icon = Icons.schedule,
  });

  final String label;
  final int minutes;
  final ValueChanged<int> onChanged;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      trailing: Text(
        MinutesOfDay.format(minutes),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: TimeOfDay(
            hour: (minutes ~/ 60) % 24,
            minute: minutes % 60,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
            child: child!,
          ),
        );
        if (picked != null) onChanged(picked.hour * 60 + picked.minute);
      },
    );
  }
}

/// A list tile showing a date; tap opens the date picker.
class DateTile extends StatelessWidget {
  const DateTile({
    super.key,
    required this.label,
    required this.date,
    required this.onChanged,
    this.selectable,
  });

  final String label;
  final LocalDate date;
  final ValueChanged<LocalDate> onChanged;

  /// Restricts which days can be picked (e.g. Mondays only).
  final bool Function(LocalDate)? selectable;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.event_outlined),
      title: Text(label),
      trailing: Text(
        Fmt.date(context, date),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      onTap: () async {
        final initial = date.toDateTime();
        final picked = await showDatePicker(
          context: context,
          initialDate: initial,
          firstDate: DateTime(initial.year - 2),
          lastDate: DateTime(initial.year + 3),
          selectableDayPredicate: selectable == null
              ? null
              : (d) => selectable!(LocalDate.fromDateTime(d)),
        );
        if (picked != null) onChanged(LocalDate.fromDateTime(picked));
      },
    );
  }
}

/// Common currencies as chips plus a free-text code (SPEC F1).
class CurrencyPicker extends StatefulWidget {
  const CurrencyPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  static const options = ['MYR', 'IDR', 'SGD', 'USD', 'CNY'];

  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<CurrencyPicker> createState() => _CurrencyPickerState();
}

class _CurrencyPickerState extends State<CurrencyPicker> {
  late final _custom = TextEditingController(
    text: CurrencyPicker.options.contains(widget.value) ? '' : widget.value,
  );

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: SelaSpacing.sm,
          runSpacing: SelaSpacing.sm,
          children: [
            for (final code in CurrencyPicker.options)
              ChoiceChip(
                label: Text(code),
                selected: widget.value == code,
                onSelected: (_) {
                  _custom.clear();
                  widget.onChanged(code);
                },
              ),
          ],
        ),
        const SizedBox(height: SelaSpacing.md),
        TextField(
          controller: _custom,
          textCapitalization: TextCapitalization.characters,
          maxLength: 8,
          decoration: InputDecoration(
            labelText: l10n.currencyOther,
            hintText: l10n.currencyCustomHint,
            counterText: '',
          ),
          onChanged: (text) {
            final code = text.trim().toUpperCase();
            if (code.isNotEmpty) widget.onChanged(code);
          },
        ),
      ],
    );
  }
}
