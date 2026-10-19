import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/week_list.dart';

void main() {
  test('parses lists, ranges and junk', () {
    expect(parseWeekList('8, 15'), [8, 15]);
    expect(parseWeekList(' 9-10 8 '), [8, 9, 10]);
    expect(parseWeekList('10-9'), [9, 10]);
    expect(parseWeekList('week 7, 7, 0, abc'), [7]);
    expect(parseWeekList(''), isEmpty);
    expect(parseWeekList('70', max: 60), isEmpty);
  });

  test('formats back', () {
    expect(formatWeekList([8, 15]), '8, 15');
    expect(formatWeekList(parseWeekList(formatWeekList([3, 4]))), '3, 4');
  });
}
