import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/greeting.dart';
import 'package:sela/core/widgets/sela_mood.dart';

DateTime at(int h, [int m = 0]) => DateTime(2026, 10, 19, h, m);

void main() {
  group('SelaMood.forTime', () {
    final cases = {
      at(4, 59): SelaMood.sleepy,
      at(5): SelaMood.morning,
      at(10, 59): SelaMood.morning,
      at(11): SelaMood.day,
      at(16, 59): SelaMood.day,
      at(17): SelaMood.night,
      at(0): SelaMood.sleepy,
    };
    cases.forEach((time, mood) {
      test('${time.hour}:${time.minute} is $mood', () {
        expect(SelaMood.forTime(time), mood);
      });
    });

    test('never returns focus', () {
      for (var h = 0; h < 24; h++) {
        expect(SelaMood.forTime(at(h)), isNot(SelaMood.focus));
      }
    });
  });

  test('DayPeriod.forTime boundaries', () {
    expect(DayPeriod.forTime(at(4, 59)), DayPeriod.night);
    expect(DayPeriod.forTime(at(5)), DayPeriod.morning);
    expect(DayPeriod.forTime(at(10, 59)), DayPeriod.morning);
    expect(DayPeriod.forTime(at(11)), DayPeriod.afternoon);
    expect(DayPeriod.forTime(at(16, 59)), DayPeriod.afternoon);
    expect(DayPeriod.forTime(at(17)), DayPeriod.evening);
    expect(DayPeriod.forTime(at(20, 59)), DayPeriod.evening);
    expect(DayPeriod.forTime(at(21)), DayPeriod.night);
  });
}
