import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/free_slot_finder.dart';
import 'package:sela/domain/engines/rule_extractor.dart';
import 'package:sela/domain/engines/suggestion_engine.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/suggestion_feedback.dart';
import 'package:sela/domain/entities/time_types.dart';

const day = LocalDate(2026, 10, 19);
final morning = DateTime(2026, 10, 19, 8);

int t(int h, [int m = 0]) => h * 60 + m;

MinuteRange slot(int startH, int endH, [int startM = 0, int endM = 0]) =>
    MinuteRange(t(startH, startM), t(endH, endM));

Item task(
  String id,
  String title, {
  int? estimate,
  DateTime? due,
  DateTime? startAt,
  List<String> tags = const [],
  bool done = false,
  ItemType type = ItemType.task,
}) => Item(
  id: id,
  type: type,
  title: title,
  estimateMinutes: estimate,
  dueAt: due,
  startAt: startAt,
  tags: tags,
  done: done,
  createdAt: DateTime(2026, 10, 1),
  updatedAt: DateTime(2026, 10, 1),
);

List<Suggestion> run({
  required List<MinuteRange> slots,
  List<Item> tasks = const [],
  List<Item> someday = const [],
  String rules = '',
  List<SuggestionFeedback> feedback = const [],
  DateTime? now,
}) => suggest(
  date: day,
  now: now ?? morning,
  slots: slots,
  tasks: tasks,
  someday: someday,
  rules: extractRules(rules),
  feedback: feedback,
);

Iterable<String?> ids(List<Suggestion> s) => s.map((x) => x.item?.id);

