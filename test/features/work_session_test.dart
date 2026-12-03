import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/work_session.dart';
import 'package:sela/domain/parsing/parse_outcome.dart';
import 'package:sela/features/input/providers.dart';
import 'package:sela/features/items/widgets/item_editor_sheet.dart';
import 'package:sela/features/items/widgets/work_session_sheet.dart';

import '../helpers/fake_clock.dart';
import '../helpers/fake_data.dart';
import '../helpers/pump_app.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  final now = DateTime(2026, 12, 2, 12);
  Item task() => Item(
    id: 'task',
    type: ItemType.task,
    title: 'Tugas big data',
    dueAt: DateTime(2026, 12, 5, 22),
    createdAt: now,
    updatedAt: now,
  );
  Future<ProviderContainer> setup(WidgetTester tester) async {
    tester.view.physicalSize = const Size(480, 1300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.items.save(task());
    await pumpSelaApp(tester, data: data, clock: FakeClock(now));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    return ProviderScope.containerOf(
      tester.element(find.byKey(const ValueKey('smartInputField'))),
    );
  }

  testWidgets(
    'explicit and gap-based work commands schedule existing task, not deadline',
    (tester) async {
      final scope = await setup(tester);
      final smart = scope.read(smartInputProvider);
      final parsed = await smart.parseLocal(
        'kerjakan tugas big data hari ini jam 14:00 selama 2 jam',
      );
      expect(parsed.scheduleWork, isTrue);
      expect(parsed.changeTarget?.id, 'task');
      expect(parsed.start, 840);
      expect(parsed.end, 960);
      expect(await smart.save(parsed), isA<ItemOutcome>());
      final stored = (await scope
          .read(itemRepositoryProvider)
          .getById('task'))!;
      expect(stored.dueAt, task().dueAt);
      expect(stored.sessions.single.startAt, DateTime(2026, 12, 2, 14));
      final gap = await smart.parseLocal(
        'hari ini mau kerjain tugas big data selama 1 jam',
      );
      expect(gap.scheduleWork, isTrue);
      expect(gap.changeTarget?.id, 'task');
      expect(gap.end! - gap.start!, 60);
      expect(gap.start, lessThan(840));
      expect(await smart.save(parsed), isA<ProblemOutcome>()); // stale preview
    },
  );

  testWidgets('missing and ambiguous work targets never create new tasks', (
    tester,
  ) async {
    final scope = await setup(tester);
    final repo = scope.read(itemRepositoryProvider);
    final smart = scope.read(smartInputProvider);
    final missing = await smart.parseLocal(
      'kerjakan tugas tidak ada hari ini jam 14:00 selama 2 jam',
    );
    expect(await smart.save(missing), isA<ProblemOutcome>());
    await repo.save(task().copyWith(id: 'duplicate'));
    final ambiguous = await smart.parseLocal(
      'kerjakan tugas big data hari ini jam 14:00 selama 2 jam',
    );
    expect(await smart.save(ambiguous), isA<ProblemOutcome>());
    expect((await repo.getAll()), hasLength(2));
  });

  testWidgets('slang deadline postponement leaves the work session unchanged', (
    tester,
  ) async {
    final scope = await setup(tester);
    final repo = scope.read(itemRepositoryProvider);
    final session = WorkSession(
      id: 'work',
      startAt: DateTime(2026, 12, 2, 14),
      endAt: DateTime(2026, 12, 2, 16),
    );
    for (final wording in [
      'dimundurin',
      'di mundurin',
      'dimundurkan',
      'di mundurkan',
    ]) {
      await repo.save(task().copyWith(workSessions: [session]));
      final smart = scope.read(smartInputProvider);
      final parsed = await smart.parseLocal(
        'tugas big data deadline $wording jadi jam 9 malam',
      );
      expect(await smart.save(parsed), isA<ItemOutcome>());
      final saved = (await repo.getById('task'))!;
      expect(saved.dueAt, DateTime(2026, 12, 5, 21));
      expect(saved.sessions, [session]);
    }
  });

  testWidgets('an unspecified task time change asks deadline or work session', (
    tester,
  ) async {
    final scope = await setup(tester);
    final original = task().copyWith(
      workSessions: [
        WorkSession(
          id: 'work',
          startAt: DateTime(2026, 12, 2, 14),
          endAt: DateTime(2026, 12, 2, 16),
        ),
      ],
    );
    await scope.read(itemRepositoryProvider).save(original);
    final smart = scope.read(smartInputProvider);
    final parsed = await smart.parseLocal(
      'tugas big data dimundurin jadi jam 9 malam',
    );
    final outcome = await smart.save(parsed);
    expect(
      outcome,
      isA<ProblemOutcome>().having(
        (p) => p.problem,
        'problem',
        ParseProblem.needsTaskTimePurpose,
      ),
    );
    expect(await scope.read(itemRepositoryProvider).getById('task'), original);
  });

  testWidgets(
    'task preview picks one deadline time without asking an end time',
    (tester) async {
      await setup(tester);
      await tester.enterText(
        find.byKey(const ValueKey('smartInputField')),
        'tugas baru, deadline besok jam 9 malam',
      );
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('chip-time')));
      await settle(tester);
      expect(find.text('DEADLINE TIME'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('timeConfirm')));
      await settle(tester);
      expect(find.byKey(const ValueKey('selaTimePicker')), findsNothing);
      expect(find.byKey(const ValueKey('previewCard')), findsOneWidget);
    },
  );

  testWidgets(
    'task editor shows deadline only; work session has custom duration and shared pickers',
    (tester) async {
      final scope = await setup(tester);
      final context = tester.element(
        find.byKey(const ValueKey('smartInputField')),
      );
      unawaited(showItemEditor(context, item: task()));
      await settle(tester);
      expect(find.text('Deadline'), findsOneWidget);
      expect(find.byKey(const ValueKey('itemTimed')), findsNothing);
      expect(find.byKey(const ValueKey('itemEndDate')), findsNothing);
      expect(find.byKey(const ValueKey('scheduleWork')), findsOneWidget);
      Navigator.of(tester.element(find.byKey(const ValueKey('itemTitle'))))
          .pop();
      await settle(tester);
      unawaited(
        showWorkSessionEditor(context, task: task(), startMinutes: 840),
      );
      await settle(tester);
      expect(find.text('WORK SESSION'), findsOneWidget);
      expect(find.text('Wed, 2 Dec'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('workCustomDuration')));
      await settle(tester);
      await tester.enterText(find.byKey(const ValueKey('workHours')), '2');
      await tester.enterText(find.byKey(const ValueKey('workMinutes')), '15');
      await tester.tap(find.byKey(const ValueKey('workSave')));
      await settle(tester);
      final saved = (await scope.read(itemRepositoryProvider).getById('task'))!;
      expect(saved.sessions.single.endAt, DateTime(2026, 12, 2, 16, 15));
      expect(saved.dueAt, task().dueAt);
      if (!context.mounted) return;
      unawaited(
        showWorkSessionEditor(
          context,
          task: saved,
          session: saved.sessions.single,
        ),
      );
      await settle(tester);
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('workHours')))
            .controller!
            .text,
        '2',
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('workMinutes')))
            .controller!
            .text,
        '15',
      );
    },
  );
}
