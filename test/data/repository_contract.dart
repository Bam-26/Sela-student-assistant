import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/item_change.dart';
import 'package:sela/domain/entities/rules_doc.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/repositories/expense_repository.dart';
import 'package:sela/domain/repositories/item_repository.dart';
import 'package:sela/domain/repositories/rules_repository.dart';
import 'package:sela/domain/repositories/schedule_repository.dart';
import 'package:sela/domain/repositories/settings_repository.dart';
import 'package:sela/domain/repositories/suggestion_feedback_repository.dart';

import '../helpers/sample_data.dart';

/// One implementation of every repository interface (fake or Drift).
class RepoSet {
  RepoSet({
    required this.items,
    required this.expenses,
    required this.schedule,
    required this.rules,
    required this.settings,
    required this.feedback,
    this.dispose,
  });

  final ItemRepository items;
  final ExpenseRepository expenses;
  final ScheduleRepository schedule;
  final RulesRepository rules;
  final SettingsRepository settings;
  final SuggestionFeedbackRepository feedback;
  final Future<void> Function()? dispose;
}

/// The repository contract, written once against the interfaces.
void runRepositoryContract(Future<RepoSet> Function() create) {
  late RepoSet repos;

  setUp(() async => repos = await create());
  tearDown(() async => repos.dispose?.call());

  group('ItemRepository', () {
    test('atomic changes reject stale values and id collisions; reverse restores all rows', () async {
      final original = Sample.task();
      await repos.items.save(original);
      final completed = original.copyWith(id: 'history', done: true);
      final next = original.copyWith(title: 'Next occurrence');
      final change = ItemChange(before: [original], after: [completed, next]);
      expect(await repos.items.apply(change), isTrue);
      expect(await repos.items.getAll(), hasLength(2));
      expect(await repos.items.apply(change), isFalse);
      expect(await repos.items.apply(change.reversed), isTrue);
      expect(await repos.items.getAll(), [original]);
      expect(
        await repos.items.apply(
          ItemChange(
            before: [original],
            after: [
              next,
              completed.copyWith(id: original.id),
            ],
          ),
        ),
        isFalse,
      );
      expect(await repos.items.getAll(), [original]);
    });
    test('save, getById, update (upsert), delete', () async {
      final item = Sample.task();
      await repos.items.save(item);
      expect(await repos.items.getById(item.id), item);

      final updated = item.copyWith(title: 'Renamed', startAt: null);
      await repos.items.save(updated);
      expect(await repos.items.getById(item.id), updated);
      expect(await repos.items.getAll(), hasLength(1));

      await repos.items.delete(item.id);
      expect(await repos.items.getById(item.id), isNull);
    });

    test('lists ordered by createdAt; filter by type', () async {
      final later = Sample.note(
        id: 'n',
        createdAt: Sample.created.add(const Duration(days: 1)),
      );
      await repos.items.save(later);
      await repos.items.save(Sample.task(id: 't'));
      expect((await repos.items.getAll()).map((i) => i.id), ['t', 'n']);
      expect(
        (await repos.items.watchByType(ItemType.note).first).map((i) => i.id),
        ['n'],
      );
    });

    test('watchAll emits current list then changes', () async {
      final emissions = <int>[];
      final sub = repos.items.watchAll().listen((l) => emissions.add(l.length));
      await pumpEventQueue();
      await repos.items.save(Sample.task());
      await pumpEventQueue();
      await repos.items.save(Sample.note());
      await pumpEventQueue();
      await sub.cancel();
      expect(emissions.first, 0);
      expect(emissions.last, 2);
    });

    test('replaceAll swaps the whole set', () async {
      await repos.items.save(Sample.task(id: 'old'));
      await repos.items.replaceAll([Sample.note(id: 'new')]);
      expect((await repos.items.getAll()).map((i) => i.id), ['new']);
    });
  });

  group('ExpenseRepository', () {
    test('CRUD and newest-first ordering', () async {
      final a = Sample.expense(id: 'a', spentAt: DateTime(2026, 10, 18, 9));
      final b = Sample.expense(id: 'b', spentAt: DateTime(2026, 10, 19, 9));
      await repos.expenses.save(a);
      await repos.expenses.save(b);
      expect((await repos.expenses.getAll()).map((e) => e.id), ['b', 'a']);
      expect(await repos.expenses.getById('a'), a);

      await repos.expenses.save(a.copyWith(amountMinor: 999));
      expect((await repos.expenses.getById('a'))!.amountMinor, 999);
      await repos.expenses.delete('a');
      expect(await repos.expenses.getAll(), [b]);
    });

    test('watchBetween is [from, to)', () async {
      final day = DateTime(2026, 10, 19);
      await repos.expenses.save(Sample.expense(id: 'start', spentAt: day));
      await repos.expenses.save(
        Sample.expense(id: 'end', spentAt: day.add(const Duration(days: 1))),
      );
      await repos.expenses.save(
        Sample.expense(
          id: 'before',
          spentAt: day.subtract(const Duration(minutes: 1)),
        ),
      );
      final inDay = await repos.expenses
          .watchBetween(day, day.add(const Duration(days: 1)))
          .first;
      expect(inDay.map((e) => e.id), ['start']);
    });
  });

  group('ScheduleRepository', () {
    test('semesters: only one active at a time', () async {
      await repos.schedule.saveSemester(Sample.semester(id: 's1'));
      expect((await repos.schedule.getActiveSemester())!.id, 's1');
      await repos.schedule.saveSemester(Sample.semester(id: 's2'));
      expect((await repos.schedule.getActiveSemester())!.id, 's2');
      final all = await repos.schedule.getSemesters();
      expect(all.where((s) => s.isActive).map((s) => s.id), ['s2']);
      expect(await repos.schedule.watchActiveSemester().first, isNotNull);
    });

    test('courses ordered by code; sessions by weekday then start', () async {
      await repos.schedule.saveCourse(Sample.course(id: 'b', code: 'SWE407'));
      await repos.schedule.saveCourse(Sample.course(id: 'a', code: 'MAT101'));
      expect((await repos.schedule.getCourses()).map((c) => c.code), [
        'MAT101',
        'SWE407',
      ]);

      await repos.schedule.saveSession(
        Sample.session(id: 'sat', weekday: 6, startMinutes: 9 * 60),
      );
      await repos.schedule.saveSession(
        Sample.session(id: 'mon-late', weekday: 1, startMinutes: 14 * 60),
      );
      await repos.schedule.saveSession(
        Sample.session(id: 'mon-early', weekday: 1, startMinutes: 8 * 60),
      );
      await repos.schedule.saveSession(
        Sample.session(id: 'other-sem', semesterId: 'sem-2'),
      );
      expect(
        (await repos.schedule.getSessions(semesterId: 'sem-1'))
            .map((s) => s.id),
        ['mon-early', 'mon-late', 'sat'],
      );
      expect(await repos.schedule.watchSessions().first, hasLength(4));
    });

    test('exceptions CRUD ordered by date', () async {
      final late = Sample.exception(
        id: 'late',
        date: const LocalDate(2026, 11, 2),
      );
      final early = Sample.exception(id: 'early');
      await repos.schedule.saveException(late);
      await repos.schedule.saveException(early);
      expect(await repos.schedule.getExceptions(), [early, late]);
      await repos.schedule.deleteException('late');
      expect(await repos.schedule.watchExceptions().first, [early]);
    });

    test('cascading deletes', () async {
      await repos.schedule.saveSemester(Sample.semester());
      await repos.schedule.saveCourse(Sample.course());
      await repos.schedule.saveSession(Sample.session(id: 's1'));
      await repos.schedule.saveSession(Sample.session(id: 's2', weekday: 3));
      await repos.schedule.saveException(
        Sample.exception(id: 'e1', sessionId: 's1'),
      );
      await repos.schedule.saveException(
        Sample.exception(id: 'e2', sessionId: 's2'),
      );
      await repos.schedule.saveException(
        Sample.exception(id: 'extra', sessionId: null),
      );

      await repos.schedule.deleteSession('s1');
      expect(
        (await repos.schedule.getExceptions()).map((e) => e.id),
        unorderedEquals(['e2', 'extra']),
      );

      await repos.schedule.deleteSemester('sem-1');
      expect(await repos.schedule.getSessions(), isEmpty);
      expect((await repos.schedule.getExceptions()).map((e) => e.id), [
        'extra',
      ]);
      expect(await repos.schedule.getSemesters(), isEmpty);

      await repos.schedule.deleteCourse('course-swe403');
      expect(await repos.schedule.getExceptions(), isEmpty);
      expect(await repos.schedule.getCourses(), isEmpty);
    });

    test('snapshot and replaceAll', () async {
      await repos.schedule.saveCourse(Sample.course(id: 'old', code: 'OLD100'));
      final snap = ScheduleSnapshot(
        semesters: [Sample.semester()],
        courses: [Sample.course()],
        sessions: [Sample.session()],
        exceptions: [Sample.exception()],
      );
      await repos.schedule.replaceAll(snap);
      final got = await repos.schedule.snapshot();
      expect(got.semesters, snap.semesters);
      expect(got.courses, snap.courses);
      expect(got.sessions, snap.sessions);
      expect(got.exceptions, snap.exceptions);
    });
  });

  group('RulesRepository', () {
    test('null until saved; save replaces; clear', () async {
      expect(await repos.rules.load(), isNull);
      await repos.rules.save(Sample.rules());
      expect(await repos.rules.load(), Sample.rules());
      final edited = RulesDoc(
        markdown: 'new',
        updatedAt: DateTime(2026, 10, 20),
      );
      await repos.rules.save(edited);
      expect(await repos.rules.watch().first, edited);
      await repos.rules.clear();
      expect(await repos.rules.load(), isNull);
    });
  });

  group('SettingsRepository', () {
    test('defaults when empty (SPEC F1)', () async {
      final s = await repos.settings.load();
      expect(s, const AppSettings());
      expect(s.studyDays, {1, 2, 3, 4, 5});
      expect(s.activeStartMinutes, 7 * 60);
      expect(s.activeEndMinutes, 23 * 60);
      expect(s.currency, 'MYR');
      expect(s.morningBriefingMinutes, 7 * 60);
      expect(s.tomorrowSummaryMinutes, 22 * 60);
      expect(s.classReminderMinutes, 15);
    });

    test('save and load every field; clearing locale', () async {
      await repos.settings.save(Sample.settings());
      expect(await repos.settings.load(), Sample.settings());
      await repos.settings.save(Sample.settings().copyWith(locale: null));
      expect((await repos.settings.watch().first).locale, isNull);
    });
  });

  group('SuggestionFeedbackRepository', () {
    test('per-date queries and housekeeping', () async {
      const today = LocalDate(2026, 10, 19);
      await repos.feedback.add(Sample.feedback(id: 'b', slotStartMinutes: 900));
      await repos.feedback.add(Sample.feedback(id: 'a', slotStartMinutes: 600));
      await repos.feedback.add(
        Sample.feedback(id: 'old', date: today.addDays(-1)),
      );
      expect((await repos.feedback.getForDate(today)).map((f) => f.id), [
        'a',
        'b',
      ]);
      expect(await repos.feedback.watchForDate(today.addDays(-1)).first, [
        Sample.feedback(id: 'old', date: today.addDays(-1)),
      ]);
      await repos.feedback.deleteBefore(today);
      expect(await repos.feedback.getAll(), hasLength(2));
      await repos.feedback.replaceAll(const []);
      expect(await repos.feedback.getAll(), isEmpty);
    });
  });
}
