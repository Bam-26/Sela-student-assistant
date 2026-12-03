import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/item_draft.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/entities/work_session.dart';

final now = DateTime(2026, 10, 19, 9);
const today = LocalDate(2026, 10, 19);

void main() {
  test(
    'explicit date edit changes scheduled task deadline without losing time',
    () {
      final old = Item(
        id: 'due',
        type: ItemType.task,
        title: 'Study',
        createdAt: now,
        updatedAt: now,
        dueAt: DateTime(2026, 12, 3, 7),
        startAt: DateTime(2026, 12, 2, 7),
        endAt: DateTime(2026, 12, 2, 7, 30),
      );
      final saved = const ItemDraft(
        type: ItemType.task,
        title: 'Study',
        date: LocalDate(2026, 11, 27),
        scheduledDate: LocalDate(2026, 11, 27),
        startMinutes: 420,
        endMinutes: 450,
        dueDateEdited: true,
      ).toItem(id: old.id, now: now, existing: old);
      expect(saved.dueAt, DateTime(2026, 11, 27, 7));
      expect(saved.startAt, isNull);
      expect(saved.sessions.single.startAt, old.startAt);
      expect(saved.sessions.single.endAt, old.endAt);
    },
  );
  for (final days in [1, 3]) {
    test('editing preserves an event ending $days days later', () {
      final original = sampleEvent(days);
      final draft = ItemDraft.fromItem(original);
      expect(draft.validate(), isNull);
      final saved = draft.toItem(id: original.id, now: now, existing: original);
      expect(saved.endAt, original.endAt);
      expect(saved.courseId, original.courseId);
      expect(saved.location, original.location);
    });
  }
  test('new editor draft saves parsed course and location', () {
    final saved = const ItemDraft(
      type: ItemType.event,
      title: 'Meeting',
      date: today,
      startMinutes: 600,
      endMinutes: 660,
      courseId: 'course',
      location: 'A3-204',
    ).toItem(id: 'new', now: now);
    expect(saved.courseId, 'course');
    expect(saved.location, 'A3-204');
  });
  group('validate', () {
    test('title is required', () {
      expect(
        const ItemDraft(type: ItemType.task, title: '  ').validate(),
        DraftError.titleRequired,
      );
      expect(const ItemDraft(type: ItemType.task, title: 'x').validate(), null);
    });

    test('a note may take its title from the body', () {
      const draft = ItemDraft(type: ItemType.note, body: '\n## Docker tips\n-');
      expect(draft.validate(), isNull);
      expect(draft.effectiveTitle, 'Docker tips');
    });

    test('events need a date and a start time', () {
      expect(
        const ItemDraft(type: ItemType.event, title: 'Talk').validate(),
        DraftError.eventNeedsTime,
      );
      expect(
        const ItemDraft(
          type: ItemType.event,
          title: 'Talk',
          date: today,
          startMinutes: 600,
        ).validate(),
        isNull,
      );
    });

    test('end must be after start', () {
      expect(
        const ItemDraft(
          type: ItemType.task,
          title: 'x',
          date: today,
          startMinutes: 600,
          endMinutes: 600,
        ).validate(),
        DraftError.endBeforeStart,
      );
    });
  });

  group('toItem', () {
    test('task with only a date is due at the end of that day', () {
      final item = const ItemDraft(
        type: ItemType.task,
        title: ' Submit form ',
        date: today,
        estimateMinutes: 30,
        tags: ['admin'],
      ).toItem(id: 'a', now: now);
      expect(item.id, 'a');
      expect(item.title, 'Submit form');
      expect(item.dueAt, DateTime(2026, 10, 19, 23, 59));
      expect(item.startAt, isNull);
      expect(item.estimateMinutes, isNull);
      expect(item.tags, ['admin']);
      expect(item.createdAt, now);
      expect(item.source, ItemSource.manual);
    });

    test('task work session is separate from its deadline', () {
      final item = ItemDraft(
        type: ItemType.task,
        title: 'Read',
        date: today,
        workSessions: [
          WorkSession(
            id: 'work',
            startAt: DateTime(2026, 10, 19, 13),
            endAt: DateTime(2026, 10, 19, 15),
          ),
        ],
      ).toItem(id: 'a', now: now);
      expect(item.startAt, isNull);
      expect(item.sessions.single.startAt, DateTime(2026, 10, 19, 13));
      expect(item.sessions.single.endAt, DateTime(2026, 10, 19, 15));
      expect(item.dueAt, DateTime(2026, 10, 19, 23, 59));
    });

    test('someday and notes drop dates; notes drop estimates', () {
      final idea = const ItemDraft(
        type: ItemType.someday,
        title: 'Docker',
        date: today,
        startMinutes: 600,
        estimateMinutes: 60,
      ).toItem(id: 'a', now: now);
      expect([idea.startAt, idea.dueAt], [null, null]);
      expect(idea.estimateMinutes, 60);
      final note = const ItemDraft(
        type: ItemType.note,
        title: 'n',
        estimateMinutes: 60,
      ).toItem(id: 'b', now: now);
      expect(note.estimateMinutes, isNull);
    });

    test('editing keeps id, createdAt, done and the due time of day', () {
      final existing = Item(
        id: 'old',
        type: ItemType.task,
        title: 'Old',
        dueAt: DateTime(2026, 10, 19, 17),
        done: true,
        doneAt: DateTime(2026, 10, 19, 8),
        location: 'Library',
        createdAt: DateTime(2026, 10, 1),
        updatedAt: DateTime(2026, 10, 1),
        source: ItemSource.parser,
      );
      final draft = ItemDraft.fromItem(existing);
      expect(draft.date, today);
      final edited = ItemDraft(
        type: ItemType.task,
        title: 'New',
        date: today.addDays(2),
      ).toItem(id: 'ignored', now: now, existing: existing);
      expect(edited.id, 'old');
      expect(edited.createdAt, DateTime(2026, 10, 1));
      expect(edited.updatedAt, now);
      expect(edited.dueAt, DateTime(2026, 10, 21, 17));
      expect(edited.done, isTrue);
      expect(edited.location, 'Library');
      expect(edited.source, ItemSource.parser);
    });

    test('changing the type resets done', () {
      final existing = const ItemDraft(
        type: ItemType.task,
        title: 'x',
      ).toItem(id: 'a', now: now).copyWith(done: true);
      final idea = const ItemDraft(
        type: ItemType.someday,
        title: 'x',
      ).toItem(id: 'a', now: now, existing: existing);
      expect(idea.done, isFalse);
    });

    test('fromItem round-trips a scheduled event', () {
      final event = const ItemDraft(
        type: ItemType.event,
        title: 'Talk',
        date: today,
        startMinutes: 600,
        endMinutes: 660,
      ).toItem(id: 'e', now: now);
      final draft = ItemDraft.fromItem(event);
      expect(draft.date, today);
      expect((draft.startMinutes, draft.endMinutes), (600, 660));
    });
  });
}

Item sampleEvent(int days) => Item(
  id: 'event',
  type: ItemType.event,
  title: 'Trip',
  startAt: DateTime(2026, 10, 19, 22),
  endAt: DateTime(2026, 10, 19 + days, 2),
  createdAt: now,
  updatedAt: now,
  courseId: 'course',
  location: 'Campus',
);
