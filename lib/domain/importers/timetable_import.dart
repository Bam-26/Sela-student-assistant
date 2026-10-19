import '../entities/class_session.dart';
import '../entities/course.dart';
import 'xmum_timetable_parser.dart';

/// What saving an imported timetable will write.
class TimetableImportPlan {
  const TimetableImportPlan({
    required this.courses,
    required this.sessions,
    required this.weekdays,
  });

  /// One course per code (existing courses with the same code are reused,
  /// keeping their id and color).
  final List<Course> courses;
  final List<ClassSession> sessions;

  /// Weekdays that have classes (to enable as study days).
  final Set<int> weekdays;
}

/// Maps parsed XMUM sessions to courses and sessions of [semesterId].
///
/// Courses are grouped by code; title/lecturer/elective come from the code's
/// first session. New courses get palette colors in order of first
/// appearance (sessions sorted by weekday, start), continuing after
/// [existingCourses] so colors don't collide. [newId] creates ids (the
/// domain layer has no uuid dependency).
TimetableImportPlan planTimetableImport(
  XmumParseResult result, {
  required String semesterId,
  required String Function() newId,
  List<Course> existingCourses = const [],
}) {
  final byCode = {for (final c in existingCourses) c.code.toUpperCase(): c};
  final courses = <String, Course>{};
  var nextColor = existingCourses.length;
  for (final s in result.sessions) {
    final key = s.code.toUpperCase();
    if (courses.containsKey(key)) continue;
    final existing = byCode[key];
    courses[key] = existing != null
        ? existing.copyWith(
            title: s.title,
            lecturer: s.lecturer ?? existing.lecturer,
            isElective: s.isElective,
          )
        : Course(
            id: newId(),
            code: s.code,
            title: s.title,
            lecturer: s.lecturer,
            colorIndex: nextColor++,
            isElective: s.isElective,
          );
  }
  final sessions = [
    for (final s in result.sessions)
      ClassSession(
        id: newId(),
        courseId: courses[s.code.toUpperCase()]!.id,
        semesterId: semesterId,
        weekday: s.weekday,
        startMinutes: s.startMinutes,
        endMinutes: s.endMinutes,
        venue: s.venue,
        weekStart: s.weekStart,
        weekEnd: s.weekEnd,
      ),
  ];
  return TimetableImportPlan(
    courses: courses.values.toList(),
    sessions: sessions,
    weekdays: result.weekdays,
  );
}

/// Study days after importing classes on [classDays]: every class day is
/// enabled. Returns the new set and the days that were added (sorted), so
/// the UI can tell the user ("Saturday classes found …").
(Set<int>, List<int>) studyDaysAfterImport(
  Set<int> studyDays,
  Set<int> classDays,
) {
  final added = classDays.difference(studyDays).toList()..sort();
  return ({...studyDays, ...classDays}, added);
}
