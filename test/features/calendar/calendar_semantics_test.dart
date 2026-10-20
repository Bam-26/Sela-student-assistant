import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/features/schedule/widgets/semester_form.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_data.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// SWE403 Mon 08–10 is moved away on Mon 19 Oct (to Fri 23 Oct 14:00);
/// the sample task (done) sits on Tue 20 Oct 13:00–15:00.
Future<FakeData> schedule() async {
  final data = FakeData(
    settings: const AppSettings(
      onboardingDone: true,
      studyDays: {1, 2, 3, 4, 5},
    ),
  );
  final s = data.schedule;
  await s.saveSemester(Sample.semester());
  await s.saveCourse(Sample.course());
  await s.saveSession(Sample.session());
  await s.saveException(Sample.exception());
  await data.items.save(Sample.task());
  return data;
}

Future<void> openCalendar(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpSelaApp(
    tester,
    data: await schedule(),
    clock: FakeClock(DateTime(2026, 10, 19, 9, 30)),
  );
  await settle(tester);
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Calendar'),
    ),
  );
  await settle(tester);
}

void main() {
  testWidgets('week blocks speak their status, not only strike it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await openCalendar(tester);

    expect(
      find.bySemanticsLabel(
        RegExp(r'^SWE403 Data Mining, 08:00–10:00 · A4#111, Moved$'),
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'^FYP report, 13:00–15:00, Done$')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('week header and month cells read the full date and today', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await openCalendar(tester);

    expect(
      find.bySemanticsLabel('Monday, October 19, 2026, Today'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Tuesday, October 20, 2026'), findsOneWidget);

    await tester.tap(find.text('Month'));
    await settle(tester);
    expect(
      find.bySemanticsLabel(
        RegExp(
          r'^Monday, October 19, 2026, Today, (Nothing planned|\d+ items?)$',
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Wednesday, October 21, 2026, Nothing planned'),
      findsOneWidget,
    );

    // Tapping through the semantics action opens the Day page.
    tester.semantics.tap(
      find.semantics.byLabel('Wednesday, October 21, 2026, Nothing planned'),
    );
    await settle(tester);
    expect(find.text('October 21'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('semester week-count buttons have labels', (tester) async {
    var weeks = Sample.semester().weekCount;
    await tester.pumpWidget(
      localizedTestApp(
        SingleChildScrollView(
          child: SemesterForm(
            initial: Sample.semester(),
            onChanged: (s) => weeks = s.weekCount,
          ),
        ),
      ),
    );
    final start = weeks;
    await tester.tap(find.byTooltip('More weeks'));
    await tester.pump();
    expect(weeks, start + 1);
    await tester.tap(find.byTooltip('Fewer weeks'));
    await tester.pump();
    expect(weeks, start);
  });
}
