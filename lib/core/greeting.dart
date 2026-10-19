import 'l10n/app_localizations.dart';

/// Part of the day used for Sela's greeting.
enum DayPeriod {
  morning, // 05:00–10:59
  afternoon, // 11:00–14:59
  evening, // 15:00–18:59
  night; // 19:00–04:59

  static DayPeriod forTime(DateTime time) {
    final h = time.hour;
    if (h >= 5 && h < 11) return DayPeriod.morning;
    if (h >= 11 && h < 15) return DayPeriod.afternoon;
    if (h >= 15 && h < 19) return DayPeriod.evening;
    return DayPeriod.night;
  }
}

/// Localized greeting for [time], personalised when [name] is non-empty.
String greetingFor(AppLocalizations l10n, DateTime time, {String? name}) {
  final period = DayPeriod.forTime(time);
  final n = name?.trim() ?? '';
  if (n.isEmpty) {
    return switch (period) {
      DayPeriod.morning => l10n.greetingMorning,
      DayPeriod.afternoon => l10n.greetingAfternoon,
      DayPeriod.evening => l10n.greetingEvening,
      DayPeriod.night => l10n.greetingNight,
    };
  }
  return switch (period) {
    DayPeriod.morning => l10n.greetingMorningNamed(n),
    DayPeriod.afternoon => l10n.greetingAfternoonNamed(n),
    DayPeriod.evening => l10n.greetingEveningNamed(n),
    DayPeriod.night => l10n.greetingNightNamed(n),
  };
}
