import '../entities/class_exception.dart';
import '../entities/course.dart';
import '../entities/time_types.dart';
import 'class_occurrence.dart';

// Builds the ClassExceptions behind the "this week only" actions on a
// class occurrence (SPEC F4). Pure; the caller saves the result.

/// Which actions make sense for [occurrence]: a regular occurrence can be
/// cancelled, moved or get another room; anything already changed (or an
/// extra class) can only be undone.
enum OccurrenceAction { cancel, move, changeRoom, undo }

List<OccurrenceAction> actionsFor(ClassOccurrence occurrence) =>
    occurrence.status == OccurrenceStatus.normal
    ? const [
        OccurrenceAction.cancel,
        OccurrenceAction.move,
        OccurrenceAction.changeRoom,
      ]
    : [if (occurrence.exception != null) OccurrenceAction.undo];

ClassException cancelOccurrence(ClassOccurrence occurrence, String id) =>
    ClassException(
      id: id,
      sessionId: occurrence.session?.id,
      courseId: occurrence.course.id,
      date: occurrence.date,
      kind: ClassExceptionKind.cancelled,
    );

ClassException moveOccurrence(
  ClassOccurrence occurrence,
  String id, {
  required LocalDate newDate,
  required int newStartMinutes,
  required int newEndMinutes,
  String? newVenue,
}) => ClassException(
  id: id,
  sessionId: occurrence.session?.id,
  courseId: occurrence.course.id,
  date: occurrence.date,
  kind: ClassExceptionKind.rescheduled,
  newDate: newDate,
  newStartMinutes: newStartMinutes,
  newEndMinutes: newEndMinutes,
  newVenue: _blankToNull(newVenue) ?? occurrence.venue,
);

ClassException changeRoom(
  ClassOccurrence occurrence,
  String id,
  String newVenue,
) => ClassException(
  id: id,
  sessionId: occurrence.session?.id,
  courseId: occurrence.course.id,
  date: occurrence.date,
  kind: ClassExceptionKind.venueChanged,
  newVenue: _blankToNull(newVenue),
);

/// An extra (replacement) class for [course] on [date].
ClassException replacementClass(
  Course course,
  String id, {
  required LocalDate date,
  required int startMinutes,
  required int endMinutes,
  String? venue,
  String? note,
}) => ClassException(
  id: id,
  courseId: course.id,
  date: date,
  kind: ClassExceptionKind.extra,
  newDate: date,
  newStartMinutes: startMinutes,
  newEndMinutes: endMinutes,
  newVenue: _blankToNull(venue),
  note: _blankToNull(note),
);

String? _blankToNull(String? s) {
  final t = s?.trim();
  return t == null || t.isEmpty ? null : t;
}
