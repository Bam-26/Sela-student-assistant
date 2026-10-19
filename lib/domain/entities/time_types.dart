import 'package:equatable/equatable.dart';

/// A calendar date without time or time zone (the user's local date).
///
/// Use this for anything that is "a day" (class exception dates, semester
/// start, suggestion feedback) so time-of-day and DST never leak in.
class LocalDate extends Equatable implements Comparable<LocalDate> {
  const LocalDate(this.year, this.month, this.day);

  /// The local calendar date of [dateTime] (time part dropped).
  factory LocalDate.fromDateTime(DateTime dateTime) =>
      LocalDate(dateTime.year, dateTime.month, dateTime.day);

  /// Parses `YYYY-MM-DD`. Throws [FormatException] on bad input.
  factory LocalDate.parse(String iso) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(iso.trim());
    if (match == null) throw FormatException('Not a YYYY-MM-DD date', iso);
    final date = LocalDate(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
    final normalized = date.toDateTime();
    if (normalized.month != date.month || normalized.day != date.day) {
      throw FormatException('Invalid calendar date', iso);
    }
    return date;
  }

  final int year;
  final int month;
  final int day;

  /// Midnight (local) at the start of this date, or [minutes] after it.
  DateTime toDateTime([int minutes = 0]) =>
      DateTime(year, month, day, minutes ~/ 60, minutes % 60);

  /// ISO weekday: 1 = Monday … 7 = Sunday.
  int get weekday => toDateTime().weekday;

  /// Calendar arithmetic (DST-safe: works on calendar fields, not hours).
  LocalDate addDays(int days) =>
      LocalDate.fromDateTime(DateTime(year, month, day + days));

  /// Whole days from [other] to this date (positive when this is later).
  int differenceInDays(LocalDate other) => DateTime.utc(
    year,
    month,
    day,
  ).difference(DateTime.utc(other.year, other.month, other.day)).inDays;

  /// The Monday of this date's (ISO) week.
  LocalDate get mondayOfWeek => addDays(1 - weekday);

  bool isBefore(LocalDate other) => compareTo(other) < 0;
  bool isAfter(LocalDate other) => compareTo(other) > 0;

  @override
  int compareTo(LocalDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  /// `YYYY-MM-DD`.
  String toIso() =>
      '${year.toString().padLeft(4, '0')}-${_two(month)}-${_two(day)}';

  @override
  List<Object?> get props => [year, month, day];

  @override
  String toString() => toIso();
}

/// Helpers for minutes since local midnight (0 … 1440), the unit used for
/// class times, active hours and briefing times.
abstract final class MinutesOfDay {
  static const int perDay = 24 * 60;

  /// Builds a minutes-of-day value from hour and minute.
  static int of(int hour, [int minute = 0]) => hour * 60 + minute;

  /// Minutes since midnight of [dateTime].
  static int fromDateTime(DateTime dateTime) =>
      dateTime.hour * 60 + dateTime.minute;

  /// `HH:mm` (24 h). 1440 is shown as `24:00`.
  static String format(int minutes) =>
      '${_two(minutes ~/ 60)}:${_two(minutes % 60)}';

  /// Parses `H:mm` / `HH:mm`. Throws [FormatException] on bad input.
  static int parse(String text) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(text.trim());
    if (match == null) throw FormatException('Not a HH:mm time', text);
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (hour > 24 || minute > 59 || (hour == 24 && minute > 0)) {
      throw FormatException('Time out of range', text);
    }
    return of(hour, minute);
  }
}

String _two(int n) => n.toString().padLeft(2, '0');
