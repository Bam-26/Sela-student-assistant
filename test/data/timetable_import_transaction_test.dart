@Tags(['db'])
library;

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/data/db/database.dart';
import 'package:sela/domain/engines/free_slot_finder.dart';
import 'package:sela/domain/engines/suggestion_engine.dart';
import 'package:sela/domain/entities/semester.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/importers/xmum_timetable_parser.dart';
import 'package:sela/features/schedule/providers.dart';
import 'package:sela/features/suggestions/providers.dart';

import '../helpers/fake_clock.dart';
import '../helpers/sample_data.dart';

const _import = XmumParseResult(
  sessions: [
    XmumParsedSession(
      weekday: 1,
      startMinutes: 600,
      endMinutes: 720,
      code: 'SWE403',
      title: 'Imported Data Mining',
      isElective: false,
      weekStart: 1,
      weekEnd: 14,
    ),
    XmumParsedSession(
      weekday: 2,
      startMinutes: 780,
      endMinutes: 900,
      code: 'SWE403',
      title: 'Imported Data Mining',
      isElective: false,
      weekStart: 1,
      weekEnd: 14,
    ),
  ],
);

void main() {
  late AppDatabase db;
  late ProviderContainer scope;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    var nextId = 0;
    scope = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        idGeneratorProvider.overrideWithValue(() => 'import-${nextId++}'),
        clockProvider.overrideWithValue(FakeClock(DateTime(2026, 10, 19, 9))),
      ],
    );
    addTearDown(() async {
      scope.dispose();
      await db.close();
    });
  });

  for (final stale in [false, true]) {
    test(
      'suggestion acceptance rolls back on ${stale ? 'stale item' : 'feedback failure'}',
      () async {
        final repo = scope.read(itemRepositoryProvider);
        final original = Sample.task().copyWith(
          done: false,
          doneAt: null,
          startAt: null,
          endAt: null,
        );
        await repo.save(original);
        final suggestion = suggest(
          date: const LocalDate(2026, 10, 19),
          now: DateTime(2026, 10, 19, 9),
          slots: const [MinuteRange(540, 720)],
          tasks: [original],
        ).first;
        final current = stale
            ? original.copyWith(title: 'Edited meanwhile')
            : original;
        if (stale) {
          await repo.save(current);
        } else {
          await db.customStatement(
            "CREATE TRIGGER fail_feedback BEFORE INSERT ON suggestion_feedback BEGIN SELECT RAISE(ABORT, 'injected feedback failure'); END",
          );
        }
        await expectLater(
          scope.read(suggestionActionsProvider).putHere(suggestion),
          throwsA(
            anyOf(
              isA<StateError>(),
              predicate<Object>(
                (e) => e.toString().contains('injected feedback failure'),
              ),
            ),
          ),
        );
        expect(await repo.getById(original.id), current);
        expect(
          await scope.read(suggestionFeedbackRepositoryProvider).getAll(),
          isEmpty,
        );
      },
    );
  }

  for (final kind in [SuggestionKind.meal, SuggestionKind.rest]) {
    test('$kind scheduling rolls back when feedback fails', () async {
      await db.customStatement(
        "CREATE TRIGGER fail_feedback BEFORE INSERT ON suggestion_feedback BEGIN SELECT RAISE(ABORT, 'injected feedback failure'); END",
      );
      final suggestion = Suggestion(
        slot: const MinuteRange(720, 840),
        window: const MinuteRange(720, 780),
        startMinutes: 720,
        kind: kind,
        reason: kind == SuggestionKind.meal
            ? SuggestionReason.mealTime
            : SuggestionReason.breather,
        needsMinutes: 30,
        meal: kind == SuggestionKind.meal ? MealType.lunch : null,
      );
      await expectLater(
        scope.read(suggestionActionsProvider).putHere(suggestion),
        throwsA(
          predicate<Object>(
            (e) => e.toString().contains('injected feedback failure'),
          ),
        ),
      );
      expect(await scope.read(itemRepositoryProvider).getAll(), isEmpty);
      expect(
        await scope.read(suggestionFeedbackRepositoryProvider).getAll(),
        isEmpty,
      );
    });
  }

  test(
    'concurrent meal acceptance across different slots creates one meal',
    () async {
      Suggestion lunch(int start) => Suggestion(
        slot: MinuteRange(start, 840),
        window: MinuteRange(start, 840),
        startMinutes: start,
        kind: SuggestionKind.meal,
        reason: SuggestionReason.mealTime,
        needsMinutes: 30,
        meal: MealType.lunch,
      );
      final actions = scope.read(suggestionActionsProvider);
      final results = await Future.wait([
        actions.putHere(lunch(720)),
        actions.putHere(lunch(750)),
      ]);
      expect(results[0], results[1]);
      expect(await scope.read(itemRepositoryProvider).getAll(), hasLength(1));
      expect(
        await scope.read(suggestionFeedbackRepositoryProvider).getAll(),
        hasLength(1),
      );
    },
  );

  Future<void> seedSchedule() async {
    final repo = scope.read(scheduleRepositoryProvider);
    await repo.saveSemester(Sample.semester());
    await repo.saveSemester(Sample.semester(id: 'sem-2', isActive: false));
    await repo.saveCourse(Sample.course());
    await repo.saveCourse(Sample.course(id: 'other', code: 'MAT101'));
    await repo.saveSession(Sample.session());
    await repo.saveSession(
      Sample.session(id: 'other-session', courseId: 'other'),
    );
    await repo.saveSession(
      Sample.session(id: 'other-semester', semesterId: 'sem-2'),
    );
    await repo.saveException(Sample.exception());
    await repo.saveException(
      Sample.exception(
        id: 'other-change',
        sessionId: 'other-session',
        courseId: 'other',
      ),
    );
    await repo.saveException(
      Sample.exception(
        id: 'other-semester-change',
        sessionId: 'other-semester',
      ),
    );
  }

  for (final failure in ['course update', 'second session']) {
    test('failed import at $failure rolls back every schedule table', () async {
      await seedSchedule();
      final repo = scope.read(scheduleRepositoryProvider);
      final before = await repo.snapshot();
      final trigger = failure == 'course update'
          ? '''CREATE TRIGGER fail_import BEFORE UPDATE ON courses
               WHEN NEW.title = 'Imported Data Mining'
               BEGIN SELECT RAISE(ABORT, 'injected import failure'); END'''
          : '''CREATE TRIGGER fail_import BEFORE INSERT ON class_sessions
               WHEN NEW.weekday = 2
               BEGIN SELECT RAISE(ABORT, 'injected import failure'); END''';
      await db.customStatement(trigger);

      await expectLater(
        scope
            .read(timetableActionsProvider)
            .importXmum(
              _import,
              Sample.semester().copyWith(name: 'Changed semester'),
            ),
        throwsA(
          predicate<Object>(
            (error) => error.toString().contains('injected import failure'),
          ),
        ),
      );

      final after = await repo.snapshot();
      expect(after.semesters, before.semesters);
      expect(after.courses, before.courses);
      expect(after.sessions, before.sessions);
      expect(after.exceptions, before.exceptions);

      // A retry after the failure is removed commits the complete import.
      await db.customStatement('DROP TRIGGER fail_import');
      final plan = await scope
          .read(timetableActionsProvider)
          .importXmum(_import, Sample.semester());
      expect(plan.sessions, hasLength(2));
      expect(await repo.getSessions(semesterId: 'sem-1'), hasLength(3));
    });
  }

  test(
    'successful reimport preserves unrelated sessions and exceptions',
    () async {
      await seedSchedule();
      final repo = scope.read(scheduleRepositoryProvider);
      final actions = scope.read(timetableActionsProvider);
      final semester = Sample.semester().copyWith(name: 'Updated semester');
      await actions.importXmum(_import, semester);
      await actions.importXmum(_import, semester);

      final snapshot = await repo.snapshot();
      expect(await repo.getActiveSemester(), semester);
      expect(snapshot.courses, hasLength(2));
      expect(
        snapshot.courses.singleWhere((c) => c.code == 'SWE403').colorIndex,
        3,
      );
      expect(
        snapshot.courses.singleWhere((c) => c.code == 'SWE403').title,
        'Imported Data Mining',
      );
      expect(snapshot.sessions, hasLength(4));
      expect(
        snapshot.sessions,
        contains(Sample.session(id: 'other-session', courseId: 'other')),
      );
      expect(
        snapshot.sessions,
        contains(Sample.session(id: 'other-semester', semesterId: 'sem-2')),
      );
      expect(
        snapshot.exceptions.map((e) => e.id),
        unorderedEquals(['other-change', 'other-semester-change']),
      );
      expect(
        snapshot.sessions
            .where(
              (s) => s.semesterId == 'sem-1' && s.courseId == 'course-swe403',
            )
            .map((s) => s.weekday),
        [1, 2],
      );
    },
  );

  test(
    'failed import of a new semester preserves the previous active semester',
    () async {
      await seedSchedule();
      await db.customStatement(
        '''CREATE TRIGGER fail_import BEFORE INSERT ON class_sessions
      WHEN NEW.semester_id = 'new-semester'
      BEGIN SELECT RAISE(ABORT, 'injected import failure'); END''',
      );
      final repo = scope.read(scheduleRepositoryProvider);
      final before = await repo.snapshot();

      await expectLater(
        scope
            .read(timetableActionsProvider)
            .importXmum(_import, Sample.semester(id: 'new-semester')),
        throwsA(
          predicate<Object>(
            (error) => error.toString().contains('injected import failure'),
          ),
        ),
      );

      expect(await repo.getActiveSemester(), Sample.semester());
      expect(await repo.getSemesters(), before.semesters);
      expect(await repo.getCourses(), before.courses);
      expect(await repo.getSessions(), before.sessions);
      expect(await repo.getExceptions(), before.exceptions);
    },
  );

  test(
    'concurrent imports reuse courses and leave one complete set of sessions',
    () async {
      final actions = scope.read(timetableActionsProvider);
      final Semester semester = Sample.semester();
      await Future.wait([
        actions.importXmum(_import, semester),
        actions.importXmum(_import, semester),
      ]);

      final repo = scope.read(scheduleRepositoryProvider);
      final courses = await repo.getCourses();
      final sessions = await repo.getSessions(semesterId: semester.id);
      expect(courses, hasLength(1));
      expect(sessions, hasLength(2));
      expect(sessions.map((s) => s.courseId).toSet(), {courses.single.id});
      expect(sessions.map((s) => s.weekday), [1, 2]);
    },
  );
}
