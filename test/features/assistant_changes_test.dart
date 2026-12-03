import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/recurrence_engine.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/class_exception.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/parsing/parse_outcome.dart';
import 'package:sela/domain/parsing/parse_result.dart';
import 'package:sela/features/input/providers.dart';

import '../helpers/fake_clock.dart';
import '../helpers/fake_data.dart';
import '../helpers/pump_app.dart';
import '../helpers/sample_data.dart';

void main() {
  testWidgets(
    'class command moves one occurrence and preserves future sessions',
    (tester) async {
      final now = DateTime(2026, 12, 2, 10);
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      final course = Sample.course().copyWith(title: 'Big Data');
      final semester = Sample.semester();
      final session = Sample.session(weekday: 4, startMinutes: 420);
      await data.schedule.saveSemester(semester);
      await data.schedule.saveCourse(course);
      await data.schedule.saveSession(session);
      await pumpSelaApp(tester, data: data, clock: FakeClock(now));
      final input = ProviderScope.containerOf(
        tester.element(find.byKey(const ValueKey('smartInputField'))),
      ).read(smartInputProvider);
      final r = await input.parseLocal(
        'kelas big data besok jam 7 diundur jam 9 di A3-204',
      );
      expect(r.changeExisting, isTrue);
      final outcome = await input.save(r);
      expect(outcome, isA<ClassChangeOutcome>());
      final change = (outcome as ClassChangeOutcome).exception;
      expect(change.kind, ClassExceptionKind.rescheduled);
      expect(change.newStartMinutes, 540);
      expect(change.newVenue, 'A3-204');
      final engine = RecurrenceEngine(
        semester: semester,
        courses: [course],
        sessions: [session],
        exceptions: await data.schedule.getExceptions(),
      );
      expect(
        engine.occurrencesOn(change.date.addDays(7)).single.startMinutes,
        420,
      );
      expect(await data.items.getAll(), isEmpty);
      final again = await input.parseLocal(
        'kelas big data besok diundur jam 11',
      );
      expect(await input.save(again), isA<ClassChangeOutcome>());
      expect((await data.schedule.getExceptions()).length, 1);
      final cancel = await input.parseLocal('kelas big data besok di cancel');
      expect(await input.save(cancel), isA<ClassChangeOutcome>());
      expect(
        (await data.schedule.getExceptions()).single.kind,
        ClassExceptionKind.cancelled,
      );
    },
  );
  testWidgets(
    'postponement updates existing deadline and rejects missing/ambiguous/stale targets',
    (tester) async {
      final now = DateTime(2026, 12, 2, 10);
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      final task = Item(
        id: 'study',
        type: ItemType.task,
        title: 'Tugas belajar',
        dueAt: DateTime(2026, 12, 3, 7),
        createdAt: now,
        updatedAt: now,
      );
      await data.items.save(task);
      await pumpSelaApp(tester, data: data, clock: FakeClock(now));
      final container = ProviderScope.containerOf(
        tester.element(find.byKey(const ValueKey('smartInputField'))),
      );
      final input = container.read(smartInputProvider);
      final parsed = await input.parseLocal(
        'tugas belajar besok jam 7 diundur jam 9',
      );
      expect(parsed.changeExisting, isTrue);
      expect(parsed.changeTarget, task);
      expect(await input.save(parsed), isA<ItemOutcome>());
      expect((await data.items.getAll()).length, 1);
      await data.items.save(task.copyWith(id: 'duplicate'));
      final ambiguous = await input.parseLocal(
        'tugas belajar diundur besok jam 9',
      );
      expect(ambiguous.changeTarget, isNull);
      expect(await input.save(ambiguous), isA<ProblemOutcome>());
      await data.items.delete('duplicate');
      expect(
        (await data.items.getById('study'))!.dueAt,
        DateTime(2026, 12, 3, 9),
      );
      expect(await input.save(parsed), isA<ProblemOutcome>());
      final missing = await input.parseLocal(
        'tugas unknown diundur besok jam 9',
      );
      expect(await input.save(missing), isA<ProblemOutcome>());
      final cancel = await input.parseLocal('kelas big data besok di cancel');
      expect(cancel.type, ParseType.classCancel);
      expect(await input.save(cancel), isA<ProblemOutcome>());
      expect((await data.items.getAll()).length, 1);
    },
  );
}
