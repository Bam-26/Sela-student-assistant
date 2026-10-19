import '../entities/time_types.dart';

/// The weeks (Monday first) shown for [month] of [year]: each row has 7
/// dates; the first row starts on the Monday on or before the 1st, the last
/// row ends on the Sunday on or after the last day. Leading/trailing dates
/// belong to the neighbouring months. A month spans 4–6 rows.
List<List<LocalDate>> monthGrid(int year, int month) {
  final first = LocalDate(year, month, 1);
  // Day 0 of the next month = the last day of this one.
  final lastDay = LocalDate.fromDateTime(DateTime(year, month + 1, 0));
  final rows = <List<LocalDate>>[];
  for (
    var monday = first.mondayOfWeek;
    !monday.isAfter(lastDay);
    monday = monday.addDays(7)
  ) {
    rows.add([for (var d = 0; d < 7; d++) monday.addDays(d)]);
  }
  return rows;
}

/// Month pages are counted from January 2000 (index 0).
const int calendarBaseYear = 2000;

/// The page index of [year]/[month] (see [calendarBaseYear]).
int monthIndex(int year, int month) =>
    (year - calendarBaseYear) * 12 + month - 1;

/// The (year, month) of month page [index].
(int, int) monthOfIndex(int index) =>
    (calendarBaseYear + index ~/ 12, index % 12 + 1);

/// Monday 3 Jan 2000: week page 0.
const LocalDate calendarBaseMonday = LocalDate(2000, 1, 3);

/// The page index of the week containing [date].
int weekIndex(LocalDate date) =>
    date.mondayOfWeek.differenceInDays(calendarBaseMonday) ~/ 7;

/// The Monday of week page [index].
LocalDate mondayOfIndex(int index) => calendarBaseMonday.addDays(index * 7);
