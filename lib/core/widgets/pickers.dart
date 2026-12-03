import 'package:flutter/material.dart';

import '../../domain/entities/time_types.dart';
import '../format.dart';
import '../l10n/app_localizations.dart';
import '../theme/tokens.dart';
import 'sela_date_picker.dart';
import 'sela_time_picker.dart';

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
            materialTapTargetSize: MaterialTapTargetSize.padded,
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
        style: Theme.of(context).textTheme.titleSmall,
      ),
      onTap: () => _pickTime(context, minutes, onChanged, label),
    );
  }
}

Future<void> _pickTime(
  BuildContext context,
  int minutes,
  ValueChanged<int> onChanged,
  String label,
) async {
  final l10n = AppLocalizations.of(context);
  final title = label == l10n.labelStart
      ? l10n.timeStart
      : label == l10n.labelEnd
      ? l10n.timeEnd
      : label;
  final picked = await askTime24h(context, minutes, title: title);
  if (picked != null) onChanged(picked);
}

/// The 24 h time picker. Returns minutes since midnight, or null when
/// cancelled.
Future<int?> askTime24h(
  BuildContext context,
  int minutes, {
  String? title,
}) async {
  final picked = await showSelaTimePicker(
    context: context,
    initialMinutes: minutes,
    title: title,
  );
  return picked?.start;
}

/// The 24 h time picker with its cancel button repurposed as [skipText].
/// Returns null when the user backed out (system back), `minutes: null` when
/// they tapped [skipText], otherwise the chosen minutes since midnight.
/// Tapping outside does nothing, because skipping is a real choice.
Future<({int? minutes})?> askTimeOrSkip(
  BuildContext context,
  int minutes, {
  required String skipText,
  String? helpText,
}) async {
  final picked = await showSelaTimePicker(
    context: context,
    initialMinutes: minutes,
    title: AppLocalizations.of(context).timeStart,
    helpText: helpText,
    skipText: skipText,
  );
  if (picked == null) return null;
  return (minutes: picked.start);
}

/// A small outlined box: visible label on top, value below. The label may
/// wrap, so two boxes fit side by side at 360 dp and text scale 1.3.
class LabeledBox extends StatelessWidget {
  const LabeledBox({
    super.key,
    required this.label,
    required this.child,
    this.onTap,
    this.centered = false,
  });

  final String label;
  final Widget child;
  final VoidCallback? onTap;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return Material(
      color: t.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SelaRadii.block),
        side: BorderSide(color: t.line),
      ),
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SelaSpacing.md,
              vertical: SelaSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: centered
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  textAlign: centered ? TextAlign.center : null,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: t.inkMuted),
                ),
                const SizedBox(height: 2),
                if (centered)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Align(heightFactor: 1, child: child),
                  )
                else
                  child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A tappable [LabeledBox] announced as one button ("label, value").
class _PickerBox extends StatelessWidget {
  const _PickerBox({
    required this.label,
    required this.value,
    required this.onTap,
    this.centered = false,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final bool centered;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$label, $value',
    onTap: onTap,
    excludeSemantics: true,
    child: LabeledBox(
      label: label,
      onTap: onTap,
      centered: centered,
      child: Text(
        value,
        textAlign: centered ? TextAlign.center : null,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    ),
  );
}

/// Compact time field (`HH:mm`, 24 h picker).
class TimeField extends StatelessWidget {
  const TimeField({
    super.key,
    required this.label,
    required this.minutes,
    required this.onChanged,
  });

  final String label;
  final int minutes;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => _PickerBox(
    label: label,
    value: MinutesOfDay.format(minutes),
    onTap: () => _pickTime(context, minutes, onChanged, label),
  );
}

/// Compact date field.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.date,
    required this.onChanged,
    this.selectable,
    this.centered = false,
  });

  final String label;
  final LocalDate date;
  final ValueChanged<LocalDate> onChanged;
  final bool centered;

  /// Restricts which days can be picked (e.g. Mondays only).
  final bool Function(LocalDate)? selectable;

  @override
  Widget build(BuildContext context) => _PickerBox(
    label: label,
    value: Fmt.date(context, date),
    centered: centered,
    onTap: () => _pickDate(context, date, onChanged, selectable),
  );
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
        style: Theme.of(context).textTheme.titleSmall,
      ),
      onTap: () => _pickDate(context, date, onChanged, selectable),
    );
  }
}

Future<void> _pickDate(
  BuildContext context,
  LocalDate date,
  ValueChanged<LocalDate> onChanged,
  bool Function(LocalDate)? selectable,
) async {
  final initial = date.toDateTime();
  final picked = await showSelaDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime(initial.year - 2),
    lastDate: DateTime(initial.year + 3),
    selectableDayPredicate: selectable == null
        ? null
        : (d) => selectable(LocalDate.fromDateTime(d)),
  );
  if (picked != null) onChanged(LocalDate.fromDateTime(picked));
}

/// Common currencies as chips plus a free-text code (SPEC F1).
class CurrencyPicker extends StatelessWidget {
  const CurrencyPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });
  static const options = ['MYR', 'IDR', 'SGD', 'CNY'];
  final String value;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: SelaSpacing.sm,
    runSpacing: SelaSpacing.sm,
    children: [
      for (final code in options)
        ChoiceChip(
          label: Text(code),
          materialTapTargetSize: MaterialTapTargetSize.padded,
          selected: value == code,
          onSelected: (_) => onChanged(code),
        ),
    ],
  );
}
