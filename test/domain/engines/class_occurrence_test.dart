import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/class_occurrence.dart';
import 'package:sela/domain/entities/planned_notification.dart';
import 'package:sela/domain/entities/time_types.dart';

import '../../helpers/sample_data.dart';

ClassOccurrence _occ(OccurrenceStatus status, {String? venue = 'A4#111'}) =>
    ClassOccurrence(
      course: Sample.course(),
      session: Sample.session(),
      date: const LocalDate(2026, 10, 19),
      startMinutes: 8 * 60,
      endMinutes: 10 * 60,
      venue: venue,
      status: status,
      exception: status == OccurrenceStatus.normal ? null : Sample.exception(),
    );

void main() {
  test('times, duration and exception id', () {
    final o = _occ(OccurrenceStatus.normal);
    expect(o.start, DateTime(2026, 10, 19, 8));
    expect(o.end, DateTime(2026, 10, 19, 10));
    expect(o.durationMinutes, 120);
    expect(o.exceptionId, isNull);
    expect(_occ(OccurrenceStatus.cancelled).exceptionId, 'exc-1');
  });

  test('cancelled and moved-away classes are not busy', () {
    final busy = {for (final s in OccurrenceStatus.values) s: _occ(s).isBusy};
    expect(busy, {
      OccurrenceStatus.normal: true,
      OccurrenceStatus.cancelled: false,
      OccurrenceStatus.movedAway: false,
      OccurrenceStatus.movedHere: true,
      OccurrenceStatus.venueChanged: true,
      OccurrenceStatus.extra: true,
    });
  });

  test('value equality and a readable toString', () {
    expect(_occ(OccurrenceStatus.normal), _occ(OccurrenceStatus.normal));
    expect(
      _occ(OccurrenceStatus.normal),
      isNot(_occ(OccurrenceStatus.normal, venue: 'B2')),
    );
    expect(
      _occ(OccurrenceStatus.extra, venue: null).toString(),
      'ClassOccurrence(SWE403 2026-10-19 08:00–10:00 TBC extra)',
    );
  });

  test('planned notifications: equality, toString, stable ids', () {
    PlannedNotification n(String title) => PlannedNotification(
      id: stableNotificationId('morning:2026-10-19'),
      at: DateTime(2026, 10, 19, 7),
      channel: NotificationChannel.briefings,
      title: title,
      body: 'b',
      payload: NotificationPayload.today,
    );
    expect(n('Morning!'), n('Morning!'));
    expect(n('Morning!'), isNot(n('Pagi!')));
    expect(n('Morning!').toString(), contains('briefings "Morning!"'));
    expect(stableNotificationId('a'), stableNotificationId('a'));
    expect(stableNotificationId('a'), isNot(stableNotificationId('b')));
    expect(stableNotificationId(''), inInclusiveRange(0, 0x7fffffff));
  });
}
