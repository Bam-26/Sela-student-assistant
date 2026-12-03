import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/course.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/importers/timetable_import.dart';
import 'package:sela/domain/importers/xmum_timetable_parser.dart';

const _parser = XmumTimetableParser();

String _fixture(String name) => File('test/fixtures/$name').readAsStringSync();

/// A minimal XMUM-style table: header (Time, Monday..Sunday) + [rows].
String _table(List<String> rows) =>
    '<table><thead><tr><th>Time</th><th>Monday</th><th>Tuesday</th>'
    '<th>Wednesday</th><th>Thursday</th><th>Friday</th><th>Saturday</th>'
    '<th>Sunday</th></tr></thead><tbody>${rows.join()}</tbody></table>';

const _empty = '<td>&nbsp;</td>';

void main() {
  test('large rowspans keep later cells on their actual weekday', () {
    final result = _parser.parse(
      _table([
        '<tr><td>8am-9am</td><td rowspan="999999">MAT101<br>Algebra<br>(Week 1-14)</td>$_empty</tr>',
        '<tr><td>9am-10am</td><td>SWE401<br>Software<br>(Week 1-14)</td></tr>',
      ]),
    );
    expect(result.sessions.map((s) => s.weekday), [1, 2]);
    expect(result.sessions.first.endMinutes, 24 * 60);
    expect(result.sessions.last.startMinutes, 9 * 60);
  });

  test('duplicate day headers do not create extra timetable columns', () {
    final result = _parser.parse(
      '<table><tr><th>Time</th><th>Monday</th><th>Monday</th></tr>'
      '<tr><td>8am-9am</td><td>MAT101<br>Algebra</td><td>SWE401<br>Software</td></tr></table>',
    );
    expect(result.sessions.map((s) => s.code), ['MAT101']);
    expect(
      result.warnings.any((w) => w.kind == XmumWarningKind.outsideGrid),
      isTrue,
    );
  });

  group('fixture xmum_timetable_202609', () {
    final result = _parser.parse(_fixture('xmum_timetable_202609.html'));
    final expected =
        (jsonDecode(_fixture('xmum_timetable_202609.expected.json'))
                as Map<String, Object?>)['sessions']!
            as List<Object?>;

    test('matches the expected JSON field by field', () {
      expect(result.sessions, hasLength(expected.length));
      for (var i = 0; i < expected.length; i++) {
        final e = expected[i]! as Map<String, Object?>;
        final s = result.sessions[i];
        final reason = 'session $i (${e['code']})';
        expect(s.weekday, e['weekday'], reason: reason);
        expect(MinutesOfDay.format(s.startMinutes), e['start'], reason: reason);
        expect(MinutesOfDay.format(s.endMinutes), e['end'], reason: reason);
        expect(s.code, e['code'], reason: reason);
        expect(s.isElective, e['isElective'], reason: reason);
        expect(s.title, e['title'], reason: reason);
        expect(s.lecturer, e['lecturer'], reason: reason);
        expect(s.venue, e['venue'], reason: reason);
        expect(s.weekStart, e['weekStart'], reason: reason);
        expect(s.weekEnd, e['weekEnd'], reason: reason);
      }
    });

    test('SWE407 lands on Saturday 09:00–15:00 with no venue', () {
      final swe407 = result.sessions.singleWhere((s) => s.code == 'SWE407');
      expect(swe407.weekday, DateTime.saturday);
      expect(swe407.startMinutes, 9 * 60);
      expect(swe407.endMinutes, 15 * 60);
      expect(swe407.venue, isNull);
      expect(swe407.isElective, isFalse);
    });

    test('5 distinct courses, classes Mon–Sat, no warnings', () {
      expect(result.courseCodes.toSet(), hasLength(5));
      expect(result.weekdays, {1, 2, 3, 4, 5, 6});
      expect(result.warnings, isEmpty);
    });

    test('plan groups by code and colors in order of first appearance', () {
      var n = 0;
      final plan = planTimetableImport(
        result,
        semesterId: 'sem',
        newId: () => 'id-${n++}',
      );
      expect(plan.courses.map((c) => c.code), [
        'SWE403',
        'SWE401',
        'SWE402',
        'SWE405',
        'SWE407',
      ]);
      expect(plan.courses.map((c) => c.colorIndex), [0, 1, 2, 3, 4]);
      expect(plan.sessions, hasLength(result.sessions.length));
      expect(plan.sessions.every((s) => s.semesterId == 'sem'), isTrue);
      final swe401 = plan.courses.firstWhere((c) => c.code == 'SWE401');
      expect(plan.sessions.where((s) => s.courseId == swe401.id), hasLength(2));
      expect(plan.weekdays, {1, 2, 3, 4, 5, 6});
    });

    test('plan reuses existing courses by code', () {
      var n = 0;
      final plan = planTimetableImport(
        result,
        semesterId: 'sem',
        newId: () => 'id-${n++}',
        existingCourses: const [
          Course(id: 'old', code: 'swe402', title: 'DM', colorIndex: 6),
        ],
      );
      final swe402 = plan.courses.firstWhere((c) => c.code == 'swe402');
      expect(swe402.id, 'old');
      expect(swe402.colorIndex, 6);
      expect(swe402.title, 'Data Mining');
      expect(plan.courses.first.colorIndex, 1);
    });
  });

  group('studyDaysAfterImport', () {
    test('adds class days and reports only the new ones', () {
      final (days, added) = studyDaysAfterImport({1, 2, 3, 4, 5}, {1, 4, 6});
      expect(days, {1, 2, 3, 4, 5, 6});
      expect(added, [6]);
    });

    test('nothing added when all class days are study days', () {
      final (days, added) = studyDaysAfterImport({1, 2, 3}, {1, 3});
      expect(days, {1, 2, 3});
      expect(added, isEmpty);
    });
  });

  group('robustness', () {
    test(
      '12.00pm, missing weeks, whitespace, unknown line, Sunday rowspan',
      () {
        final html = _table([
          '<tr><td> 11.00am - 12.00pm </td>'
              '<td rowspan="2">  CSC101 <br/>  Intro   to CS <br/> Dr  A <br/>'
              ' B2#201 <br/> (Week 2-10) <br/> Extra note here </td>'
              '$_empty$_empty$_empty$_empty$_empty'
              '<td rowspan="2">MTH200*<br />Calculus<br />Dr B<br />Venue TBC</td>'
              '</tr>',
          '<tr><td>12.00pm-1.00pm</td>$_empty$_empty$_empty$_empty$_empty</tr>',
        ]);
        late XmumParseResult result;
        expect(() => result = _parser.parse(html), returnsNormally);
        expect(result.sessions, hasLength(2));

        final csc = result.sessions[0];
        expect(csc.code, 'CSC101');
        expect(csc.weekday, 1);
        expect(csc.startMinutes, 11 * 60);
        expect(csc.endMinutes, 13 * 60);
        expect(csc.title, 'Intro to CS');
        expect(csc.lecturer, 'Dr A');
        expect(csc.venue, 'B2#201');
        expect((csc.weekStart, csc.weekEnd), (2, 10));

        final mth = result.sessions[1];
        expect(mth.weekday, DateTime.sunday);
        expect(mth.isElective, isTrue);
        expect(mth.code, 'MTH200');
        expect(mth.venue, isNull);
        expect((mth.weekStart, mth.weekEnd), (1, 14));

        final kinds = result.warnings.map((w) => w.kind).toSet();
        expect(kinds, contains(XmumWarningKind.unknownLine));
        expect(kinds, contains(XmumWarningKind.missingWeeks));
      },
    );

    test('missing weeks default to the given semester length', () {
      final html = _table([
        '<tr><td>8.00am-9.00am</td><td>ABC123<br/>Title<br/>Lect<br/>A1#1</td>'
            '$_empty$_empty$_empty$_empty$_empty$_empty</tr>',
      ]);
      final result = const XmumTimetableParser(defaultWeekCount: 12)
          .parse(html);
      expect(result.sessions.single.weekEnd, 12);
      expect(result.warnings.single.kind, XmumWarningKind.missingWeeks);
    });

    test('12.00pm label is noon', () {
      final html = _table([
        '<tr><td>12.00pm-1.00pm</td>$_empty<td>ABC123<br/>T<br/>(Week 1-3)</td>'
            '$_empty$_empty$_empty$_empty$_empty</tr>',
      ]);
      final s = _parser.parse(html).sessions.single;
      expect(s.weekday, 2);
      expect(s.startMinutes, 12 * 60);
      expect(s.endMinutes, 13 * 60);
    });

    test('rowspan past the last row estimates the end and warns', () {
      final html = _table([
        '<tr><td>9.00pm-10.00pm</td><td rowspan="3">ABC123<br/>T<br/>'
            '(Week 1-3)</td>$_empty$_empty$_empty$_empty$_empty$_empty</tr>',
      ]);
      final result = _parser.parse(html);
      expect(result.sessions.single.endMinutes, 24 * 60);
      expect(
        result.warnings.map((w) => w.kind),
        contains(XmumWarningKind.endEstimated),
      );
    });

    test('bad inputs never throw', () {
      for (final input in [
        '',
        'not html at all',
        '<table></table>',
        '<table><tr><td>garbage</td><td>X</td></tr></table>',
        _table(['<tr><td>8.00am-9.00am</td><td rowspan="abc">X</td></tr>']),
      ]) {
        expect(() => _parser.parse(input), returnsNormally, reason: input);
      }
      expect(
        _parser.parse('no table').warnings.single.kind,
        XmumWarningKind.noTable,
      );
      expect(
        _parser
            .parse(_table(['<tr><td>garbage</td><td>X</td></tr>']))
            .warnings
            .map((w) => w.kind),
        contains(XmumWarningKind.badTimeLabel),
      );
    });
  });
}
