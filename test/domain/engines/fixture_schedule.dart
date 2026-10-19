import 'package:sela/domain/entities/class_session.dart';
import 'package:sela/domain/entities/course.dart';
import 'package:sela/domain/entities/semester.dart';
import 'package:sela/domain/entities/time_types.dart';

/// The real schedule from `test/fixtures/xmum_timetable_202609.expected.json`,
/// built by hand (the importer arrives in a later increment).
abstract final class FixtureSchedule {
  /// Monday 7 September 2026 = week 1.
  static const semester = Semester(
    id: 'sem-202609',
    name: 'September 2026',
    week1Monday: LocalDate(2026, 9, 7),
    isActive: true,
  );

  static const swe403 = Course(
    id: 'c-swe403',
    code: 'SWE403',
    title: 'Technology and Application of Internet of Things',
    lecturer: 'Venantius Kumar A/L Sevamalai',
    colorIndex: 0,
    isElective: true,
  );
  static const swe401 = Course(
    id: 'c-swe401',
    code: 'SWE401',
    title: 'Programming Elective II (3)',
    lecturer: 'Nahar Lutfun',
    colorIndex: 1,
    isElective: true,
  );
  static const swe402 = Course(
    id: 'c-swe402',
    code: 'SWE402',
    title: 'Data Mining',
    lecturer: 'Teo Bee Guan',
    colorIndex: 2,
    isElective: true,
  );
  static const swe405 = Course(
    id: 'c-swe405',
    code: 'SWE405',
    title: 'Virtual Reality Technology and Application',
    lecturer: 'Azmi Bin Mohd Yusof',
    colorIndex: 3,
    isElective: true,
  );
  static const swe407 = Course(
    id: 'c-swe407',
    code: 'SWE407',
    title: 'Software Engineering Academic Project',
    lecturer: 'Yoong Kooi Kuan',
    colorIndex: 4,
  );

  static const courses = [swe403, swe401, swe402, swe405, swe407];

  static ClassSession _s(
    String id,
    Course course,
    int weekday,
    String start,
    String end,
    String? venue,
  ) => ClassSession(
    id: id,
    courseId: course.id,
    semesterId: 'sem-202609',
    weekday: weekday,
    startMinutes: MinutesOfDay.parse(start),
    endMinutes: MinutesOfDay.parse(end),
    venue: venue,
  );

  static final monSwe403 = _s('s1', swe403, 1, '08:00', '10:00', 'A4#111');
  static final tueSwe401 = _s('s2', swe401, 2, '08:00', '09:00', 'A5#G08');
  static final wedSwe402 = _s('s3', swe402, 3, '19:00', '21:00', 'A3#602');
  static final thuSwe401 = _s('s4', swe401, 4, '08:00', '10:00', 'A1#G11');
  static final thuSwe405 = _s('s5', swe405, 4, '15:00', '18:00', 'A1#105');
  static final friSwe403 = _s('s6', swe403, 5, '11:00', '12:00', 'A1#102');
  static final friSwe402 = _s('s7', swe402, 5, '20:00', '21:00', 'A1#102');
  static final satSwe407 = _s('s8', swe407, 6, '09:00', '15:00', null);

  static final sessions = [
    monSwe403,
    tueSwe401,
    wedSwe402,
    thuSwe401,
    thuSwe405,
    friSwe403,
    friSwe402,
    satSwe407,
  ];

  /// Week [week] (no breaks), ISO [weekday].
  static LocalDate day(int week, int weekday) =>
      semester.week1Monday.addDays((week - 1) * 7 + weekday - 1);
}
