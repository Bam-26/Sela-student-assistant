import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/briefing_composer.dart';
import 'package:sela/domain/engines/recurrence_engine.dart';
import 'package:sela/domain/entities/class_exception.dart';
import 'package:sela/domain/entities/expense.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/time_types.dart';

import 'fixture_schedule.dart';

final _created = DateTime(2026, 10, 1);

Item _task(String id, String title, {DateTime? due, bool done = false}) => Item(
  id: id,
  type: ItemType.task,
  title: title,
  dueAt: due,
  done: done,
  createdAt: _created,
  updatedAt: _created,
);

Expense _expense(
  String id,
  int minor,
  DateTime at, {
  String currency = 'MYR',
}) => Expense(
  id: id,
  amountMinor: minor,
  currency: currency,
  spentAt: at,
  createdAt: at,
);

BriefingComposer _composer({
  List<ClassException> exceptions = const [],
  List<Item> items = const [],
  List<Expense> expenses = const [],
  String language = 'en',
  bool withClasses = true,
}) => BriefingComposer(
  engine: RecurrenceEngine(
    semester: withClasses ? FixtureSchedule.semester : null,
    courses: FixtureSchedule.courses,
    sessions: withClasses ? FixtureSchedule.sessions : const [],
    exceptions: exceptions,
  ),
  items: items,
  expenses: expenses,
  name: 'Gartt',
  languageCode: language,
);

