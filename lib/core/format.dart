import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../domain/entities/time_types.dart';

/// Locale-aware display helpers shared by screens.
abstract final class Fmt {
  static String _locale(BuildContext context) =>
      Localizations.localeOf(context).toLanguageTag();

  /// ISO weekday (1 = Monday) → "Mon" / "Monday" in the UI language.
  static String weekday(
    BuildContext context,
    int weekday, {
    bool short = true,
  }) {
    // 2024-01-01 was a Monday.
    final date = DateTime(2024, 1, weekday);
    final locale = _locale(context);
    return (short ? DateFormat.E(locale) : DateFormat.EEEE(locale)).format(
      date,
    );
  }

  /// "Mon 21 Sep" style date.
  static String date(BuildContext context, LocalDate date) =>
      DateFormat.MMMEd(_locale(context)).format(date.toDateTime());

  /// `08:00–10:00`.
  static String timeRange(int start, int end) =>
      '${MinutesOfDay.format(start)}–${MinutesOfDay.format(end)}';

  /// Weekday names joined in the UI language ("Saturday", "Saturday, Sunday").
  static String weekdayList(BuildContext context, Iterable<int> days) =>
      days.map((d) => weekday(context, d, short: false)).join(', ');
}
