import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/editor_sheet.dart';
import '../../../core/widgets/sela_date_picker.dart';
import '../../../domain/entities/task_repeat.dart';
import '../../../domain/entities/time_types.dart';
import 'repeat_summary.dart';

class RepeatSelection {
  const RepeatSelection(this.rule);
  final TaskRepeat? rule;
}

Future<RepeatSelection?> showRepeatSheet(
  BuildContext context, {
  required LocalDate firstDate,
  TaskRepeat? initial,
}) => showEditorSheet(
  context,
  (_) => _RepeatSheet(firstDate: firstDate, initial: initial),
);

class _RepeatSheet extends StatefulWidget {
  const _RepeatSheet({required this.firstDate, this.initial});
  final LocalDate firstDate;
  final TaskRepeat? initial;
  @override
  State<_RepeatSheet> createState() => _RepeatSheetState();
}

class _RepeatSheetState extends State<_RepeatSheet> {
  late RepeatKind? _kind = widget.initial?.kind;
  late int _interval = widget.initial?.interval ?? 1;
  late Set<int> _days = {...?widget.initial?.weekdays};
  late LocalDate? _until = widget.initial?.until;
  bool _error = false;

  TaskRepeat? get _rule => _kind == null
      ? null
      : TaskRepeat(
          kind: _kind!,
          anchor:
              _kind == widget.initial?.kind &&
                  _interval == widget.initial?.interval
              ? widget.initial!.anchor
              : widget.firstDate,
          interval: _kind == RepeatKind.weekdays ? 1 : _interval,
          weekdays: List<int>.unmodifiable(_days.toList()..sort()),
          until: _until,
        );

  void _done() {
    final rule = _rule;
    if (rule != null &&
        (!rule.isValid || rule.onOrAfter(widget.firstDate) == null)) {
      setState(() => _error = true);
      return;
    }
    Navigator.pop(context, RepeatSelection(rule));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EditorSheet(
      title: l10n.repeatTitle,
      saveLabel: l10n.inboxDone,
      onSave: _done,
      error: _error ? l10n.repeatInvalid : null,
      children: [
        for (final (kind, label) in <(RepeatKind?, String)>[
          (null, l10n.repeatNone),
          (RepeatKind.daily, l10n.repeatDaily),
          (RepeatKind.weekdays, l10n.repeatWeekdays),
          (RepeatKind.weekly, l10n.repeatWeekly),
          (RepeatKind.monthly, l10n.repeatMonthly),
        ])
          ListTile(
            key: ValueKey('repeatKind-${kind?.name ?? 'none'}'),
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              _kind == kind
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
            ),
            title: Text(label),
            onTap: () => setState(() {
              _kind = kind;
              _error = false;
              if (kind == RepeatKind.weekly && _days.isEmpty) {
                _days = {widget.firstDate.weekday};
              }
            }),
          ),
        if (_kind != null && _kind != RepeatKind.weekdays)
          Wrap(
            spacing: SelaSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l10n.repeatEvery),
              DropdownButton<int>(
                key: const ValueKey('repeatInterval'),
                value: _interval,
                items: [
                  for (var n = 1; n <= 12; n++)
                    DropdownMenuItem(value: n, child: Text('$n')),
                ],
                onChanged: (n) => setState(() => _interval = n ?? 1),
              ),
              Text(switch (_kind) {
                RepeatKind.weekly => l10n.repeatWeeksUnit,
                RepeatKind.monthly => l10n.repeatMonthsUnit,
                _ => l10n.repeatDaysUnit,
              }),
            ],
          ),
        if (_kind == RepeatKind.weekly) ...[
          Text(l10n.repeatOn),
          const SizedBox(height: SelaSpacing.sm),
          Wrap(
            spacing: SelaSpacing.xs,
            runSpacing: SelaSpacing.xs,
            children: [
              for (var day = 1; day <= 7; day++)
                FilterChip(
                  key: ValueKey('repeatDay-$day'),
                  showCheckmark: false,
                  label: Text(Fmt.weekday(context, day)),
                  selected: _days.contains(day),
                  onSelected: (on) => setState(() {
                    on ? _days.add(day) : _days.remove(day);
                  }),
                ),
            ],
          ),
        ],
        if (_kind != null) ...[
          const SizedBox(height: SelaSpacing.md),
          DropdownButtonFormField<bool>(
            initialValue: _until != null,
            key: ValueKey('repeatEnds-${_until != null}'),
            decoration: InputDecoration(labelText: l10n.repeatEnds),
            items: [
              DropdownMenuItem(value: false, child: Text(l10n.repeatNever)),
              DropdownMenuItem(value: true, child: Text(l10n.repeatOnDate)),
            ],
            onChanged: (on) => setState(
              () => _until = on == true ? widget.firstDate.addDays(28) : null,
            ),
          ),
          if (_until != null)
            ListTile(
              key: const ValueKey('repeatUntil'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.repeatLastDate),
              subtitle: Text(Fmt.date(context, _until!)),
              onTap: () async {
                final date = await showSelaDatePicker(
                  context: context,
                  initialDate:
                      (_until!.isBefore(widget.firstDate)
                              ? widget.firstDate
                              : _until!)
                          .toDateTime(),
                  firstDate: widget.firstDate.toDateTime(),
                  lastDate: DateTime(widget.firstDate.year + 20, 12, 31),
                );
                if (date != null && mounted) {
                  setState(() => _until = LocalDate.fromDateTime(date));
                }
              },
            ),
          const SizedBox(height: SelaSpacing.md),
          Text(
            repeatSummary(context, _rule),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (_kind == RepeatKind.monthly)
            Text(
              l10n.repeatMonthlyHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ],
    );
  }
}
