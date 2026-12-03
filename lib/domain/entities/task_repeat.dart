import 'package:equatable/equatable.dart';

import 'time_types.dart';

enum RepeatKind { daily, weekdays, weekly, monthly }

/// A bounded, calendar-based rule. Anchor retains the original monthly
/// day (31 Jan → 28 Feb → 31 Mar) and the phase of multi-week rules.
class TaskRepeat extends Equatable {
  const TaskRepeat({
    required this.kind,
    required this.anchor,
    this.interval = 1,
    this.weekdays = const [],
    this.until,
  });

  factory TaskRepeat.fromJson(Map<String, Object?> json) {
    final kind = RepeatKind.values.asNameMap()[json['kind']];
    final interval = json['interval'] ?? 1;
    final days = json['weekdays'] ?? const <Object?>[];
    if (kind == null ||
        interval is! int ||
        interval < 1 ||
        interval > 12 ||
        days is! List<Object?> ||
        days.length > 7 ||
        days.any((d) => d is! int || d < 1 || d > 7)) {
      throw const FormatException('Invalid repeat rule');
    }
    final rule = TaskRepeat(
      kind: kind,
      anchor: LocalDate.parse(json['anchor'] as String),
      interval: interval,
      weekdays: List<int>.unmodifiable(
        days.cast<int>().toSet().toList()..sort(),
      ),
      until: json['until'] == null
          ? null
          : LocalDate.parse(json['until'] as String),
    );
    if (!rule.isValid) throw const FormatException('Invalid repeat dates');
    return rule;
  }

  final RepeatKind kind;
  final LocalDate anchor;
  final int interval;
  final List<int> weekdays;
  final LocalDate? until;

  bool get isValid =>
      interval >= 1 &&
      interval <= 12 &&
      anchor.year >= 1 &&
      anchor.year <= 9999 &&
      anchor.month >= 1 &&
      anchor.month <= 12 &&
      anchor.day >= 1 &&
      anchor.day <= DateTime(anchor.year, anchor.month + 1, 0).day &&
      (until == null || (until!.year <= 9999 && !until!.isBefore(anchor))) &&
      (kind != RepeatKind.weekly ||
          (weekdays.isNotEmpty &&
              weekdays.length <= 7 &&
              weekdays.every((d) => d >= 1 && d <= 7)));

  TaskRepeat reanchor(LocalDate date) => TaskRepeat(
    kind: kind,
    anchor: date,
    interval: interval,
    weekdays: weekdays,
    until: until,
  );

  /// First matching day at/after [from]. Constant work even for old rules;
  /// no expanding missed occurrences into thousands of database records.
  LocalDate? onOrAfter(LocalDate from) {
    if (!isValid) return null;
    final start = from.isBefore(anchor) ? anchor : from;
    LocalDate day;
    switch (kind) {
      case RepeatKind.daily:
        final distance = start.differenceInDays(anchor);
        day = anchor.addDays(
          ((distance + interval - 1) ~/ interval) * interval,
        );
      case RepeatKind.weekdays:
        day = start;
        while (day.weekday > 5) {
          day = day.addDays(1);
        }
      case RepeatKind.weekly:
        var week =
            start.mondayOfWeek.differenceInDays(anchor.mondayOfWeek) ~/ 7;
        if (week % interval != 0) week += interval - week % interval;
        var monday = anchor.mondayOfWeek.addDays(week * 7);
        final sorted = weekdays.toSet().toList()..sort();
        LocalDate? found;
        for (final weekday in sorted) {
          final candidate = monday.addDays(weekday - 1);
          if (!candidate.isBefore(start)) {
            found = candidate;
            break;
          }
        }
        if (found == null) {
          monday = monday.addDays(interval * 7);
          found = monday.addDays(sorted.first - 1);
        }
        day = found;
      case RepeatKind.monthly:
        final distance =
            (start.year - anchor.year) * 12 + start.month - anchor.month;
        var months = ((distance + interval - 1) ~/ interval) * interval;
        LocalDate at(int offset) {
          final month = DateTime(anchor.year, anchor.month + offset, 1);
          final last = DateTime(month.year, month.month + 1, 0).day;
          return LocalDate(month.year, month.month, anchor.day.clamp(1, last));
        }
        day = at(months);
        if (day.isBefore(start)) {
          months += interval;
          day = at(months);
        }
    }
    if (day.year > 9999 || (until != null && day.isAfter(until!))) return null;
    return day;
  }

  LocalDate? after(LocalDate day) => onOrAfter(day.addDays(1));

  Map<String, Object?> toJson() => {
    'kind': kind.name,
    'anchor': anchor.toIso(),
    'interval': interval,
    'weekdays': weekdays,
    'until': until?.toIso(),
  };

  @override
  List<Object?> get props => [kind, anchor, interval, weekdays, until];
}