void main() {
  // Thursday of week 7: SWE401 08:00 (A1#G11) and SWE405 15:00 (A1#105).
  final thu = FixtureSchedule.day(7, 4);
  final fri = thu.addDays(1);

  final busyThursday = [
    // SWE401 cancelled.
    ClassException(
      id: 'x1',
      sessionId: 's4',
      courseId: 'c-swe401',
      date: thu,
      kind: ClassExceptionKind.cancelled,
    ),
    // SWE405 room change.
    ClassException(
      id: 'x2',
      sessionId: 's5',
      courseId: 'c-swe405',
      date: thu,
      kind: ClassExceptionKind.venueChanged,
      newVenue: 'B2-101',
    ),
    // Replacement SWE402 at 13:00.
    ClassException(
      id: 'x3',
      courseId: 'c-swe402',
      date: thu,
      kind: ClassExceptionKind.extra,
      newDate: thu,
      newStartMinutes: 13 * 60,
      newEndMinutes: 14 * 60,
      newVenue: 'A3#602',
    ),
  ];
  final items = [
    _task('t1', 'FYP report', due: fri.toDateTime(23 * 60 + 59)),
    _task('t2', 'Lab sheet', due: thu.toDateTime(17 * 60)),
    _task('t3', 'Far essay', due: thu.addDays(5).toDateTime(12 * 60)),
    _task('t4', 'Done thing', due: thu.toDateTime(9 * 60), done: true),
  ];

  group('morning', () {
    test('mentions every change and deadline', () {
      final b = _composer(exceptions: busyThursday, items: items).morning(thu);
      expect(b.title, 'Morning, Gartt!');
      // SWE405 + replacement SWE402 happen; SWE401 is cancelled.
      expect(b.body, startsWith('2 classes today — '));
      expect(b.body, contains('SWE401 cancelled'));
      expect(b.body, contains('SWE405 moved to B2-101'));
      expect(b.body, contains('replacement SWE402 at 13:00 · A3#602'));
      expect(b.body, contains('Lab sheet due today'));
      expect(b.body, contains('FYP report due tomorrow'));
      expect(b.body, isNot(contains('Far essay')));
      expect(b.body, isNot(contains('Done thing')));
    });

    test('a rescheduled class shows its new day and time', () {
      final b = _composer(
        exceptions: [
          ClassException(
            id: 'm',
            sessionId: 's4',
            courseId: 'c-swe401',
            date: thu,
            kind: ClassExceptionKind.rescheduled,
            newDate: fri,
            newStartMinutes: 14 * 60,
            newEndMinutes: 16 * 60,
          ),
        ],
      ).morning(thu);
      expect(b.body, contains('SWE401 moved to Fri 14:00'));
      // On Friday it is announced at its new time.
      final friday = _composer(
        exceptions: [
          ClassException(
            id: 'm',
            sessionId: 's4',
            courseId: 'c-swe401',
            date: thu,
            kind: ClassExceptionKind.rescheduled,
            newDate: fri,
            newStartMinutes: 14 * 60,
            newEndMinutes: 16 * 60,
          ),
        ],
      ).morning(fri);
      expect(friday.body, contains('SWE401 moved to 14:00'));
    });

    test('empty day → friendly free-day text', () {
      final b = _composer(withClasses: false).morning(thu);
      expect(b.body, 'Free day — no classes, no deadlines. Enjoy it!');
    });

    test('Indonesian variant', () {
      final b = _composer(
        exceptions: busyThursday,
        items: items,
        language: 'id',
      ).morning(thu);
      expect(b.title, 'Pagi, Gartt!');
      expect(b.body, startsWith('Hari ini 2 kelas — '));
      expect(b.body, contains('SWE401 batal'));
      expect(b.body, contains('SWE405 pindah ke B2-101'));
      expect(b.body, contains('kelas pengganti SWE402 jam 13:00'));
      expect(b.body, contains('Lab sheet tenggat hari ini'));
      expect(b.body, contains('FYP report tenggat besok'));
      expect(
        _composer(withClasses: false, language: 'id').morning(thu).body,
        startsWith('Hari bebas'),
      );
    });

    test('no name → plain greeting', () {
      final composer = BriefingComposer(
        engine: RecurrenceEngine(semester: null, courses: [], sessions: []),
        items: const [],
      );
      expect(composer.morning(thu).title, 'Morning!');
    });
  });

  group('tomorrow summary', () {
    test('describes tomorrow and totals today in the main currency', () {
      final wed = thu.addDays(-1);
      final b = _composer(
        exceptions: busyThursday,
        items: items,
        expenses: [
          _expense('e1', 850, wed.toDateTime(12 * 60)),
          _expense('e2', 400, wed.toDateTime(18 * 60)),
          _expense('e3', 99999, wed.toDateTime(9 * 60), currency: 'IDR'),
          _expense('e4', 1000, thu.toDateTime(9 * 60)),
        ],
      ).tomorrowSummary(wed);
      expect(b.title, 'A little peek at tomorrow');
      expect(b.body, startsWith('2 classes tomorrow — SWE401 cancelled'));
      // Deadline distances are counted from today (Wednesday).
      expect(b.body, contains('Lab sheet due tomorrow'));
      expect(b.body, contains('FYP report due in 2 days'));
      expect(b.body, endsWith("Today's spending: MYR 12.50."));
    });

    test('free tomorrow and nothing spent', () {
      final b = _composer(withClasses: false).tomorrowSummary(thu);
      expect(b.body, startsWith('Nothing scheduled tomorrow'));
      expect(b.body, endsWith('No spending recorded today.'));
    });
  });

  test('close day counts today\'s tasks', () {
    final c = _composer(
      items: [
        _task('a', 'A', due: thu.toDateTime(12 * 60)),
        _task('b', 'B', due: thu.toDateTime(13 * 60), done: true),
      ],
      expenses: [_expense('e', 1250, thu.toDateTime(13 * 60))],
    );
    expect(
      c.closeDay(thu).body,
      '1 of 2 tasks done — the rest can move to tomorrow. '
      "Today's spending: MYR 12.50.",
    );
    expect(_composer().closeDay(thu).body, startsWith('No tasks today'));
  });

  test('class reminder text', () {
    final c = _composer(exceptions: busyThursday);
    final swe405 = c.engine
        .occurrencesOn(thu)
        .firstWhere((o) => o.course.code == 'SWE405');
    final b = c.classReminder(swe405, 15);
    expect(b.title, 'SWE405 in 15 min');
    expect(
      b.body,
      'Virtual Reality Technology and Application · 15:00–18:00 · B2-101 · '
      'room changed',
    );
  });

  test('LocalDate helpers used by the composer stay calendar-safe', () {
    expect(thu, const LocalDate(2026, 10, 22));
  });
}
