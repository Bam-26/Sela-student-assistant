import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/class_exception.dart';
import 'package:sela/domain/entities/expense.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/time_types.dart';

import '../helpers/fake_clock.dart';
import '../helpers/fake_data.dart';
import '../helpers/pump_app.dart';
import '../helpers/sample_data.dart';

// SPEC §4: text scale up to 1.3 without overflow on Today, Calendar and
// Money, on a small (360 dp wide) phone, in both languages.

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Finder navBar(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Item _task(String id, String title, {DateTime? start, DateTime? due}) => Item(
  id: id,
  type: ItemType.task,
  title: title,
  startAt: start,
  endAt: start?.add(const Duration(hours: 1)),
  dueAt: due,
  estimateMinutes: 60,
  createdAt: DateTime(2026, 10, 18),
  updatedAt: DateTime(2026, 10, 18),
);

/// A busy Monday 19 Oct 2026 (week 5) with every kind of entry.
Future<FakeData> busyData() async {
  final data = FakeData(
    settings: const AppSettings(
      name: 'Gartt',
      onboardingDone: true,
      studyDays: {1, 2, 3, 4, 5, 6},
    ),
  );
  final s = data.schedule;
  await s.saveSemester(Sample.semester());
  await s.saveCourse(Sample.course());
  await s.saveCourse(
    Sample.course(
      id: 'c-201',
      code: 'MAT201',
    ).copyWith(title: 'Probability and Statistics for Engineers'),
  );
  await s.saveSession(Sample.session());
  await s.saveSession(
    Sample.session(id: 's-201', courseId: 'c-201', startMinutes: 10 * 60),
  );
  await s.saveException(
    const ClassException(
      id: 'x-1',
      sessionId: 's-201',
      courseId: 'c-201',
      date: LocalDate(2026, 10, 19),
      kind: ClassExceptionKind.rescheduled,
      newDate: LocalDate(2026, 10, 19),
      newStartMinutes: 15 * 60,
      newEndMinutes: 17 * 60,
      newVenue: 'B2-101 Lecture Theatre',
    ),
  );
  await data.items.save(
    _task(
      't1',
      'Write the final year project literature review chapter',
      start: DateTime(2026, 10, 19, 12),
    ),
  );
  await data.items.save(
    _task('t2', 'Submit lab report', due: DateTime(2026, 10, 19, 23, 59)),
  );
  await data.items.save(
    _task('t3', 'Overdue reading', due: DateTime(2026, 10, 17, 23, 59)),
  );
  await data.items.save(
    _task('t4', 'Group presentation', due: DateTime(2026, 10, 21, 23, 59)),
  );
  await data.expenses.replaceAll([
    for (var i = 0; i < 6; i++)
      Expense(
        id: 'e$i',
        amountMinor: 123456 + i,
        currency: 'MYR',
        category: ExpenseCategory.values[i % ExpenseCategory.values.length],
        note: i.isEven
            ? 'Dinner with the whole project group at the mall'
            : null,
        spentAt: DateTime(2026, 10, 19 - i, 12),
        createdAt: DateTime(2026, 10, 19 - i, 12),
      ),
  ]);
  return data;
}

Future<void> pumpScaled(WidgetTester tester, Locale locale) async {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await pumpSelaApp(
    tester,
    data: await busyData(),
    clock: FakeClock(DateTime(2026, 10, 19, 9, 30)),
    locale: locale,
  );
  await settle(tester);
}

void main() {
  for (final (locale, tabs) in [
    (const Locale('en'), ('Calendar', 'Month', 'Money')),
    (const Locale('id'), ('Kalender', 'Bulan', 'Uang')),
  ]) {
    group('text scale 1.3 (${locale.languageCode})', () {
      testWidgets('Today', (tester) async {
        await pumpScaled(tester, locale);
        expect(tester.takeException(), isNull);
        await tester.drag(
          find.byType(Scrollable).first,
          const Offset(0, -2000),
        );
        await settle(tester);
        expect(tester.takeException(), isNull, reason: 'scrolled');
      });

      testWidgets('Calendar week, all days, month and day page', (
        tester,
      ) async {
        await pumpScaled(tester, locale);
        await tester.tap(navBar(tabs.$1));
        await settle(tester);
        expect(tester.takeException(), isNull, reason: 'week');
        await tester.tap(find.byKey(const ValueKey('allDaysChip')));
        await settle(tester);
        expect(tester.takeException(), isNull, reason: 'all days');
        await tester.tap(find.text(tabs.$2));
        await settle(tester);
        expect(tester.takeException(), isNull, reason: 'month');
        await tester.tap(find.byKey(const ValueKey('month-day-2026-10-19')));
        await settle(tester);
        expect(tester.takeException(), isNull, reason: 'day page');
      });

      testWidgets('Money', (tester) async {
        await pumpScaled(tester, locale);
        await tester.tap(navBar(tabs.$3));
        await settle(tester);
        expect(tester.takeException(), isNull);
        await tester.drag(
          find.byKey(const ValueKey('moneyList')),
          const Offset(0, -2000),
        );
        await settle(tester);
        expect(tester.takeException(), isNull, reason: 'scrolled');
        await tester.tap(find.byKey(const ValueKey('moneyAllTransactions')));
        await settle(tester);
        expect(tester.takeException(), isNull, reason: 'transactions');
        // Not pageBack(): it looks for the English "Back" tooltip.
        await tester.tap(find.byType(BackButton));
        await settle(tester);
        await tester.tap(find.byKey(const ValueKey('moneyAdd')));
        await settle(tester);
        expect(tester.takeException(), isNull, reason: 'editor');
      });
    });
  }
}