void main() {
  final paper = task('p', 'FYP paper', due: DateTime(2026, 10, 21, 23, 59));
  const paperRules = 'Paper writing needs at least 2 hours';

  test('1h slot + paper task needing 2h → not suggested', () {
    final s = run(slots: [slot(9, 10)], tasks: [paper], rules: paperRules);
    expect(ids(s), isNot(contains('p')));
  });

  test('2h slot → suggested, needs 2h from the rule', () {
    final s = run(slots: [slot(9, 11)], tasks: [paper], rules: paperRules);
    expect(s.single.item, paper);
    expect(s.single.kind, SuggestionKind.doTask);
    expect(s.single.needsMinutes, 120);
    expect(s.single.minBlockMinutes, 120);
    expect(s.single.startMinutes, t(9));
    expect(s.single.reason, SuggestionReason.dueInDays);
    expect(s.single.dueInDays, 2);
  });

  test('task without estimate needs the 30 min default', () {
    final s = run(slots: [slot(9, 9, 0, 30)], tasks: [task('a', 'Email')]);
    expect(s.single.needsMinutes, defaultSuggestionMinutes);
    expect(s.single.reason, SuggestionReason.noDueDate);
  });

  test('1h slot at 12:00 → no meal suggestion (meal rule)', () {
    final s = run(
      slots: [slot(12, 13)],
      rules: "If a gap is only 1 hour, don't suggest eating.",
    );
    expect(s.where((x) => x.kind == SuggestionKind.meal), isEmpty);
  });

  test('90 min slot at 12:30 → meal allowed', () {
    final s = run(
      slots: [slot(12, 14, 30)],
      rules: "If a gap is only 1 hour, don't suggest eating.",
      now: DateTime(2026, 10, 19, 12),
    );
    expect(s.first.kind, SuggestionKind.meal);
    expect(s.first.startMinutes, t(12, 30));
  });

  test('meal only in lunch/dinner windows, once per window', () {
    final s = run(
      slots: [slot(15, 17), slot(18, 20), slot(20, 23)],
      now: DateTime(2026, 10, 19, 17),
    );
    final meals = s.where((x) => x.kind == SuggestionKind.meal).toList();
    expect(meals.single.slot, slot(18, 20));
  });

  test('quiet after 22:00 blocks evening study', () {
    final late = task('l', 'Read chapter 3', estimate: 60);
    final blocked = run(
      slots: [slot(22, 23)],
      tasks: [late],
      rules: 'No study suggestions after 22:00.\nLong essay needs at least 90 minutes.',
    );
    expect(ids(blocked), isNot(contains('l')));
    final clipped = run(
      slots: [slot(21, 23)],
      tasks: [late, task('m', 'Long essay', estimate: 90)],
      rules: 'No study suggestions after 22:00.\nLong essay needs at least 90 minutes.',
    );
    expect(ids(clipped), ['l']);
  });

  test('quiet before moves the placement', () {
    final s = run(
      slots: [slot(7, 10)],
      tasks: [task('a', 'Revise', estimate: 60)],
      rules: 'No suggestions before 8:30am',
    );
    expect(s.single.startMinutes, t(8, 30));
  });

  test('dismissed task is not re-suggested today', () {
    final a = task('a', 'Revise', estimate: 60);
    final s = run(
      slots: [slot(9, 11), slot(14, 16)],
      tasks: [a],
      feedback: [
        SuggestionFeedback(
          id: 'f',
          date: day,
          slotStartMinutes: t(9),
          itemId: 'a',
          action: SuggestionAction.dismissed,
        ),
      ],
    );
    expect(ids(s), isNot(contains('a')));
  });

  test('later skips only that slot; feedback of other days ignored', () {
    final a = task('a', 'Revise', estimate: 60);
    final s = run(
      slots: [slot(9, 11), slot(14, 16)],
      tasks: [a],
      feedback: [
        SuggestionFeedback(
          id: 'f',
          date: day,
          slotStartMinutes: t(9),
          itemId: 'a',
          action: SuggestionAction.later,
        ),
        SuggestionFeedback(
          id: 'g',
          date: day.addDays(-1),
          slotStartMinutes: t(14),
          itemId: 'a',
          action: SuggestionAction.dismissed,
        ),
      ],
    );
    expect(s.single.slot, slot(14, 16));
  });

  test('urgency ordering: overdue, today, tomorrow, later, undated', () {
    final s = run(
      slots: [slot(8, 11)],
      tasks: [
        task('none', 'Undated', estimate: 30),
        task('week', 'In 5 days', estimate: 30, due: DateTime(2026, 10, 24)),
        task('tmr', 'Tomorrow', estimate: 30, due: DateTime(2026, 10, 20, 9)),
        task('over', 'Overdue', estimate: 30, due: DateTime(2026, 10, 18)),
        task('today', 'Today', estimate: 30, due: DateTime(2026, 10, 19, 20)),
        task('far', 'Too far', estimate: 30, due: DateTime(2026, 11, 20)),
      ],
    );
    expect(ids(s), ['over', 'today', 'tmr', 'week', 'none']);
    expect(s.first.reason, SuggestionReason.overdue);
  });

  test('each task is offered once, in its first fitting slot', () {
    final s = run(
      slots: [slot(9, 10), slot(15, 18)],
      rules: 'Long needs at least 2 hours.',
      tasks: [
        task('short', 'Short', estimate: 30),
        task('long', 'Long', estimate: 120),
      ],
    );
    expect(s.map((x) => (x.item?.id, x.slot.start)), [
      ('short', t(9)),
      ('long', t(15)),
    ]);
  });

  test('done, scheduled and non-task items are skipped', () {
    final s = run(
      slots: [slot(8, 11)],
      tasks: [
        task('d', 'Done', done: true),
        task('s', 'Scheduled', startAt: DateTime(2026, 10, 19, 15)),
        task('e', 'Event', type: ItemType.event),
      ],
    );
    expect(s, isEmpty);
  });

  test('someday fallback when no task fits', () {
    final idea = task('i', 'Learn Docker', type: ItemType.someday);
    final s = run(
      slots: [slot(9, 10)],
      tasks: [task('big', 'Big', estimate: 180)],
      rules: 'Big needs at least 3 hours.',
      someday: [idea],
    );
    expect(s.single.kind, SuggestionKind.someday);
    expect(s.single.item, idea);
    expect(s.single.reason, SuggestionReason.somedayIdea);

    final withTask = run(
      slots: [slot(9, 10)],
      tasks: [task('a', 'A', estimate: 30)],
      someday: [idea],
    );
    expect(ids(withTask), ['a']);
  });

  test('tiny gap with nothing to do → breather; < 15 min ignored', () {
    final s = run(
      slots: [slot(9, 9, 0, 20), slot(10, 10, 0, 10)],
      tasks: [task('a', 'A', estimate: 60)],
    );
    expect(s.single.kind, SuggestionKind.rest);
    expect(s.single.slot, slot(9, 9, 0, 20));
  });

  test('now trims today, rounds placement to 5 min; past days empty', () {
    final s = run(
      slots: [slot(9, 11, 0, 30)],
      tasks: [task('a', 'A', estimate: 60)],
      now: DateTime(2026, 10, 19, 10, 2),
    );
    expect(s.single.window, MinuteRange(t(10, 2), t(11, 30)));
    expect(s.single.startMinutes, t(10, 5));
    expect(s.single.slot, slot(9, 11, 0, 30));
    expect(
      run(
        slots: [slot(9, 12)],
        tasks: [task('a', 'A')],
        now: DateTime(2026, 10, 20, 8),
      ),
      isEmpty,
    );
  });
}
