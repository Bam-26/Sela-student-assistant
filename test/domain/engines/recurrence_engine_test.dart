import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/recurrence_engine.dart';
import 'package:sela/domain/entities/class_exception.dart';
import 'package:sela/domain/entities/class_session.dart';
import 'package:sela/domain/entities/time_types.dart';

import 'fixture_schedule.dart';

void main() {
  const f = FixtureSchedule.semester;
  int m(String hhmm) => MinutesOfDay.parse(hhmm);

  List<ClassOccurrence> on(
    LocalDate date, {
    List<ClassException> exceptions = const [],
    List<ClassSession>? sessions,
    bool withBreak = false,
  }) => occurrencesOn(
    date,
    semester: withBreak ? f.copyWith(breakWeeks: [8]) : f,
    courses: FixtureSchedule.courses,
    sessions: sessions ?? FixtureSchedule.sessions,
    exceptions: exceptions,
  );

  LocalDate week3(int weekday) => FixtureSchedule.day(3, weekday);

  group('real fixture schedule', () {
    test('Monday shows SWE403 08–10 at A4#111', () {
      final list = on(week3(1));
      expect(list, hasLength(1));
      final o = list.single;
      expect(o.course.code, 'SWE403');
      expect(o.startMinutes, m('08:00'));
      expect(o.endMinutes, m('10:00'));
      expect(o.venue, 'A4#111');
      expect(o.status, OccurrenceStatus.normal);
      expect(o.isBusy, isTrue);
      expect(o.exceptionId, isNull);
      expect(o.start, DateTime(2026, 9, 21, 8));
    });

    test('Saturday shows SWE407 09–15 with null venue', () {
      final o = on(week3(6)).single;
      expect(o.course.code, 'SWE407');
      expect(o.startMinutes, m('09:00'));
      expect(o.endMinutes, m('15:00'));
      expect(o.venue, isNull);
    });

    test('Sunday is empty', () {
      expect(on(week3(7)), isEmpty);
    });

    test('Thursday has two classes sorted by start', () {
      final list = on(week3(4));
      expect(list.map((o) => o.course.code), ['SWE401', 'SWE405']);
    });

    test('Friday has two different courses', () {
      final list = on(week3(5));
      expect(list.map((o) => o.course.code), ['SWE403', 'SWE402']);
      expect(list.last.startMinutes, m('20:00'));
    });

    test('week 1 Monday and week 14 Saturday have classes', () {
      expect(on(FixtureSchedule.day(1, 1)), hasLength(1));
      expect(on(FixtureSchedule.day(14, 6)), hasLength(1));
    });

    test('week 15 is empty', () {
      for (var d = 1; d <= 7; d++) {
        expect(on(FixtureSchedule.day(15, d)), isEmpty);
      }
    });

    test('before the semester is empty', () {
      expect(on(FixtureSchedule.day(0, 1)), isEmpty);
    });

    test('a full week has 8 occurrences', () {
      final list = occurrencesBetween(
        week3(1),
        week3(7),
        semester: f,
        courses: FixtureSchedule.courses,
        sessions: FixtureSchedule.sessions,
      );
      expect(list, hasLength(8));
      expect(list.first.date, week3(1));
      expect(list.last.course.code, 'SWE407');
    });

    test('break week has no regular classes', () {
      expect(on(FixtureSchedule.day(8, 1), withBreak: true), isEmpty);
    });

    test('session week range is respected', () {
      final firstHalf = FixtureSchedule.monSwe403.copyWith(weekEnd: 7);
      expect(
        on(FixtureSchedule.day(7, 1), sessions: [firstHalf]),
        hasLength(1),
      );
      expect(on(FixtureSchedule.day(8, 1), sessions: [firstHalf]), isEmpty);
    });

    test('sessions of another semester are ignored', () {
      final other = FixtureSchedule.monSwe403.copyWith(semesterId: 'other');
      expect(on(week3(1), sessions: [other]), isEmpty);
    });

    test('no semester → no regular classes', () {
      final list = occurrencesOn(
        week3(1),
        semester: null,
        courses: FixtureSchedule.courses,
        sessions: FixtureSchedule.sessions,
      );
      expect(list, isEmpty);
    });

    test('two sessions of the same course on the same day', () {
      final morning = FixtureSchedule.monSwe403;
      final afternoon = morning.copyWith(
        id: 's-extra',
        startMinutes: m('14:00'),
        endMinutes: m('15:00'),
        venue: 'B1#001',
      );
      final list = on(week3(1), sessions: [afternoon, morning]);
      expect(list.map((o) => o.startMinutes), [m('08:00'), m('14:00')]);
      expect(list.map((o) => o.course.code).toSet(), {'SWE403'});
    });
  });

  group('exceptions', () {
    ClassException ex(
      String id,
      ClassExceptionKind kind,
      LocalDate date, {
      ClassSession? session,
      String? courseId,
      LocalDate? newDate,
      String? newStart,
      String? newEnd,
      String? newVenue,
    }) => ClassException(
      id: id,
      sessionId: session?.id,
      courseId: courseId ?? session!.courseId,
      date: date,
      kind: kind,
      newDate: newDate,
      newStartMinutes: newStart == null ? null : m(newStart),
      newEndMinutes: newEnd == null ? null : m(newEnd),
      newVenue: newVenue,
    );

    test('cancel keeps the class visible but not busy', () {
      final e = ex(
        'x1',
        ClassExceptionKind.cancelled,
        week3(1),
        session: FixtureSchedule.monSwe403,
      );
      final o = on(week3(1), exceptions: [e]).single;
      expect(o.status, OccurrenceStatus.cancelled);
      expect(o.isBusy, isFalse);
      expect(o.exceptionId, 'x1');
      expect(o.venue, 'A4#111');
    });

    test('cancel affects only that week', () {
      final e = ex(
        'x1',
        ClassExceptionKind.cancelled,
        week3(1),
        session: FixtureSchedule.monSwe403,
      );
      final next = on(FixtureSchedule.day(4, 1), exceptions: [e]).single;
      expect(next.status, OccurrenceStatus.normal);
    });

    test('venue change overrides venue and keeps the original', () {
      final e = ex(
        'x2',
        ClassExceptionKind.venueChanged,
        week3(1),
        session: FixtureSchedule.monSwe403,
        newVenue: 'B2#201',
      );
      final o = on(week3(1), exceptions: [e]).single;
      expect(o.status, OccurrenceStatus.venueChanged);
      expect(o.venue, 'B2#201');
      expect(o.originalVenue, 'A4#111');
      expect(o.startMinutes, m('08:00'));
      expect(o.isBusy, isTrue);
    });

    group('reschedule Thu → Fri', () {
      final e = ex(
        'x3',
        ClassExceptionKind.rescheduled,
        week3(4),
        session: FixtureSchedule.thuSwe405,
        newDate: week3(5),
        newStart: '14:00',
        newEnd: '17:00',
        newVenue: 'B2#201',
      );

      test('Thursday shows the original as movedAway (not busy)', () {
        final list = on(week3(4), exceptions: [e]);
        expect(list, hasLength(2));
        final moved = list.firstWhere((o) => o.course.code == 'SWE405');
        expect(moved.status, OccurrenceStatus.movedAway);
        expect(moved.isBusy, isFalse);
        expect(moved.startMinutes, m('15:00'));
        expect(moved.exception?.newDate, week3(5));
        expect(list.first.status, OccurrenceStatus.normal);
      });

      test('Friday shows it as movedHere with new time and venue', () {
        final list = on(week3(5), exceptions: [e]);
        expect(list.map((o) => o.course.code), ['SWE403', 'SWE405', 'SWE402']);
        final here = list[1];
        expect(here.status, OccurrenceStatus.movedHere);
        expect(here.date, week3(5));
        expect(here.startMinutes, m('14:00'));
        expect(here.endMinutes, m('17:00'));
        expect(here.venue, 'B2#201');
        expect(here.originalDate, week3(4));
        expect(here.originalStartMinutes, m('15:00'));
        expect(here.originalVenue, 'A1#105');
        expect(here.exceptionId, 'x3');
        expect(here.isBusy, isTrue);
      });

      test('occurrencesBetween sees both sides once', () {
        final list = occurrencesBetween(
          week3(4),
          week3(5),
          semester: f,
          courses: FixtureSchedule.courses,
          sessions: FixtureSchedule.sessions,
          exceptions: [e],
        );
        final swe405 = list.where((o) => o.course.code == 'SWE405').toList();
        expect(swe405.map((o) => o.status), [
          OccurrenceStatus.movedAway,
          OccurrenceStatus.movedHere,
        ]);
      });
    });

    test('reschedule with only a new start keeps the duration and venue', () {
      final e = ex(
        'x4',
        ClassExceptionKind.rescheduled,
        week3(1),
        session: FixtureSchedule.monSwe403,
        newStart: '13:00',
      );
      final list = on(week3(1), exceptions: [e]);
      expect(list.map((o) => o.status), [
        OccurrenceStatus.movedAway,
        OccurrenceStatus.movedHere,
      ]);
      expect(list.last.endMinutes, m('15:00'));
      expect(list.last.venue, 'A4#111');
    });

    test('extra class on Sunday without a session', () {
      final e = ex(
        'x5',
        ClassExceptionKind.extra,
        week3(7),
        courseId: FixtureSchedule.swe402.id,
        newStart: '10:00',
        newEnd: '12:00',
        newVenue: 'A3#602',
      );
      final o = on(week3(7), exceptions: [e]).single;
      expect(o.status, OccurrenceStatus.extra);
      expect(o.session, isNull);
      expect(o.course.code, 'SWE402');
      expect(o.startMinutes, m('10:00'));
      expect(o.venue, 'A3#602');
      expect(o.isBusy, isTrue);
    });

    test('extra class without times is skipped', () {
      final e = ex(
        'x6',
        ClassExceptionKind.extra,
        week3(7),
        courseId: FixtureSchedule.swe402.id,
      );
      expect(on(week3(7), exceptions: [e]), isEmpty);
    });

    test('extra class in a break week and after the semester', () {
      final inBreak = ex(
        'x7',
        ClassExceptionKind.extra,
        FixtureSchedule.day(8, 2),
        courseId: FixtureSchedule.swe401.id,
        newStart: '09:00',
        newEnd: '10:00',
      );
      final afterEnd = ex(
        'x8',
        ClassExceptionKind.extra,
        FixtureSchedule.day(16, 1),
        courseId: FixtureSchedule.swe401.id,
        newStart: '09:00',
        newEnd: '10:00',
      );
      final exs = [inBreak, afterEnd];
      final breakDay = on(
        FixtureSchedule.day(8, 2),
        exceptions: exs,
        withBreak: true,
      );
      expect(breakDay.single.status, OccurrenceStatus.extra);
      expect(on(FixtureSchedule.day(16, 1), exceptions: exs), hasLength(1));
    });

    test('class rescheduled into a break week appears there', () {
      final e = ex(
        'x9',
        ClassExceptionKind.rescheduled,
        FixtureSchedule.day(7, 1),
        session: FixtureSchedule.monSwe403,
        newDate: FixtureSchedule.day(8, 3),
      );
      final o = on(
        FixtureSchedule.day(8, 3),
        exceptions: [e],
        withBreak: true,
      ).single;
      expect(o.status, OccurrenceStatus.movedHere);
      expect(o.startMinutes, m('08:00'));
    });

    test('exception dated in a break week has no original to change', () {
      final e = ex(
        'x10',
        ClassExceptionKind.cancelled,
        FixtureSchedule.day(8, 1),
        session: FixtureSchedule.monSwe403,
      );
      expect(
        on(FixtureSchedule.day(8, 1), exceptions: [e], withBreak: true),
        isEmpty,
      );
      // The week after the break is unaffected.
      final after = on(
        FixtureSchedule.day(9, 1),
        exceptions: [e],
        withBreak: true,
      );
      expect(after.single.status, OccurrenceStatus.normal);
    });

    test('two exceptions on the same day for different classes', () {
      final cancel = ex(
        'x11',
        ClassExceptionKind.cancelled,
        week3(4),
        session: FixtureSchedule.thuSwe401,
      );
      final venue = ex(
        'x12',
        ClassExceptionKind.venueChanged,
        week3(4),
        session: FixtureSchedule.thuSwe405,
        newVenue: 'Lab 3',
      );
      final list = on(week3(4), exceptions: [cancel, venue]);
      expect(list.map((o) => o.status), [
        OccurrenceStatus.cancelled,
        OccurrenceStatus.venueChanged,
      ]);
      expect(list.last.venue, 'Lab 3');
    });

    test('cancel wins over reschedule of the same occurrence', () {
      final move = ex(
        'x13',
        ClassExceptionKind.rescheduled,
        week3(4),
        session: FixtureSchedule.thuSwe405,
        newDate: week3(5),
      );
      final cancel = ex(
        'x14',
        ClassExceptionKind.cancelled,
        week3(4),
        session: FixtureSchedule.thuSwe405,
      );
      final thu = on(week3(4), exceptions: [move, cancel]);
      expect(thu.last.status, OccurrenceStatus.cancelled);
      final fri = on(week3(5), exceptions: [move, cancel]);
      expect(fri.where((o) => o.course.code == 'SWE405'), isEmpty);
    });

    test('unknown course is skipped', () {
      final e = ex(
        'x15',
        ClassExceptionKind.extra,
        week3(7),
        courseId: 'nope',
        newStart: '10:00',
        newEnd: '11:00',
      );
      expect(on(week3(7), exceptions: [e]), isEmpty);
    });
  });

  group('memoization', () {
    final engine = RecurrenceEngine(
      semester: f,
      courses: FixtureSchedule.courses,
      sessions: FixtureSchedule.sessions,
    );

    test('the same date returns the same cached list', () {
      final first = engine.occurrencesOn(week3(1));
      expect(identical(engine.occurrencesOn(week3(1)), first), isTrue);
      expect(first, on(week3(1)));
      expect(engine.occurrencesOn(week3(2)), on(week3(2)));
    });

    test('cached lists are unmodifiable', () {
      expect(
        () => engine.occurrencesOn(week3(1)).clear(),
        throwsUnsupportedError,
      );
    });

    test('a range reuses the per-date results', () {
      final range = engine.occurrencesBetween(week3(1), week3(7));
      expect(range, [for (var d = 1; d <= 7; d++) ...on(week3(d))]);
    });
  });
}
