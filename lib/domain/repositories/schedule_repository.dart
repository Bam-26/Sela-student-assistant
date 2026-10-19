import '../entities/class_exception.dart';
import '../entities/class_session.dart';
import '../entities/course.dart';
import '../entities/semester.dart';

/// A full copy of the timetable data (backup / bulk replace).
class ScheduleSnapshot {
  const ScheduleSnapshot({
    this.semesters = const [],
    this.courses = const [],
    this.sessions = const [],
    this.exceptions = const [],
  });

  final List<Semester> semesters;
  final List<Course> courses;
  final List<ClassSession> sessions;
  final List<ClassException> exceptions;
}

/// Semesters, courses, weekly class sessions and per-occurrence exceptions.
///
/// Ordering: semesters by week1Monday, courses by code, sessions by
/// (weekday, startMinutes), exceptions by date.
///
/// Cascades: deleting a course removes its sessions and exceptions; deleting
/// a session removes its exceptions; deleting a semester removes its
/// sessions (and their exceptions).
abstract interface class ScheduleRepository {
  // Semesters
  Stream<List<Semester>> watchSemesters();
  Future<List<Semester>> getSemesters();

  /// The semester marked active (at most one), or null.
  Stream<Semester?> watchActiveSemester();
  Future<Semester?> getActiveSemester();

  /// Upsert. Saving an active semester deactivates all others.
  Future<void> saveSemester(Semester semester);
  Future<void> deleteSemester(String id);

  // Courses
  Stream<List<Course>> watchCourses();
  Future<List<Course>> getCourses();
  Future<void> saveCourse(Course course);
  Future<void> deleteCourse(String id);

  // Sessions
  /// All sessions, or only those of [semesterId].
  Stream<List<ClassSession>> watchSessions({String? semesterId});
  Future<List<ClassSession>> getSessions({String? semesterId});
  Future<void> saveSession(ClassSession session);
  Future<void> deleteSession(String id);

  // Exceptions
  Stream<List<ClassException>> watchExceptions();
  Future<List<ClassException>> getExceptions();
  Future<void> saveException(ClassException exception);
  Future<void> deleteException(String id);

  /// Everything at once.
  Future<ScheduleSnapshot> snapshot();

  /// Removes all schedule data and stores [snapshot].
  Future<void> replaceAll(ScheduleSnapshot snapshot);
}
