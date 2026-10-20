import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../domain/entities/time_types.dart';
import '../domain/parsing/money_parser.dart' show currencyDecimals;
import 'l10n/app_localizations.dart';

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

  /// "Saturday, October 24, 2026" style date, for screen-reader labels.
  static String longDate(BuildContext context, LocalDate date) =>
      DateFormat.yMMMMEEEEd(_locale(context)).format(date.toDateTime());

  /// `08:00–10:00`.
  static String timeRange(int start, int end) =>
      '${MinutesOfDay.format(start)}–${MinutesOfDay.format(end)}';

  /// Weekday names joined in the UI language ("Saturday", "Saturday, Sunday").
  static String weekdayList(BuildContext context, Iterable<int> days) =>
      days.map((d) => weekday(context, d, short: false)).join(', ');

  /// "2h", "1h 30m", "45m" (localized).
  static String duration(AppLocalizations l10n, int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return l10n.durationMinutes(m);
    if (m == 0) return l10n.durationHours(h);
    return l10n.durationHoursMinutes(h, m);
  }

  /// A date + optional time: "Fri 23 Oct 14:00".
  static String dateTime(BuildContext context, DateTime t) =>
      '${date(context, LocalDate.fromDateTime(t))} '
      '${MinutesOfDay.format(MinutesOfDay.fromDateTime(t))}';

  /// Minor units as money in the UI locale: "RM12.50", "Rp15.000".
  static String money(BuildContext context, int amountMinor, String currency) =>
      formatCurrency(_locale(context), amountMinor, currency);
}

/// Minor units as money via intl's currency symbols ("RM12.50" in `en`,
/// "Rp15.000" in `id`). Unknown (free-text) codes are used as the symbol.
String formatCurrency(String locale, int amountMinor, String currency) {
  final code = currency.trim().toUpperCase();
  final decimals = currencyDecimals(code);
  var scale = 1;
  for (var i = 0; i < decimals; i++) {
    scale *= 10;
  }
  final f = NumberFormat.simpleCurrency(
    locale: locale,
    name: code,
    decimalDigits: decimals,
  );
  return f.format(amountMinor / scale);
}
