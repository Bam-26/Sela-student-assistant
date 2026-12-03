import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../domain/entities/task_repeat.dart';

String repeatSummary(BuildContext context, TaskRepeat? rule) {
  final l10n = AppLocalizations.of(context);
  if (rule == null) return l10n.repeatNone;
  final summary = switch (rule.kind) {
    RepeatKind.daily => l10n.repeatDailySummary(rule.interval),
    RepeatKind.weekdays => l10n.repeatWeekdays,
    RepeatKind.weekly => l10n.repeatWeeklySummary(
      rule.interval,
      (rule.weekdays.toSet().toList()..sort())
          .map((d) => Fmt.weekday(context, d))
          .join(', '),
    ),
    RepeatKind.monthly => l10n.repeatMonthlySummary(
      rule.interval,
      rule.anchor.day,
    ),
  };
  return rule.until == null
      ? summary
      : '$summary · ${l10n.repeatLastDate}: ${Fmt.date(context, rule.until!)}';
}
