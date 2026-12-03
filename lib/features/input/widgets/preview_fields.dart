import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/sela_date_picker.dart';
import '../../../core/widgets/stempel.dart';
import '../../../domain/entities/course.dart';
import '../../../domain/entities/expense.dart';
import '../../../domain/entities/item.dart' show WishKind;
import '../../../domain/entities/time_types.dart';
import '../../../domain/parsing/money_parser.dart';
import '../../../domain/parsing/parse_result.dart';
import '../../items/widgets/repeat_sheet.dart';
import '../../items/widgets/repeat_summary.dart';
import 'chip_editors.dart';
import 'wish_preview_chips.dart';

/// One labelled field of the preview pass: `key` becomes `chip-<key>`, a
/// null value shows "+ Add", a null `onTap` makes it read-only.
typedef PreviewField = Widget Function(
  String key,
  String label,
  String? value,
  VoidCallback? onTap,
);

/// The preview pass's fields (date, time, place, amount…) in rows of three.
/// Each opens its own picker, so a field can be fixed without Edit.
class PreviewFields extends StatelessWidget {
  const PreviewFields({
    super.key,
    required this.result,
    required this.today,
    required this.courses,
    required this.currency,
    required this.onChanged,
  });

  final ParseResult result;
  final LocalDate today;
  final List<Course> courses;
  final String currency;
  final ValueChanged<ParseResult> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final r = result;
    final type = r.type;
    final dated = type != ParseType.note && type != ParseType.someday;
    final timed =
        type == ParseType.task ||
        type == ParseType.event ||
        type == ParseType.classExtra;
    final classType =
        type == ParseType.classExtra || type == ParseType.classCancel;
    final course = courses.where((c) => c.id == r.courseId).firstOrNull;

    Widget field(String key, String label, String? value, VoidCallback? tap) =>
        _FieldCell(fieldKey: key, label: label, value: value, onTap: tap);

    String dateLabel() {
      final d = r.date;
      if (d == null) {
        return type == ParseType.classCancel
            ? l10n.chipNextClass
            : l10n.chipNoDate;
      }
      if (d == today) return l10n.dueToday;
      if (d == today.addDays(1)) return l10n.dueTomorrow;
      return Fmt.date(context, d);
    }

    String? timeLabel() {
      final s = r.start;
      if (s == null) return null;
      final e = r.end;
      if (e != null && e > MinutesOfDay.perDay) {
        return '${Fmt.timeRange(s, e % MinutesOfDay.perDay)} (+${e ~/ MinutesOfDay.perDay})';
      }
      return e == null ? MinutesOfDay.format(s) : Fmt.timeRange(s, e);
    }

