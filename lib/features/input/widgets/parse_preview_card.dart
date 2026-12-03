import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../../../core/widgets/stempel.dart';
import '../../../domain/entities/course.dart';
import '../../../domain/entities/time_types.dart';
import '../../../domain/parsing/parse_outcome.dart';
import '../../../domain/parsing/parse_result.dart';
import '../../../domain/parsing/past_check.dart';
import 'chip_editors.dart';
import 'preview_fields.dart';
import 'type_picker_sheet.dart';

/// "What I understood" as a boarding pass: a navy header, the type stamp
/// and title, a row of fields that each open their own picker, warnings,
/// then a torn-off stub with Edit and Save. The typed text stays in the
/// input field below, so the pass does not repeat it.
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
    this.now,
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

  /// The current time, to warn about a moment that has already passed.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final r = result;
    return Material(
      key: const ValueKey('previewCard'),
      color: t.surface,
      borderRadius: BorderRadius.circular(SelaRadii.pill),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _Header(
            title: busy ? l10n.inputThinking : l10n.inputUnderstood,
            mood: mood,
            viaAi: r.origin == ParseOrigin.ai,
            onClose: onClose,
          ),
          _PerforatedSection(
            key: const ValueKey('previewHeaderPerforation'),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TypeAndTitle(result: r, onChanged: onChanged),
                PreviewFields(
                  result: r,
                  today: today,
                  courses: courses,
                  currency: currency,
                  onChanged: onChanged,
                ),
                if (r.cancelExisting) _Warning(text: l10n.inputCancelHint),
                if (notUnderstood)
                  _Warning(
                    key: const ValueKey('previewNotUnderstood'),
                    text: l10n.inputNotUnderstood,
                  ),
                if (_pastText(l10n) case final past?)
                  _Warning(key: const ValueKey('previewPast'), text: past),
                if (problem case final p?)
                  _Warning(
                    key: const ValueKey('previewProblem'),
                    text: problemText(l10n, p),
                  ),
              ],
            ),
          ),
          _PerforatedSection(
            key: const ValueKey('previewFooterPerforation'),
            bottom: true,
            child: ColoredBox(
              color: t.surfaceAlt,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SelaSpacing.lg,
                  vertical: SelaSpacing.md,
                ),
                child: Row(
                  children: [
                    if (onEdit != null) ...[
                      Expanded(
                        child: OutlinedButton(
                          key: const ValueKey('previewEdit'),
                          onPressed: onEdit,
                          child: Text(l10n.actionEdit),
                        ),
                      ),
                      const SizedBox(width: SelaSpacing.sm),
                    ],
                    Expanded(
                      child: FilledButton(
                        key: const ValueKey('previewSave'),
                        onPressed: busy ? null : onSave,
                        child: Text(
                          r.cancelExisting
                              ? l10n.actionConfirm
                              : l10n.actionSave,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

extension on ParsePreviewCard {
  String? _pastText(AppLocalizations l10n) {
    final n = now;
    if (n == null) return null;
    return switch (pastKind(result, n)) {
      PastKind.earlierToday => l10n.previewPastToday(
        MinutesOfDay.format(result.start!),
      ),
      PastKind.earlierDay => l10n.previewPastDay,
      null => null,
    };
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.mood,
    required this.viaAi,
    required this.onClose,
  });

  final String title;
  final SelaMood mood;
  final bool viaAi;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    return ColoredBox(
      color: t.chrome,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          SelaSpacing.md,
          SelaSpacing.xs,
          SelaSpacing.xs,
          SelaSpacing.xs,
        ),
        child: Row(
          children: [
            SelaMascot(mood: mood, size: SelaMascotSize.inline, animate: false),
            const SizedBox(width: SelaSpacing.sm),
            Expanded(
              child: Text(
                title,
                style: SelaType.display(17, color: t.onChrome),
              ),
            ),
            if (viaAi)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: t.sunny, width: 1.5),
                  borderRadius: BorderRadius.circular(SelaRadii.pill),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Text(
                    l10n.inputViaAi,
                    style: SelaType.display(12, color: t.sunny, tracking: 1),
                  ),
                ),
              ),
            IconButton(
              key: const ValueKey('previewClose'),
              tooltip: l10n.inputClose,
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              color: t.onChrome,
              onPressed: onClose,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}

/// Wrapping title on the left and a tilted, editable type stamp on the right.
class _TypeAndTitle extends StatelessWidget {
  const _TypeAndTitle({required this.result, required this.onChanged});

  final ParseResult result;
  final ValueChanged<ParseResult> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final r = result;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SelaSpacing.md,
        SelaSpacing.sm,
        SelaSpacing.md,
        SelaSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: InkWell(
              key: const ValueKey('chip-title'),
              borderRadius: BorderRadius.circular(SelaRadii.pill),
              onTap: () async {
                final title = await askText(
                  context,
                  title: l10n.labelTitle,
                  initial: r.title,
                );
                if (title != null) onChanged(r.copyWith(title: title.trim()));
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: SelaSpacing.sm),
                  child: Text(
                    r.title.isEmpty ? '…' : r.title,
                    style: SelaType.display(24, color: t.ink, height: 1.17),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: SelaSpacing.sm),
          InkWell(
            key: const ValueKey('chip-type'),
            borderRadius: BorderRadius.circular(SelaRadii.pill),
            onTap: () async {
              final picked = await pickParseType(context, r.type);
              if (picked != null) onChanged(r.copyWith(type: picked));
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44, maxWidth: 120),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.all(SelaSpacing.xs),
                  child: Transform.rotate(
                    angle: -0.035,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: t.danger, width: 1.5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        child: Text(
                          parseTypeLabel(l10n, r.type),
                          style: SelaType.display(
                            14,
                            color: t.danger,
                            tracking: .6,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Paint notches after the section so neither adjoining fill covers them.
class _PerforatedSection extends StatelessWidget {
  const _PerforatedSection({
    super.key,
    required this.child,
    this.bottom = false,
  });
  final Widget child;
  final bool bottom;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final side = BorderSide(color: t.ink, width: 1.25);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              left: side,
              right: side,
              bottom: bottom ? side : BorderSide.none,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1.25),
            child: child,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 1.5,
          child: CustomPaint(painter: PerforationPainter(color: t.line)),
        ),
        for (final left in [true, false])
          Positioned(
            top: -8,
            left: left ? -8 : null,
            right: left ? null : -8,
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: t.background,
                    shape: BoxShape.circle,
                    border: Border.all(color: t.ink, width: 1.25),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// "! I'm not sure what you meant…" on its own ruled line.
class _Warning extends StatelessWidget {
  const _Warning({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final style = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: t.danger,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.line, width: 1.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: SelaSpacing.md,
          vertical: SelaSpacing.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('!', style: style),
            const SizedBox(width: SelaSpacing.sm),
            Expanded(child: Text(text, style: style)),
          ],
        ),
      ),
    );
  }
}
