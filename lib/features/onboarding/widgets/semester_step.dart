import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../../../domain/engines/week_list.dart';
import '../../../domain/entities/semester.dart';
import 'onboarding_step.dart';

/// Screen 3: when the semester starts, how long it is (name and break weeks
/// under "More"), and the timetable options passed as [timetable].
class SemesterStep extends StatefulWidget {
  const SemesterStep({
    super.key,
    required this.mood,
    required this.initial,
    required this.onChanged,
    required this.timetable,
  });

  final SelaMood mood;
  final Semester initial;
  final ValueChanged<Semester> onChanged;
  final Widget timetable;

  @override
  State<SemesterStep> createState() => _SemesterStepState();
}

class _SemesterStepState extends State<SemesterStep> {
  /// Below this width (in unscaled dp) date and weeks are stacked.
  static const _rowMinWidth = 300.0;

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
    return OnboardingStep(
      title: l10n.onbSemesterTitle,
      mood: widget.mood,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _dateAndWeeks(l10n),
          const SizedBox(height: SelaSpacing.sm),
          _more(l10n),
          const SizedBox(height: SelaSpacing.lg),
          OnboardingQuestion(
            label: l10n.onbTimetableLabel,
            child: widget.timetable,
          ),
        ],
      ),
    );
  }

  Widget _dateAndWeeks(AppLocalizations l10n) {
    final date = DateField(
      key: const ValueKey('semesterWeek1'),
      label: l10n.semesterWeek1,
      date: _value.week1Monday,
      centered: true,
      selectable: (d) => d.weekday == DateTime.monday,
      onChanged: (d) => _set(_value.copyWith(week1Monday: d.mondayOfWeek)),
    );
    final weeks = _weeksStepper(l10n);
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        if (constraints.maxWidth / scale < _rowMinWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              date,
              const SizedBox(height: SelaSpacing.md),
              weeks,
            ],
          );
        }
        return FieldPair(first: date, second: weeks);
      },
    );
  }

  Widget _weeksStepper(AppLocalizations l10n) {
    final count = _value.weekCount;
    return LabeledBox(
      key: const ValueKey('semesterWeekCount'),
      label: l10n.semesterWeeks,
      centered: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: l10n.semesterWeeksFewer,
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: count > 1
                ? () => _set(_value.copyWith(weekCount: count - 1))
                : null,
          ),
          Flexible(
            child: Text(
              '$count',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          IconButton(
            tooltip: l10n.semesterWeeksMore,
            icon: const Icon(Icons.add_circle_outline),
            onPressed: count < 30
                ? () => _set(_value.copyWith(weekCount: count + 1))
                : null,
          ),
        ],
      ),
    );
  }

  Widget _more(AppLocalizations l10n) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    // Outlined so it reads as something to open, not as a label.
    final outline = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(SelaRadii.block),
      side: BorderSide(color: SelaTokens.of(context).inkMuted),
    );
    return ExpansionTile(
      key: const ValueKey('semesterMore'),
      title: Text(l10n.onbMore),
      tilePadding: const EdgeInsets.symmetric(horizontal: SelaSpacing.md),
      childrenPadding: const EdgeInsets.fromLTRB(
        SelaSpacing.md,
        SelaSpacing.xs,
        SelaSpacing.md,
        SelaSpacing.md,
      ),
      shape: outline,
      collapsedShape: outline,
      maintainState: true,
      initiallyExpanded: _name.text.isNotEmpty || _breaks.text.isNotEmpty,
      expansionAnimationStyle: reduce ? AnimationStyle.noAnimation : null,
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
        const SizedBox(height: SelaSpacing.md),
        TextField(
          key: const ValueKey('semesterBreaks'),
          controller: _breaks,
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
