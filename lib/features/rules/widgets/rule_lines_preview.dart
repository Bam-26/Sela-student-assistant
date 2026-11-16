import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../domain/entities/rule.dart';
import '../../../domain/entities/time_types.dart';

/// The rules note line by line (rendered markdown), each understood line
/// followed by ✓ chips saying what Sela took from it.
class RuleLinesPreview extends StatelessWidget {
  const RuleLinesPreview({
    super.key,
    required this.markdown,
    required this.rules,
  });

  final String markdown;
  final ExtractedRules rules;

  @override
  Widget build(BuildContext context) {
    final raw = markdown.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final line in rules.lines)
          Padding(
            key: ValueKey('ruleLine${line.index}'),
            padding: const EdgeInsets.only(bottom: SelaSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MarkdownBody(data: raw[line.index].trim()),
                if (line.understood) ...[
                  const SizedBox(height: SelaSpacing.xs),
                  Wrap(
                    spacing: SelaSpacing.xs,
                    runSpacing: SelaSpacing.xs,
                    children: [
                      for (final r in line.rules)
                        UnderstoodChip(label: describeRule(context, r)),
                    ],
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// "Min 2h for: paper, report" etc.
String describeRule(BuildContext context, Rule rule) {
  final l10n = AppLocalizations.of(context);
  return switch (rule) {
    MinBlockRule(:final keywords, :final minutes) => l10n.ruleMinBlock(
      Fmt.duration(l10n, minutes),
      keywords.join(', '),
    ),
    // 61 comes from "only 1 hour" (gaps ≤ 60): say it that way.
    NoMealUnderRule(:final minutes) when minutes % 5 == 1 =>
      l10n.ruleNoMealUpTo(Fmt.duration(l10n, minutes - 1)),
    NoMealUnderRule(:final minutes) => l10n.ruleNoMealUnder(
      Fmt.duration(l10n, minutes),
    ),
    QuietAfterRule(:final minutes) => l10n.ruleQuietAfter(
      MinutesOfDay.format(minutes),
    ),
    QuietBeforeRule(:final minutes) => l10n.ruleQuietBefore(
      MinutesOfDay.format(minutes),
    ),
  };
}

/// A small success-tinted label with a check mark, edged like a stamp.
class UnderstoodChip extends StatelessWidget {
  const UnderstoodChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.success.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(SelaRadii.pill),
        border: Border.all(color: t.success, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: SelaSpacing.sm,
          vertical: 3,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check, size: 14, color: t.success),
            const SizedBox(width: SelaSpacing.xs),
            Flexible(
              child: Text(label, style: Theme.of(context).textTheme.labelSmall),
            ),
          ],
        ),
      ),
    );
  }
}
