import 'package:drift/drift.dart';

import '../../domain/entities/class_exception.dart';
import '../../domain/entities/class_session.dart';
import '../../domain/entities/course.dart';
import '../../domain/entities/semester.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../db/database.dart';
import '../db/mappers.dart';

class DriftScheduleRepository implements ScheduleRepository {
  DriftScheduleRepository(this._db);

  final AppDatabase _db;

  // Semesters --------------------------------------------------------------

  SimpleSelectStatement<$SemestersTable, SemesterRow> get _semesters =>
      _db.select(_db.semesters)
        ..orderBy([(t) => OrderingTerm.asc(t.week1Monday)]);

  SimpleSelectStatement<$SemestersTable, SemesterRow> get _active =>
      _db.select(_db.semesters)
        ..where((t) => t.isActive.equals(true))
        ..limit(1);

  @override
  Stream<List<Semester>> watchSemesters() =>
      _semesters.watch().map((rows) => [for (final r in rows) r.toEntity()]);

  @override
  Future<List<Semester>> getSemesters() async => [
    for (final r in await _semesters.get()) r.toEntity(),
  ];

  @override
  Stream<Semester?> watchActiveSemester() =>
      _active.watchSingleOrNull().map((r) => r?.toEntity());

  @override
  Future<Semester?> getActiveSemester() async =>
      (await _active.getSingleOrNull())?.toEntity();

  @override
  Future<void> saveSemester(Semester semester) => _db.transaction(() async {
    if (semester.isActive) {
      await _db
          .update(_db.semesters)
          .write(const SemestersCompanion(isActive: Value(false)));
    }
    await _db
        .into(_db.semesters)
        .insertOnConflictUpdate(semester.toCompanion());
  });

  @override
  Future<void> deleteSemester(String id) => _db.transaction(() async {
    final sessionIds =
        await (_db.selectOnly(_db.classSessions)
              ..addColumns([_db.classSessions.id])
              ..where(_db.classSessions.semesterId.equals(id)))
            .map((r) => r.read(_db.classSessions.id)!)
            .get();
    await (_db.delete(
      _db.classExceptions,
    )..where((t) => t.sessionId.isIn(sessionIds))).go();
    await (_db.delete(
      _db.classSessions,
    )..where((t) => t.semesterId.equals(id))).go();
    await (_db.delete(_db.semesters)..where((t) => t.id.equals(id))).go();
  });

  // Courses ----------------------------------------------------------------

  SimpleSelectStatement<$CoursesTable, CourseRow> get _courses =>
      _db.select(_db.courses)..orderBy([(t) => OrderingTerm.asc(t.code)]);

  @override
  Stream<List<Course>> watchCourses() =>
      _courses.watch().map((rows) => [for (final r in rows) r.toEntity()]);

  @override
  Future<List<Course>> getCourses() async => [
    for (final r in await _courses.get()) r.toEntity(),
  ];

  @override
  Future<void> saveCourse(Course course) =>
      _db.into(_db.courses).insertOnConflictUpdate(course.toCompanion());

  @override
  Future<void> deleteCourse(String id) => _db.transaction(() async {
    await (_db.delete(
      _db.classExceptions,
    )..where((t) => t.courseId.equals(id))).go();
    await (_db.delete(
      _db.classSessions,
    )..where((t) => t.courseId.equals(id))).go();
    await (_db.delete(_db.courses)..where((t) => t.id.equals(id))).go();
  });

  // Sessions ---------------------------------------------------------------

  SimpleSelectStatement<$ClassSessionsTable, ClassSessionRow> _sessions(
    String? semesterId,
  ) {
    final query = _db.select(_db.classSessions)
      ..orderBy([
        (t) => OrderingTerm.asc(t.weekday),
        (t) => OrderingTerm.asc(t.startMinutes),
      ]);
    if (semesterId != null) {
      query.where((t) => t.semesterId.equals(semesterId));
    }
    return query;
  }

  @override
  Stream<List<ClassSession>> watchSessions({String? semesterId}) =>
      _sessions(semesterId)
          .watch()
          .map((rows) => [for (final r in rows) r.toEntity()]);

  @override
  Future<List<ClassSession>> getSessions({String? semesterId}) async => [
    for (final r in await _sessions(semesterId).get()) r.toEntity(),
  ];

  @override
  Future<void> saveSession(ClassSession session) =>
      _db.into(_db.classSessions).insertOnConflictUpdate(session.toCompanion());

  @override
  Future<void> deleteSession(String id) => _db.transaction(() async {
    await (_db.delete(
      _db.classExceptions,
    )..where((t) => t.sessionId.equals(id))).go();
    await (_db.delete(_db.classSessions)..where((t) => t.id.equals(id))).go();
  });

  // Exceptions -------------------------------------------------------------

  SimpleSelectStatement<$ClassExceptionsTable, ClassExceptionRow>
  get _exceptions =>
      _db.select(_db.classExceptions)
        ..orderBy([(t) => OrderingTerm.asc(t.date)]);

  @override
  Stream<List<ClassException>> watchExceptions() =>
      _exceptions.watch().map((rows) => [for (final r in rows) r.toEntity()]);

  @override
  Future<List<ClassException>> getExceptions() async => [
    for (final r in await _exceptions.get()) r.toEntity(),
  ];

  @override
  Future<void> saveException(ClassException exception) => _db
      .into(_db.classExceptions)
      .insertOnConflictUpdate(exception.toCompanion());

  @override
  Future<void> deleteException(String id) =>
      (_db.delete(_db.classExceptions)..where((t) => t.id.equals(id))).go();

  // Bulk -------------------------------------------------------------------

  @override
  Future<ScheduleSnapshot> snapshot() => _db.transaction(
    () async => ScheduleSnapshot(
      semesters: await getSemesters(),
      courses: await getCourses(),
      sessions: await getSessions(),
      exceptions: await getExceptions(),
    ),
  );

  @override
  Future<void> replaceAll(ScheduleSnapshot snapshot) =>
      _db.transaction(() async {
        await _db.delete(_db.classExceptions).go();
        await _db.delete(_db.classSessions).go();
        await _db.delete(_db.courses).go();
        await _db.delete(_db.semesters).go();
        await _db.batch((b) {
          b
            ..insertAll(_db.semesters, [
              for (final s in snapshot.semesters) s.toCompanion(),
            ])
            ..insertAll(_db.courses, [
              for (final c in snapshot.courses) c.toCompanion(),
            ])
            ..insertAll(_db.classSessions, [
              for (final s in snapshot.sessions) s.toCompanion(),
            ])
            ..insertAll(_db.classExceptions, [
              for (final e in snapshot.exceptions) e.toCompanion(),
            ]);
        });
      });
}
