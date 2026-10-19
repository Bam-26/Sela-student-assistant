import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/free_slot_finder.dart';
import 'package:sela/domain/entities/time_types.dart';

void main() {
  const date = LocalDate(2026, 10, 20);
  int m(String hhmm) => MinutesOfDay.parse(hhmm);
  MinuteRange r(String a, String b) => MinuteRange(m(a), m(b));

  List<MinuteRange> find(
    List<MinuteRange> busy, {
    DateTime? now,
    String from = '07:00',
    String to = '23:00',
  }) => findFreeSlots(
    date: date,
    windowStart: m(from),
    windowEnd: m(to),
    busy: busy,
    now: now,
  );

  test('no busy blocks → the whole window', () {
    expect(find([]), [r('07:00', '23:00')]);
  });

  test('one busy block splits the window', () {
    expect(find([r('10:00', '12:00')]), [
      r('07:00', '10:00'),
      r('12:00', '23:00'),
    ]);
  });

  test('overlapping busy blocks merge', () {
    expect(
      find([r('13:00', '15:00'), r('10:00', '12:00'), r('11:00', '14:00')]),
      [r('07:00', '10:00'), r('15:00', '23:00')],
    );
  });

  test('touching busy blocks leave no zero-length gap', () {
    expect(find([r('10:00', '11:00'), r('11:00', '12:00')]), [
      r('07:00', '10:00'),
      r('12:00', '23:00'),
    ]);
  });

  test('busy blocks outside the window are ignored', () {
    expect(find([r('05:00', '06:00'), r('23:00', '23:59')]), [
      r('07:00', '23:00'),
    ]);
  });

  test('busy blocks straddling the window edges are clipped', () {
    expect(find([r('06:00', '08:00'), r('22:00', '23:30')]), [
      r('08:00', '22:00'),
    ]);
  });

  test('now in the middle of the day trims the past', () {
    final now = DateTime(2026, 10, 20, 13, 20);
    expect(find([r('10:00', '12:00'), r('15:00', '16:00')], now: now), [
      r('13:20', '15:00'),
      r('16:00', '23:00'),
    ]);
  });

  test('now inside a busy block starts after it', () {
    final now = DateTime(2026, 10, 20, 10, 30);
    expect(find([r('10:00', '12:00')], now: now), [r('12:00', '23:00')]);
  });

  test('now on an earlier date is ignored; later date → nothing', () {
    expect(find([], now: DateTime(2026, 10, 19, 22)), [r('07:00', '23:00')]);
    expect(find([], now: DateTime(2026, 10, 21, 8)), isEmpty);
  });

  test('now after the window → nothing', () {
    expect(find([], now: DateTime(2026, 10, 20, 23, 30)), isEmpty);
  });

  test('slots of 14 min are dropped, 15 min kept', () {
    expect(find([r('07:14', '12:00'), r('12:15', '23:00')]), [
      r('12:00', '12:15'),
    ]);
  });

  test('fully booked day has no slots', () {
    expect(find([r('06:00', '23:30')]), isEmpty);
  });

  test('mergeRanges drops empty ranges and sorts', () {
    expect(
      mergeRanges([
        r('12:00', '12:00'),
        r('09:00', '10:00'),
        r('08:00', '09:30'),
      ]),
      [r('08:00', '10:00')],
    );
  });
}
