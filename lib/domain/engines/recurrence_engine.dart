import '../entities/class_exception.dart';
import '../entities/class_session.dart';
import '../entities/course.dart';
import '../entities/semester.dart';
import '../entities/time_types.dart';
import 'academic_week.dart';
import 'class_occurrence.dart';

export 'class_occurrence.dart';

/// Expands weekly class sessions into concrete occurrences and applies
/// one-off exceptions (cancel, reschedule, venue change, extra class).
///
/// Rules (see ARCHITECTURE "Recurrence"):
/// - a session occurs on date D when D is in a teaching week W of [semester]
///   (not a break week), D.weekday == session.weekday and
///   weekStart ≤ W ≤ weekEnd;
/// - exceptions on (sessionId, D): cancelled wins over rescheduled, which wins
///   over venueChanged;
/// - a rescheduled class shows as `movedAway` on its original date and as
///   `movedHere` on its new date (which may be any date, even a break week);
/// - extra classes appear on their date regardless of the academic calendar.
///
/// Occurrences whose course is unknown are skipped.
///
/// The engine is immutable, so [occurrencesOn] is memoized per date: the
/// calendar and the minute tick ask for the same days again and again, and
/// a new engine is only built when the schedule itself changes.
class RecurrenceEngine {
  RecurrenceEngine({
    required this.semester,
    required Iterable<Course> courses,
    required Iterable<ClassSession> sessions,
    Iterable<ClassException> exceptions = const [],
  }) : _courses = {for (final c in courses) c.id: c},
       _sessions = {for (final s in sessions) s.id: s},
       _exceptions = List.unmodifiable(exceptions);

  /// The semester whose weekly sessions repeat; null = no regular classes
  /// (extra and rescheduled classes still appear).
  final Semester? semester;
  final Map<String, Course> _courses;
  final Map<String, ClassSession> _sessions;
  final List<ClassException> _exceptions;
  final Map<LocalDate, List<ClassOccurrence>> _byDate = {};

  /// All occurrences on [date], sorted by start time, end time, course code.
  /// The list is cached and unmodifiable.
  List<ClassOccurrence> occurrencesOn(LocalDate date) =>
      _byDate[date] ??= List.unmodifiable(
        <ClassOccurrence>[
          ..._regularOn(date),
          ..._movedHereOn(date),
          ..._extrasOn(date),
        ]..sort(_compare),
      );

  /// Occurrences from [from] to [to] (both inclusive), by date then time.
  List<ClassOccurrence> occurrencesBetween(LocalDate from, LocalDate to) {
    final result = <ClassOccurrence>[];
    for (var d = from; !d.isAfter(to); d = d.addDays(1)) {
      result.addAll(occurrencesOn(d));
    }
    return result;
  }

  Iterable<ClassOccurrence> _regularOn(LocalDate date) sync* {
    final s = semester;
    if (s == null) return;
    final week = academicWeek(date, s);
    if (week == null) return;
    for (final session in _sessions.values) {
      if (session.semesterId != s.id ||
          session.weekday != date.weekday ||
          week < session.weekStart ||
          week > session.weekEnd) {
        continue;
      }
      final course = _courses[session.courseId];
      if (course == null) continue;
      yield _applyException(course, session, date);
    }
  }

  ClassOccurrence _applyException(
    Course course,
    ClassSession session,
    LocalDate date,
  ) {
    final exception = _effectiveException(session.id, date);
    final base = ClassOccurrence(
      course: course,
      session: session,
      date: date,
      startMinutes: session.startMinutes,
      endMinutes: session.endMinutes,
      venue: session.venue,
      status: OccurrenceStatus.normal,
    );
    if (exception == null) return base;
    return switch (exception.kind) {
      ClassExceptionKind.cancelled => _with(
        base,
        OccurrenceStatus.cancelled,
        exception,
      ),
      ClassExceptionKind.rescheduled => _with(
        base,
        OccurrenceStatus.movedAway,
        exception,
      ),
      ClassExceptionKind.venueChanged => ClassOccurrence(
        course: course,
        session: session,
        date: date,
        startMinutes: session.startMinutes,
        endMinutes: session.endMinutes,
        venue: exception.newVenue,
        status: OccurrenceStatus.venueChanged,
        originalDate: date,
        originalStartMinutes: session.startMinutes,
        originalEndMinutes: session.endMinutes,
        originalVenue: session.venue,
        exception: exception,
      ),
      ClassExceptionKind.extra => base,
    };
  }

