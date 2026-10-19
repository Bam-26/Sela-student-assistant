import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/class_occurrence.dart';
import 'package:sela/domain/engines/occurrence_changes.dart';
import 'package:sela/domain/entities/class_exception.dart';
import 'package:sela/domain/entities/time_types.dart';

import '../../helpers/sample_data.dart';

ClassOccurrence _occ({
  OccurrenceStatus status = OccurrenceStatus.normal,
  ClassException? exception,
}) => ClassOccurrence(
  course: Sample.course(),
  session: Sample.session(),
  date: const LocalDate(2026, 10, 19),
  startMinutes: 8 * 60,
  endMinutes: 10 * 60,
  venue: 'A4#111',
  status: status,
  exception: exception,
);

void main() {
  test('normal occurrence offers cancel, move, change room', () {
    expect(actionsFor(_occ()), [
      OccurrenceAction.cancel,
      OccurrenceAction.move,
      OccurrenceAction.changeRoom,
    ]);
  });

  test('changed occurrence offers only undo', () {
    for (final status in [
      OccurrenceStatus.cancelled,
      OccurrenceStatus.movedAway,
      OccurrenceStatus.movedHere,
      OccurrenceStatus.venueChanged,
      OccurrenceStatus.extra,
    ]) {
      expect(actionsFor(_occ(status: status, exception: Sample.exception())), [
        OccurrenceAction.undo,
      ], reason: status.name);
    }
  });

  test('cancel keys the exception by session and original date', () {
    final e = cancelOccurrence(_occ(), 'x');
    expect(e.kind, ClassExceptionKind.cancelled);
    expect(e.sessionId, 'session-1');
    expect(e.courseId, 'course-swe403');
    expect(e.date, const LocalDate(2026, 10, 19));
  });

  test('move keeps the venue unless a new one is given', () {
    final kept = moveOccurrence(
      _occ(),
      'x',
      newDate: const LocalDate(2026, 10, 21),
      newStartMinutes: 14 * 60,
      newEndMinutes: 16 * 60,
      newVenue: '  ',
    );
    expect(kept.kind, ClassExceptionKind.rescheduled);
    expect(kept.newDate, const LocalDate(2026, 10, 21));
    expect((kept.newStartMinutes, kept.newEndMinutes), (840, 960));
    expect(kept.newVenue, 'A4#111');
    final moved = moveOccurrence(
      _occ(),
      'x',
      newDate: const LocalDate(2026, 10, 21),
      newStartMinutes: 0,
      newEndMinutes: 60,
      newVenue: 'B2-101',
    );
    expect(moved.newVenue, 'B2-101');
  });

  test('change room trims the venue', () {
    final e = changeRoom(_occ(), 'x', ' B2-101 ');
    expect(e.kind, ClassExceptionKind.venueChanged);
    expect(e.newVenue, 'B2-101');
  });

  test('replacement class is an extra on its own date', () {
    final e = replacementClass(
      Sample.course(),
      'x',
      date: const LocalDate(2026, 10, 25),
      startMinutes: 600,
      endMinutes: 720,
      venue: '',
      note: 'make-up',
    );
    expect(e.kind, ClassExceptionKind.extra);
    expect(e.sessionId, isNull);
    expect(e.date, const LocalDate(2026, 10, 25));
    expect(e.newDate, const LocalDate(2026, 10, 25));
    expect(e.newVenue, isNull);
    expect(e.note, 'make-up');
  });
}