    final fields = <Widget>[
      if ((type == ParseType.task || type == ParseType.event) &&
          r.repeat != null)
        field(
          'repeat',
          l10n.repeatLabel,
          repeatSummary(context, r.repeat),
          () async {
            final picked = await showRepeatSheet(
              context,
              firstDate: r.date ?? today,
              initial: r.repeat,
            );
            if (picked != null) {
              onChanged(r.copyWith(repeat: picked.rule, repeatIssue: false));
            }
          },
        ),
      if (dated)
        field(
          'date',
          r.scheduleWork
              ? 'Work date'
              : type == ParseType.task
              ? l10n.previewFieldDue
              : l10n.labelDate,
          dateLabel(),
          () async {
            final picked = await showSelaDatePicker(
              context: context,
              initialDate: (r.date ?? today).toDateTime(),
              firstDate: DateTime(today.year - 1),
              lastDate: DateTime(today.year + 2),
            );
            if (picked != null) {
              final date = LocalDate.fromDateTime(picked);
              onChanged(
                r.copyWith(date: date, repeat: r.repeat?.reanchor(date)),
              );
            }
          },
        ),
      if (timed)
        field('time', l10n.previewFieldTime, timeLabel(), () async {
          if (type == ParseType.task && !r.scheduleWork) {
            final picked = await askTime24h(
              context,
              r.start ?? 17 * 60,
              title: Localizations.localeOf(context).languageCode == 'id'
                  ? 'Jam deadline'
                  : 'Deadline time',
            );
            if (picked != null) {
              onChanged(
                r.copyWith(
                  start: picked,
                  end: null,
                  dueAt: (r.date ?? today).toDateTime(picked),
                ),
              );
            }
            return;
          }
          final picked = await pickTimes(context, start: r.start, end: r.end);
          if (picked != null) {
            onChanged(r.copyWith(start: picked.start, end: picked.end));
          }
        }),
      if (type == ParseType.task
          ? (r.venue?.trim().isNotEmpty ?? false)
          : timed ||
                r.venue != null ||
                (type == ParseType.someday &&
                    r.effectiveWishKind == WishKind.activity))
        field('venue', l10n.labelPlace, r.venue, () async {
          final venue = await askText(
            context,
            title: l10n.labelPlace,
            initial: r.venue ?? '',
          );
          if (venue != null) {
            final v = venue.trim();
            onChanged(r.copyWith(venue: v.isEmpty ? null : v));
          }
        }),
      // Tasks and events can belong to a course, so the field is always there
      // for them: "+ Add" when none was found.
      if (classType ||
          course != null ||
          (courses.isNotEmpty &&
              (type == ParseType.task || type == ParseType.event)))
        field('course', l10n.previewFieldClass, course?.code, () async {
          final id = await pickCourse(context, courses, r.courseId);
          if (id != null) {
            onChanged(r.copyWith(courseId: id.isEmpty ? null : id));
          }
        }),
      if (type == ParseType.someday)
        ...wishPreviewChips(
          context,
          result: r,
          currency: currency,
          onChanged: onChanged,
          field: field,
        ),
      if (type.isMoney) ..._moneyFields(context, l10n, field),
    ];
    if (fields.isEmpty) return const SizedBox.shrink();
    return _FieldGrid(children: fields);
  }

  List<Widget> _moneyFields(
    BuildContext context,
    AppLocalizations l10n,
    PreviewField field,
  ) {
    final r = result;
    final currency = r.wishPriceCurrency ?? this.currency;
    final amount = r.wishPriceMinor;
    final category = r.category ?? ExpenseCategory.other;
    return [
      if (r.type == ParseType.expense)
        field(
          'category',
          l10n.labelCategory,
          categoryLabel(l10n, category),
          () async {
            final picked = await pickOne<ExpenseCategory>(
              context,
              title: l10n.labelCategory,
              values: ExpenseCategory.values,
              current: category,
              label: (c) => categoryLabel(l10n, c),
              keyOf: (c) => c.name,
            );
            if (picked != null) onChanged(r.copyWith(category: picked));
          },
        ),
      field(
        'amount',
        l10n.labelAmount,
        amount == null ? null : formatMoney(amount, currency),
        () async {
          final text = await askText(
            context,
            title: '${l10n.labelAmount} ($currency)',
            initial: amount == null
                ? ''
                : formatMoney(amount, currency).split(' ').last,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          );
          if (text == null) return;
          final minor = amountFromText(text, currency);
          if (minor != null) {
            onChanged(r.copyWith(amountMinor: minor, currency: currency));
          }
        },
      ),
    ];
  }
}

/// Rows of three cells with hairlines between them, like a boarding pass.
class _FieldGrid extends StatelessWidget {
  const _FieldGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i += 3)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const DashedLine(),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var j = i; j < i + 3; j++) ...[
                      if (j > i)
                        SizedBox(
                          width: 1.5,
                          child: CustomPaint(
                            painter: PerforationPainter(
                              color: t.line,
                              vertical: true,
                            ),
                          ),
                        ),
                      Expanded(
                        child: j < children.length
                            ? children[j]
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _FieldCell extends StatelessWidget {
  const _FieldCell({
    required this.fieldKey,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String fieldKey;
  final String label;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final v = value;
    return InkWell(
      key: ValueKey('chip-$fieldKey'),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SelaSpacing.md,
            vertical: SelaSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SelaType.display(11, color: t.inkMuted, tracking: 1.2),
              ),
              const SizedBox(height: 2),
              if (v != null)
                Text(
                  v,
                  maxLines: fieldKey == 'repeat' ? null : 2,
                  overflow: fieldKey == 'repeat'
                      ? TextOverflow.visible
                      : TextOverflow.ellipsis,
                  style: SelaType.display(16, color: t.ink, height: 1.1),
                )
              else
                Text(
                  l10n.previewAdd,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: t.brand,
                    decoration: TextDecoration.underline,
                    decorationColor: t.brand,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