  /// The exception that decides the fate of (sessionId, date), by priority.
  ClassException? _effectiveException(String sessionId, LocalDate date) {
    ClassException? best;
    for (final e in _exceptions) {
      if (e.sessionId != sessionId ||
          e.date != date ||
          e.kind == ClassExceptionKind.extra) {
        continue;
      }
      if (best == null || _priority(e.kind) < _priority(best.kind)) best = e;
    }
    return best;
  }

  static int _priority(ClassExceptionKind kind) => switch (kind) {
    ClassExceptionKind.cancelled => 0,
    ClassExceptionKind.rescheduled => 1,
    ClassExceptionKind.venueChanged => 2,
    ClassExceptionKind.extra => 3,
  };

  Iterable<ClassOccurrence> _movedHereOn(LocalDate date) sync* {
    for (final e in _exceptions) {
      if (e.kind != ClassExceptionKind.rescheduled) continue;
      if ((e.newDate ?? e.date) != date) continue;
      final sessionId = e.sessionId;
      // A cancellation of the same original occurrence overrides the move.
      if (sessionId != null &&
          _effectiveException(sessionId, e.date)?.id != e.id) {
        continue;
      }
      final session = sessionId == null ? null : _sessions[sessionId];
      final course = _courses[e.courseId];
      final times = _times(e, session);
      if (course == null || times == null) continue;
      yield ClassOccurrence(
        course: course,
        session: session,
        date: date,
        startMinutes: times.$1,
        endMinutes: times.$2,
        venue: e.newVenue ?? session?.venue,
        status: OccurrenceStatus.movedHere,
        originalDate: e.date,
        originalStartMinutes: session?.startMinutes,
        originalEndMinutes: session?.endMinutes,
        originalVenue: session?.venue,
        exception: e,
      );
    }
  }

  Iterable<ClassOccurrence> _extrasOn(LocalDate date) sync* {
    for (final e in _exceptions) {
      if (e.kind != ClassExceptionKind.extra || e.date != date) continue;
      final session = e.sessionId == null ? null : _sessions[e.sessionId];
      final course = _courses[e.courseId];
      final times = _times(e, session);
      if (course == null || times == null) continue;
      yield ClassOccurrence(
        course: course,
        session: session,
        date: date,
        startMinutes: times.$1,
        endMinutes: times.$2,
        venue: e.newVenue ?? session?.venue,
        status: OccurrenceStatus.extra,
        exception: e,
      );
    }
  }

  /// New start/end from the exception, falling back to the session's times
  /// (keeping its duration when only a new start is given).
  static (int, int)? _times(ClassException e, ClassSession? session) {
    final start = e.newStartMinutes ?? session?.startMinutes;
    if (start == null) return null;
    final duration = session == null
        ? null
        : session.endMinutes - session.startMinutes;
    final end = e.newEndMinutes ?? (duration == null ? null : start + duration);
    if (end == null || end <= start) return null;
    return (start, end);
  }

  static ClassOccurrence _with(
    ClassOccurrence base,
    OccurrenceStatus status,
    ClassException exception,
  ) => ClassOccurrence(
    course: base.course,
    session: base.session,
    date: base.date,
    startMinutes: base.startMinutes,
    endMinutes: base.endMinutes,
    venue: base.venue,
    status: status,
    exception: exception,
  );

  static int _compare(ClassOccurrence a, ClassOccurrence b) {
    final byStart = a.startMinutes.compareTo(b.startMinutes);
    if (byStart != 0) return byStart;
    final byEnd = a.endMinutes.compareTo(b.endMinutes);
    if (byEnd != 0) return byEnd;
    return a.course.code.compareTo(b.course.code);
  }
}

/// Occurrences on [date]; see [RecurrenceEngine].
List<ClassOccurrence> occurrencesOn(
  LocalDate date, {
  required Semester? semester,
  required Iterable<Course> courses,
  required Iterable<ClassSession> sessions,
  Iterable<ClassException> exceptions = const [],
}) => RecurrenceEngine(
  semester: semester,
  courses: courses,
  sessions: sessions,
  exceptions: exceptions,
).occurrencesOn(date);

/// Occurrences from [from] to [to] inclusive; see [RecurrenceEngine].
List<ClassOccurrence> occurrencesBetween(
  LocalDate from,
  LocalDate to, {
  required Semester? semester,
  required Iterable<Course> courses,
  required Iterable<ClassSession> sessions,
  Iterable<ClassException> exceptions = const [],
}) => RecurrenceEngine(
  semester: semester,
  courses: courses,
  sessions: sessions,
  exceptions: exceptions,
).occurrencesBetween(from, to);
