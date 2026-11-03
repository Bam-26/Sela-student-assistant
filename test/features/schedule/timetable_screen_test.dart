import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/class_exception.dart';
import 'package:sela/domain/entities/course.dart';

import '../../helpers/fake_data.dart';
import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _openTimetable(WidgetTester tester) async {
  await tester.tap(find.text('More'));
  await _settle(tester);
  await tester.tap(find.text('Timetable'));
  await _settle(tester);
}

FakeData _done() => FakeData(settings: const AppSettings(onboardingDone: true));

void main() {
  testWidgets('lists the semester and courses with class counts', (
    tester,
  ) async {
    final data = _done();
    await data.schedule.saveSemester(Sample.semester());
    await data.schedule.saveCourse(Sample.course());
    await data.schedule.saveCourse(
      const Course(id: 'c2', code: 'SWE407', title: 'Academic Project'),
    );
    await data.schedule.saveSession(Sample.session());
    await data.schedule.saveSession(Sample.session(id: 's2', weekday: 3));
    await pumpSelaApp(tester, data: data);
    await _openTimetable(tester);

    expect(find.text('Sept 2026'), findsOneWidget);
    expect(find.text('Starts Mon, Sep 21 · 14 weeks'), findsOneWidget);
    expect(find.text('Break weeks: 8, 15'), findsOneWidget);
    expect(find.text('SWE403 · Data Mining'), findsOneWidget);
    expect(find.text('2 classes a week'), findsOneWidget);
    expect(find.text('SWE407 · Academic Project'), findsOneWidget);
    expect(find.text('No weekly classes'), findsOneWidget);
  });

  testWidgets('import from the app bar adds courses and Saturday', (
    tester,
  ) async {
    final data = _done();
    final html = File('test/fixtures/xmum_timetable_202609.html')
        .readAsStringSync();
    await pumpSelaApp(
      tester,
      data: data,
      overrides: [
        timetableFilePickerProvider.overrideWithValue(
          FakeTimetableFilePicker(html),
        ),
      ],
    );
    await _openTimetable(tester);
    expect(find.textContaining('No classes here yet'), findsOneWidget);
    expect(find.text('No semester yet'), findsOneWidget);

    await tester.tap(find.byTooltip('Import XMUM timetable (.html)'));
    await _settle(tester);
    await tester.tap(find.text('Import'));
    await _settle(tester);

    expect(
      find.text('SWE407 · Software Engineering Academic Project'),
      findsOneWidget,
    );
    expect(find.textContaining('Saturday classes found'), findsOneWidget);
    expect((await data.settings.load()).studyDays, {1, 2, 3, 4, 5, 6});
    expect(await data.schedule.getCourses(), hasLength(5));
    expect(await data.schedule.getActiveSemester(), isNotNull);
  });

  testWidgets('course screen: sessions, replacement class, delete', (
    tester,
  ) async {
    final data = _done();
    await data.schedule.saveSemester(Sample.semester());
    await data.schedule.saveCourse(Sample.course());
    await data.schedule.saveSession(Sample.session());
    await pumpSelaApp(tester, data: data);
    await _openTimetable(tester);
    await tester.tap(find.text('SWE403 · Data Mining'));
    await _settle(tester);

    expect(find.text('Weekly classes'), findsOneWidget);
    expect(find.text('Monday 08:00–10:00'), findsOneWidget);
    expect(find.text('A4#111 · Weeks 1–14'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('addReplacement')));
    await _settle(tester);
    expect(find.text('Replacement class'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('slotVenue')), 'B2-101');
    await tester.tap(find.byKey(const ValueKey('editorSave')));
    await _settle(tester);

    final exceptions = await data.schedule.getExceptions();
    expect(exceptions.single.kind, ClassExceptionKind.extra);
    expect(exceptions.single.newVenue, 'B2-101');
    expect(exceptions.single.newStartMinutes, 8 * 60);
    expect(find.text('One-off changes'), findsOneWidget);
    expect(find.textContaining('· replacement'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete').first);
    await _settle(tester);
    expect(await data.schedule.getSessions(), isEmpty);
    expect(find.text('Monday 08:00–10:00'), findsNothing);
  });

  testWidgets('course screen: add a weekly class', (tester) async {
    final data = _done();
    await data.schedule.saveSemester(Sample.semester());
    await data.schedule.saveCourse(Sample.course());
    await pumpSelaApp(tester, data: data);
    await _openTimetable(tester);
    await tester.tap(find.text('SWE403 · Data Mining'));
    await _settle(tester);

    await tester.tap(find.byKey(const ValueKey('addSession')));
    await _settle(tester);
    await tester.enterText(find.byKey(const ValueKey('sessionVenue')), 'A1#1');
    await tester.tap(find.byKey(const ValueKey('editorSave')));
    await _settle(tester);

    final session = (await data.schedule.getSessions()).single;
    expect(session.courseId, 'course-swe403');
    expect(session.semesterId, 'sem-1');
    expect(session.venue, 'A1#1');
    expect((session.weekStart, session.weekEnd), (1, 14));
    expect(find.text('Monday 08:00–10:00'), findsOneWidget);
  });
}
