import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../theme/tokens.dart';
import 'stempel.dart';

/// Shared Stempel date picker. Callers retain their date bounds and predicates.
Future<DateTime?> showSelaDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  SelectableDayPredicate? selectableDayPredicate,
  DateTime? currentDate,
  String? helpText,
}) {
  final initial = DateUtils.dateOnly(initialDate);
  final first = DateUtils.dateOnly(firstDate);
  final last = DateUtils.dateOnly(lastDate);
  assert(!last.isBefore(first));
  assert(!initial.isBefore(first) && !initial.isAfter(last));
  assert(selectableDayPredicate == null || selectableDayPredicate(initial));
  return showDialog<DateTime>(
    context: context,
    builder: (_) => _SelaDateDialog(
      initial: initial,
      first: first,
      last: last,
      selectable: selectableDayPredicate,
      today: DateUtils.dateOnly(currentDate ?? DateTime.now()),
      helpText: helpText,
    ),
  );
}

class _SelaDateDialog extends StatefulWidget {
  const _SelaDateDialog({
    required this.initial,
    required this.first,
    required this.last,
    required this.today,
    this.selectable,
    this.helpText,
  });

  final DateTime initial, first, last, today;
  final SelectableDayPredicate? selectable;
  final String? helpText;

  @override
  State<_SelaDateDialog> createState() => _SelaDateDialogState();
}

class _SelaDateDialogState extends State<_SelaDateDialog> {
  late DateTime _selected = widget.initial;
  late DateTime _month = DateTime(_selected.year, _selected.month);

  bool _allowed(DateTime date) =>
      !date.isBefore(widget.first) &&
      !date.isAfter(widget.last) &&
      (widget.selectable?.call(date) ?? true);

  bool _monthAllowed(DateTime month) =>
      !DateTime(month.year, month.month + 1, 0).isBefore(widget.first) &&
      !month.isAfter(widget.last);

  void _select(DateTime date) => setState(() {
    _selected = date;
    _month = DateTime(date.year, date.month);
  });

