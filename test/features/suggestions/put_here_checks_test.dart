import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/free_slot_finder.dart';
import 'package:sela/domain/engines/suggestion_engine.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/entities/work_session.dart';
import 'package:sela/features/items/work_session_actions.dart';
import 'package:sela/features/suggestions/providers.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_data.dart';

/// Monday 19 Oct 2026, 09:00.
final now = DateTime(2026, 10, 19, 9);
const today = LocalDate(2026, 10, 19);

Item task({required DateTime due}) => Item(
  id: 'report',
  type: ItemType.task,
  title: 'Report',
  dueAt: due,
  createdAt: DateTime(2026, 10, 1),
  updatedAt: DateTime(2026, 10, 1),
);

List<Suggestion> taskSuggestions(Item t, MinuteRange slot) => [
  for (final s in suggest(date: today, now: now, slots: [slot], tasks: [t]))
    if (s.kind == SuggestionKind.doTask) s,
];

SuggestionActions actions(
  FakeData data,
  Future<void> Function(Item, WorkSession)? check,
) => SuggestionActions(
  data.items,
  data.feedback,
  FakeClock(now),
  () => 'w',
  transaction: (action) => action(),
  checkWork: check,
);

void main() {
  group('engine', () {
    final dueAt13 = task(due: DateTime(2026, 10, 19, 13));

    test('no slot that ends after a deadline still ahead', () {
      expect(taskSuggestions(dueAt13, const MinuteRange(840, 900)), isEmpty);
    });

    test('a slot that ends by the deadline is still offered', () {
      final s = taskSuggestions(dueAt13, const MinuteRange(600, 660)).single;
      expect(s.startMinutes + s.needsMinutes, lessThanOrEqualTo(13 * 60));
    });

    test('an overdue task is still offered, marked overdue', () {
      final overdue = task(due: DateTime(2026, 10, 19, 8));
      final s = taskSuggestions(overdue, const MinuteRange(840, 900)).single;
      expect(s.reason, SuggestionReason.overdue);
    });
  });

  group('Put here', () {
    Future<(FakeData, Suggestion)> setUpTask(DateTime due) async {
      final data = FakeData();
      final t = task(due: due);
      await data.items.save(t);
      final s = Suggestion(
        slot: const MinuteRange(840, 900),
        window: const MinuteRange(840, 900),
        startMinutes: 840,
        kind: SuggestionKind.doTask,
        reason: SuggestionReason.dueToday,
        needsMinutes: 30,
        item: t,
      );
      return (data, s);
    }

    test('re-checks the session and refuses a clash', () async {
      final (data, s) = await setUpTask(DateTime(2026, 10, 20, 23, 59));
      WorkSession? checked;
      await expectLater(
        actions(data, (task, session) async {
          checked = session;
          throw const WorkSessionWarning(conflict: true, afterDeadline: false);
        }).putHere(s),
        throwsA(isA<WorkSessionWarning>()),
      );
      expect(checked!.startAt, DateTime(2026, 10, 19, 14));
      expect(checked!.endAt, DateTime(2026, 10, 19, 14, 30));
      expect((await data.items.getAll()).single.workSessions, isEmpty);
      expect(await data.feedback.getAll(), isEmpty);
    });

    test('refuses ending after a deadline still ahead', () async {
      final (data, s) = await setUpTask(DateTime(2026, 10, 19, 13));
      await expectLater(
        actions(data, (task, session) async {
          throw const WorkSessionWarning(conflict: false, afterDeadline: true);
        }).putHere(s),
        throwsA(isA<WorkSessionWarning>()),
      );
      expect((await data.items.getAll()).single.workSessions, isEmpty);
    });

    test('an overdue task may be planned after its deadline', () async {
      final (data, s) = await setUpTask(DateTime(2026, 10, 19, 8));
      final moved = await actions(data, (task, session) async {
        throw const WorkSessionWarning(conflict: false, afterDeadline: true);
      }).putHere(s);
      expect(moved!.workSessions.single.startAt, DateTime(2026, 10, 19, 14));
      expect(await data.feedback.getAll(), hasLength(1));
    });

    test('a clean check saves the session', () async {
      final (data, s) = await setUpTask(DateTime(2026, 10, 20, 23, 59));
      final moved = await actions(data, (task, session) async {}).putHere(s);
      expect(moved!.workSessions.single.id, 'w');
    });
  });
}
