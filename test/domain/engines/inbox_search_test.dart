import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/global_search.dart';
import 'package:sela/domain/engines/inbox_queries.dart';
import 'package:sela/domain/entities/item.dart';

import '../../helpers/sample_data.dart';

void main() {
  final now = DateTime(2026, 11, 17, 10);
  Item task(String id) => Sample.task(id: id, title: 'Task').copyWith(
    done: false,
    doneAt: null,
    startAt: null,
    endAt: null,
    body: '',
    tags: const [],
    courseId: null,
    location: null,
  );
  final items = [
    task('undated').copyWith(title: 'Buy paper', dueAt: null),
    task('late').copyWith(
      title: 'FYP outline',
      dueAt: now.subtract(const Duration(hours: 1)),
    ),
    task('today').copyWith(dueAt: DateTime(2026, 11, 17, 20)),
    task('future').copyWith(dueAt: DateTime(2026, 11, 20)),
    task('done').copyWith(done: true, doneAt: now),
    Sample.note(id: 'note')
        .copyWith(title: 'FYP ideas', body: 'Campus interviews', tags: ['fyp']),
  ];
  test('Open contains every unfinished task exactly once; filters retain undated and history', () {
    expect(inboxItems(items, InboxFilter.open, now).map((i) => i.id), [
      'late',
      'today',
      'undated',
      'future',
    ]);
    expect(inboxItems(items, InboxFilter.undated, now).single.id, 'undated');
    expect(inboxItems(items, InboxFilter.overdue, now).single.id, 'late');
    expect(inboxItems(items, InboxFilter.upcoming, now).single.id, 'future');
    expect(inboxItems(items, InboxFilter.done, now).single.id, 'done');
  });
  test(
    'search matches titles, bodies, tags and course names, using literal terms',
    () {
      expect(searchItems(items, 'fyp').length, 2);
      expect(
        searchItems(items, 'fyp', scope: SearchScope.note).single.id,
        'note',
      );
      expect(searchItems(items, 'campus interview').single.id, 'note');
      expect(searchItems(items, '#fyp').single.id, 'note');
      expect(searchItems(items, '.*'), isEmpty);
      expect(searchItems(items, ''), isEmpty);
      final course = Sample.course();
      expect(
        searchItems(
          [items.first.copyWith(courseId: course.id)],
          course.code,
          courses: [course],
        ).single.id,
        'undated',
      );
    },
  );
}