  void _confirm() {
    Navigator.of(context).pop(_selected);
  }

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final narrow = MediaQuery.sizeOf(context).width <= 340;
    final previous = DateTime(_month.year, _month.month - 1);
    final next = DateTime(_month.year, _month.month + 1);
    final confirmStyle = FilledButton.styleFrom(
      backgroundColor: t.brand,
      foregroundColor: t.onBrand,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SelaRadii.pill),
      ),
      minimumSize: const Size(100, 44),
    );
    return Dialog(
      key: const ValueKey('selaDatePicker'),
      backgroundColor: t.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: narrow ? 4 : 16,
        vertical: 24,
      ),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SelaRadii.block),
        side: BorderSide(color: t.ink),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ColoredBox(
                      color: t.background,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 14, 12, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.helpText ?? material.datePickerHelpText,
                              style: SelaType.display(
                                11,
                                color: t.inkMuted,
                                weight: FontWeight.w600,
                                tracking: 1.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Expanded(
                                  child: Semantics(
                                    liveRegion: true,
                                    child: Text(
                                      DateFormat(
                                        'EEE, d MMM',
                                        locale,
                                      ).format(_selected),
                                      key: const ValueKey(
                                        'datePickerSelection',
                                      ),
                                      style: SelaType.display(29, color: t.ink),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const DashedLine(),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        narrow ? 0 : 8,
                        4,
                        narrow ? 0 : 8,
                        0,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                // Month + year start in line with the
                                // header (18 from the edge), moved together.
                                child: Padding(
                                  padding: EdgeInsetsDirectional.only(
                                    start: narrow ? 18 : 10,
                                  ),
                                  child: _monthFields(locale),
                                ),
                              ),
                              IconButton(
                                key: const ValueKey('datePickerPrevious'),
                                tooltip: material.previousMonthTooltip,
                                onPressed: !_monthAllowed(previous)
                                    ? null
                                    : () => setState(() => _month = previous),
                                icon: const Icon(Icons.chevron_left),
                              ),
                              IconButton(
                                key: const ValueKey('datePickerNext'),
                                tooltip: material.nextMonthTooltip,
                                onPressed: !_monthAllowed(next)
                                    ? null
                                    : () => setState(() => _month = next),
                                icon: const Icon(Icons.chevron_right),
                              ),
                            ],
                          ),
                          _calendar(material, t, locale),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton(
                              key: const ValueKey('datePickerToday'),
                              onPressed: !_allowed(widget.today)
                                  ? null
                                  : () {
                                      _select(widget.today);
                                    },
                              child: Text(
                                l10n.dueToday,
                                style: const TextStyle(
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const DashedLine(),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 4,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(material.cancelButtonLabel),
                  ),
                  FilledButton(
                    key: const ValueKey('datePickerConfirm'),
                    style: confirmStyle,
                    onPressed: _confirm,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.dateUse),
                        const SizedBox(width: 12),
                        const Icon(Icons.check, size: 18),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _monthFields(String locale) => LayoutBuilder(
    builder: (context, constraints) {
      final style = SelaType.display(18, color: SelaTokens.of(context).ink);
      double controlWidth(String text) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final width = math.max(44.0, painter.width + 20);
        painter.dispose();
        return width;
      }

      final yearWidth = controlWidth('${_month.year}');
      final monthWidth = math.min(
        controlWidth(DateFormat.MMMM(locale).format(_month)),
        math.max(44.0, constraints.maxWidth - yearWidth - 12),
      );
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: monthWidth,
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                key: ValueKey(
                  'datePickerMonthField-${_month.year}-${_month.month}',
                ),
                value: _month.month,
                selectedItemBuilder: (_) => [
                  for (var m = 1; m <= 12; m++)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        DateFormat.MMMM(locale).format(_month),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                isExpanded: true,
                iconSize: 16,
                icon: const Icon(Icons.keyboard_arrow_down, size: 16),
                style: SelaType.display(18, color: SelaTokens.of(context).ink),
                items: [
                  for (var m = 1; m <= 12; m++)
                    DropdownMenuItem(
                      value: m,
                      enabled: _monthAllowed(DateTime(_month.year, m)),
                      child: Text(
                        DateFormat.MMMM(locale)
                            .format(DateTime(_month.year, m)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (m) {
                  if (m != null)
                    setState(() => _month = DateTime(_month.year, m));
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: yearWidth,
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                key: ValueKey('datePickerYearField-${_month.year}'),
                value: _month.year,
                isExpanded: true,
                iconSize: 16,
                icon: const Icon(Icons.keyboard_arrow_down, size: 16),
                style: SelaType.display(18, color: SelaTokens.of(context).ink),
                items: [
                  for (var y = widget.first.year; y <= widget.last.year; y++)
                    DropdownMenuItem(value: y, child: Text('$y')),
                ],
                onChanged: (y) {
                  if (y == null) return;
                  var m = DateTime(y, _month.month);
                  if (m.isBefore(
                    DateTime(widget.first.year, widget.first.month),
                  )) {
                    m = DateTime(widget.first.year, widget.first.month);
                  }
                  if (m.isAfter(widget.last)) {
                    m = DateTime(widget.last.year, widget.last.month);
                  }
                  setState(() => _month = m);
                },
              ),
            ),
          ),
        ],
      );
    },
  );

  Widget _calendar(
    MaterialLocalizations material,
    SelaTokens t,
    String locale,
  ) {
    // Match Sela's Monday-first academic calendar.
    final offset = DateTime(_month.year, _month.month).weekday - 1;
    final count = DateUtils.getDaysInMonth(_month.year, _month.month);
    final rows = (offset + count + 6) ~/ 7;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth / 7;
        final height = math.max(
          44.0,
          MediaQuery.textScalerOf(context).scale(20) + 18,
        );
        return Column(
          children: [
            Row(
              children: [
                for (var d = 1; d <= 7; d++)
                  SizedBox(
                    width: width,
                    height: 28,
                    child: Center(
                      child: Text(
                        material.narrowWeekdays[d % 7],
                        style: SelaType.display(
                          12,
                          color: t.inkMuted,
                          weight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            for (var row = 0; row < rows; row++)
              Row(
                children: [
                  for (var column = 0; column < 7; column++)
                    SizedBox(
                      width: width,
                      height: height,
                      child: _day(
                        row * 7 + column - offset + 1,
                        count,
                        t,
                        locale,
                      ),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _day(int day, int count, SelaTokens t, String locale) {
    if (day < 1 || day > count) return const SizedBox.shrink();
    final date = DateTime(_month.year, _month.month, day);
    final selected = DateUtils.isSameDay(date, _selected);
    final today = DateUtils.isSameDay(date, widget.today);
    final allowed = _allowed(date);
    return Semantics(
      label: DateFormat.yMMMMEEEEd(locale).format(date),
      selected: selected,
      button: true,
      enabled: allowed,
      excludeSemantics: true,
      onTap: allowed ? () => _select(date) : null,
      child: TextButton(
        key: ValueKey('datePickerDay-${date.year}-${date.month}-$day'),
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: allowed ? () => _select(date) : null,
        child: ExcludeSemantics(
          child: Transform.rotate(
            angle: selected ? -0.07 : 0,
            child: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? t.brand : null,
                border: today && !selected ? Border.all(color: t.line) : null,
                borderRadius: BorderRadius.circular(SelaRadii.pill),
              ),
              child: Text(
                '$day',
                style: SelaType.display(
                  18,
                  color: !allowed
                      ? t.inkMuted.withValues(alpha: 0.45)
                      : selected
                      ? t.onBrand
                      : t.ink,
                  weight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
