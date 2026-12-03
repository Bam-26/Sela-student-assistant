import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../data/services/json_backup_service.dart' show TransactionRunner;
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
    transaction: ref.watch(transactionRunnerProvider),
  ),
);

/// Writes to the schedule on behalf of the UI.
class TimetableActions {
  TimetableActions(this._repo, this.newId, {required this.transaction});

  final ScheduleRepository _repo;
  final String Function() newId;
  final TransactionRunner transaction;

  /// Saves [semester] as the active one.
  Future<void> saveActiveSemester(Semester semester) =>
      _repo.saveSemester(semester.copyWith(isActive: true));

  /// Saves an XMUM import and activates [semester]. Courses are matched by code;
  /// existing weekly sessions of the imported courses in that semester are
  /// replaced (so importing twice does not duplicate classes). Planning reads
  /// and all writes share a transaction, including removal of old exceptions.
  Future<TimetableImportPlan> importXmum(
    XmumParseResult result,
    Semester semester,
  ) async {
    late TimetableImportPlan plan;
    await transaction(() async {
      await saveActiveSemester(semester);
      plan = planTimetableImport(
        result,
        semesterId: semester.id,
        newId: newId,
        existingCourses: await _repo.getCourses(),
      );
      final courseIds = {for (final c in plan.courses) c.id};
      for (final s in await _repo.getSessions(semesterId: semester.id)) {
        if (courseIds.contains(s.courseId)) await _repo.deleteSession(s.id);
      }
      for (final c in plan.courses) {
        await _repo.saveCourse(c);
      }
      for (final s in plan.sessions) {
        await _repo.saveSession(s);
      }
    });
    return plan;
  }

  Future<void> saveCourse(Course course) => _repo.saveCourse(course);
  Future<void> deleteCourse(String id) => _repo.deleteCourse(id);
  Future<void> saveSession(ClassSession session) => _repo.saveSession(session);
  Future<void> deleteSession(String id) => _repo.deleteSession(id);
  Future<void> saveException(ClassException e) => _repo.saveException(e);
  Future<void> deleteException(String id) => _repo.deleteException(id);

  /// Snackbar Undo for a class change: puts back [previous] (or removes
  /// [saved] when it was new). False when [saved] has changed since.
  Future<bool> undoException(
    ClassException saved, {
    ClassException? previous,
  }) async {
    var applied = false;
    await transaction(() async {
      final current = (await _repo.getExceptions())
          .where((e) => e.id == saved.id)
          .firstOrNull;
      if (current != saved) return;
      if (previous == null) {
        await _repo.deleteException(saved.id);
      } else {
        await _repo.saveException(previous);
      }
      applied = true;
    });
    return applied;
  }
}
