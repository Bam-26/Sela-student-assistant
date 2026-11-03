import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../../../domain/entities/course.dart';
import '../../../domain/entities/expense.dart';
import '../../../domain/entities/item.dart' show WishKind;
import '../../../domain/entities/time_types.dart';
import '../../../domain/parsing/money_parser.dart';
import '../../../domain/parsing/parse_outcome.dart';
import '../../../domain/parsing/parse_result.dart';
import 'chip_editors.dart';
import 'wish_preview_chips.dart';

/// "Sela understood: Event · tomorrow 14:00 · A3-204" with the typed text
/// (recognised parts highlighted), editable chips and Save / Edit.
class ParsePreviewCard extends StatelessWidget {
  const ParsePreviewCard({
    super.key,
    required this.text,
    required this.result,
    required this.today,
    required this.courses,
    required this.onChanged,
    required this.onSave,
    required this.onClose,
    this.onEdit,
    this.notUnderstood = false,
    this.busy = false,
    this.problem,
    this.mood = SelaMood.day,
    this.currency = 'MYR',
  });

  final String text;
  final ParseResult result;
  final LocalDate today;
  final List<Course> courses;
  final ValueChanged<ParseResult> onChanged;
  final VoidCallback onSave;
  final VoidCallback onClose;
  final VoidCallback? onEdit;
  final bool notUnderstood;
  final bool busy;
  final ParseProblem? problem;
  final SelaMood mood;

