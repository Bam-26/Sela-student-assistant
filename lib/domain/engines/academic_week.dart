import '../entities/semester.dart';
import '../entities/time_types.dart';

/// Calendar-week index of [date] relative to the semester (1 = the week of
/// `week1Monday`), or null before the semester starts. Break weeks count.
int? calendarWeekIndex(LocalDate date, Semester s) {
  final days = date.differenceInDays(s.week1Monday);
  if (days < 0) return null;
  return days ~/ 7 + 1;
}

/// The academic (teaching) week of [date] in semester [s].
///
/// `week = floor((date - week1Monday) / 7) + 1`, minus the break weeks before
/// it. Break weeks themselves, dates before week 1 and dates after the last
/// teaching week give null.
int? academicWeek(LocalDate date, Semester s) {
  final calendarWeek = calendarWeekIndex(date, s);
  if (calendarWeek == null) return null;
  final breaks = s.breakWeeks.toSet();
  if (breaks.contains(calendarWeek)) return null;
  final breaksBefore = breaks.where((b) => b >= 1 && b < calendarWeek).length;
  final week = calendarWeek - breaksBefore;
  return week > s.weekCount ? null : week;
}

/// The date of ISO [weekday] (1 = Mon … 7 = Sun) in academic [week] of [s],
/// skipping break weeks. Inverse of [academicWeek].
///
/// Throws [RangeError] when [week] is not in `1..weekCount` or [weekday] is
/// not in `1..7`.
LocalDate dateOf(int week, int weekday, Semester s) {
  RangeError.checkValueInInterval(week, 1, s.weekCount, 'week');
  RangeError.checkValueInInterval(weekday, 1, 7, 'weekday');
  final breaks = s.breakWeeks.toSet();
  var teaching = 0;
  var calendarWeek = 0;
  while (teaching < week) {
    calendarWeek++;
    if (!breaks.contains(calendarWeek)) teaching++;
  }
  return s.week1Monday.addDays((calendarWeek - 1) * 7 + weekday - 1);
}

/// The last calendar date (Sunday) of the semester's final teaching week.
LocalDate semesterLastDay(Semester s) => dateOf(s.weekCount, 7, s);
