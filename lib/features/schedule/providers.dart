import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/entities/class_exception.dart';
import '../../domain/entities/class_session.dart';
import '../../domain/entities/course.dart';
import '../../domain/entities/semester.dart';
import '../../domain/importers/timetable_import.dart';
import '../../domain/importers/xmum_timetable_parser.dart';
import '../../domain/repositories/schedule_repository.dart';

final activeSemesterProvider = StreamProvider<Semester?>(
  (ref) => ref.watch(scheduleRepositoryProvider).watchActiveSemester(),
);

final coursesProvider = StreamProvider<List<Course>>(
  (ref) => ref.watch(scheduleRepositoryProvider).watchCourses(),
);

/// Sessions of the active semester (empty when there is none).
final activeSessionsProvider = StreamProvider<List<ClassSession>>((ref) {
  final semester = ref.watch(activeSemesterProvider).value;
  if (semester == null) return Stream.value(const []);
  return ref
      .watch(scheduleRepositoryProvider)
      .watchSessions(semesterId: semester.id);
});

final exceptionsProvider = StreamProvider<List<ClassException>>(
  (ref) => ref.watch(scheduleRepositoryProvider).watchExceptions(),
);

final timetableActionsProvider = Provider<TimetableActions>(
  (ref) => TimetableActions(
    ref.watch(scheduleRepositoryProvider),
    ref.watch(idGeneratorProvider),
  ),
);

/// Writes to the schedule on behalf of the UI.
class TimetableActions {
  TimetableActions(this._repo, this.newId);

  final ScheduleRepository _repo;
  final String Function() newId;

  /// Saves [semester] as the active one.
  Future<void> saveActiveSemester(Semester semester) =>
      _repo.saveSemester(semester.copyWith(isActive: true));

  /// Saves an XMUM import into [semesterId]. Courses are matched by code;
  /// existing weekly sessions of the imported courses in that semester are
  /// replaced (so importing twice does not duplicate classes).
  Future<TimetableImportPlan> importXmum(
    XmumParseResult result,
    String semesterId,
  ) async {
    final plan = planTimetableImport(
      result,
      semesterId: semesterId,
      newId: newId,
      existingCourses: await _repo.getCourses(),
    );
    final courseIds = {for (final c in plan.courses) c.id};
    for (final s in await _repo.getSessions(semesterId: semesterId)) {
      if (courseIds.contains(s.courseId)) await _repo.deleteSession(s.id);
    }
    for (final c in plan.courses) {
      await _repo.saveCourse(c);
    }
    for (final s in plan.sessions) {
      await _repo.saveSession(s);
    }
    return plan;
  }

  Future<void> saveCourse(Course course) => _repo.saveCourse(course);
  Future<void> deleteCourse(String id) => _repo.deleteCourse(id);
  Future<void> saveSession(ClassSession session) => _repo.saveSession(session);
  Future<void> deleteSession(String id) => _repo.deleteSession(id);
  Future<void> saveException(ClassException e) => _repo.saveException(e);
  Future<void> deleteException(String id) => _repo.deleteException(id);
}