  /// Currency of an expense that has none yet (the settings currency), e.g.
  /// after the type was switched to Expense.
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Material(
      key: const ValueKey('previewCard'),
      color: t.surface,
      elevation: 3,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: t.line),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          SelaSpacing.lg,
          SelaSpacing.sm,
          SelaSpacing.xs,
          SelaSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                SelaMascot(
                  mood: mood,
                  size: SelaMascotSize.inline,
                  animate: false,
                ),
                const SizedBox(width: SelaSpacing.sm),
                Expanded(
                  child: Text(
                    busy ? l10n.inputThinking : l10n.inputUnderstood,
                    style: textTheme.labelLarge?.copyWith(color: t.inkMuted),
                  ),
                ),
                if (result.origin == ParseOrigin.ai)
                  Chip(
                    label: Text(l10n.inputViaAi),
                    visualDensity: VisualDensity.compact,
                  ),
                IconButton(
                  key: const ValueKey('previewClose'),
                  tooltip: l10n.inputClose,
                  visualDensity: VisualDensity.compact,
                  onPressed: onClose,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: SelaSpacing.md),
              child: Text.rich(
                highlightSpans(text, result.matchedSpans, t),
                key: const ValueKey('previewText'),
                style: textTheme.bodyMedium?.copyWith(color: t.inkMuted),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (notUnderstood)
              Padding(
                padding: const EdgeInsets.only(top: SelaSpacing.xs),
                child: Text(
                  l10n.inputNotUnderstood,
                  key: const ValueKey('previewNotUnderstood'),
                  style: textTheme.bodySmall?.copyWith(color: t.warning),
                ),
              ),
            if (problem case final p?)
              Padding(
                padding: const EdgeInsets.only(top: SelaSpacing.xs),
                child: Text(
                  problemText(l10n, p),
                  key: const ValueKey('previewProblem'),
                  style: textTheme.bodySmall?.copyWith(color: t.danger),
                ),
              ),
            const SizedBox(height: SelaSpacing.sm),
            _PreviewChips(
              result: result,
              today: today,
              courses: courses,
              currency: currency,
              onChanged: onChanged,
            ),
            const SizedBox(height: SelaSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (onEdit != null)
                  TextButton(
                    key: const ValueKey('previewEdit'),
                    onPressed: onEdit,
                    child: Text(l10n.actionEdit),
                  ),
                const SizedBox(width: SelaSpacing.sm),
                FilledButton(
                  key: const ValueKey('previewSave'),
                  onPressed: busy ? null : onSave,
                  child: Text(l10n.actionSave),
                ),
                const SizedBox(width: SelaSpacing.md),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// [text] with the recognised parts in brand color on a soft background.
TextSpan highlightSpans(String text, List<MatchedSpan> spans, SelaTokens t) {
  final children = <InlineSpan>[];
  var at = 0;
  final sorted = [...spans]..sort((a, b) => a.start.compareTo(b.start));
  for (final s in sorted) {
    if (s.start < at || s.end > text.length) continue;
    if (s.start > at) children.add(TextSpan(text: text.substring(at, s.start)));
    children.add(
      TextSpan(
        text: text.substring(s.start, s.end),
        style: TextStyle(
          color: t.brand,
          backgroundColor: t.brandSoft,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    at = s.end;
  }
  if (at < text.length) children.add(TextSpan(text: text.substring(at)));
  return TextSpan(children: children);
}

class _PreviewChips extends StatelessWidget {
  const _PreviewChips({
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

    Widget chip(String key, IconData icon, String label, VoidCallback onTap) =>
        ActionChip(
          key: ValueKey('chip-$key'),
          avatar: Icon(icon, size: 18),
          label: Text(label),
          onPressed: onTap,
        );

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

    String timeLabel() {
      final s = r.start;
      if (s == null) return l10n.chipAddTime;
      final e = r.end;
      return e == null ? MinutesOfDay.format(s) : Fmt.timeRange(s, e);
    }

    return Wrap(
      spacing: SelaSpacing.sm,
      runSpacing: SelaSpacing.xs,
      children: [
        chip('type', parseTypeIcon(type), parseTypeLabel(l10n, type), () async {
          final picked = await pickOne<ParseType>(
            context,
            title: l10n.labelType,
            values: ParseType.values,
            current: type,
            label: (v) => parseTypeLabel(l10n, v),
            icon: parseTypeIcon,
            keyOf: (v) => v.name,
          );
          if (picked != null) onChanged(r.copyWith(type: picked));
        }),
        chip('title', Icons.title, r.title.isEmpty ? '…' : r.title, () async {
          final title = await askText(
            context,
            title: l10n.labelTitle,
            initial: r.title,
          );
          if (title != null) onChanged(r.copyWith(title: title.trim()));
        }),
        if (dated)
          chip('date', Icons.today_outlined, dateLabel(), () async {
            final initial = (r.date ?? today).toDateTime();
            final picked = await showDatePicker(
              context: context,
              initialDate: initial,
              firstDate: DateTime(today.year - 1),
              lastDate: DateTime(today.year + 2),
            );
            if (picked != null) {
              onChanged(r.copyWith(date: LocalDate.fromDateTime(picked)));
            }
          }),
        if (timed)
          chip('time', Icons.schedule, timeLabel(), () async {
            final picked = await pickTimes(context, start: r.start, end: r.end);
            if (picked != null) {
              onChanged(r.copyWith(start: picked.start, end: picked.end));
            }
          }),
        if (r.estimateMinutes case final m? when !type.isMoney)
          Chip(
            key: const ValueKey('chip-estimate'),
            avatar: const Icon(Icons.timelapse, size: 18),
            label: Text(l10n.chipEstimate(Fmt.duration(l10n, m))),
          ),
        if (type == ParseType.someday)
          ...wishPreviewChips(
            context,
            result: r,
            currency: currency,
            onChanged: onChanged,
            chip: chip,
          ),
        if (timed ||
            r.venue != null ||
            (type == ParseType.someday &&
                r.effectiveWishKind == WishKind.activity))
          chip(
            'venue',
            Icons.place_outlined,
            r.venue ?? l10n.chipAddVenue,
            () async {
              final venue = await askText(
                context,
                title: l10n.labelPlace,
                initial: r.venue ?? '',
              );
              if (venue != null) {
                final v = venue.trim();
                onChanged(r.copyWith(venue: v.isEmpty ? null : v));
              }
            },
          ),
        if (classType || course != null)
          chip(
            'course',
            Icons.class_outlined,
            course?.code ?? l10n.chipPickCourse,
            () async {
              final id = await pickCourse(context, courses, r.courseId);
              if (id != null) {
                onChanged(r.copyWith(courseId: id.isEmpty ? null : id));
              }
            },
          ),
        if (type.isMoney) ..._moneyChips(context, l10n, chip),
      ],
    );
  }

  List<Widget> _moneyChips(
    BuildContext context,
    AppLocalizations l10n,
    Widget Function(String, IconData, String, VoidCallback) chip,
  ) {
    final r = result;
    final currency = r.wishPriceCurrency ?? this.currency;
    final amount = r.wishPriceMinor;
    final category = r.category ?? ExpenseCategory.other;
    return [
      chip(
        'amount',
        Icons.payments_outlined,
        amount == null ? l10n.chipAddAmount : formatMoney(amount, currency),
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
      if (r.type == ParseType.expense)
        chip(
          'category',
          Icons.sell_outlined,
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
    ];
  }
}
