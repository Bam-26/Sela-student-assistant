// Renders the portfolio screenshots into docs/portfolio/screenshots/.
// Run on its own: flutter test tool/portfolio_screenshots_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/class_exception.dart';
import 'package:sela/domain/entities/class_session.dart';
import 'package:sela/domain/entities/course.dart';
import 'package:sela/domain/entities/expense.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/semester.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/entities/work_session.dart';

import '../test/helpers/fake_clock.dart';
import '../test/helpers/fake_data.dart';
import '../test/helpers/pump_app.dart';

const _out = 'docs/portfolio/screenshots';
final _now = DateTime(2026, 10, 19, 10, 30);

Future<void> _loadFonts() async {
  await (FontLoader(
    'MaterialIcons',
  )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  for (final family in {
    'Barlow': ['Barlow-Regular.ttf', 'Barlow-Medium.ttf', 'Barlow-SemiBold.ttf'],
    'BarlowCondensed': [
      'BarlowCondensed-Medium.ttf',
      'BarlowCondensed-SemiBold.ttf',
      'BarlowCondensed-Bold.ttf',
    ],
    'DMMono': ['DMMono-Regular.ttf'],
  }.entries) {
    final loader = FontLoader(family.key);
    for (final file in family.value) {
      loader.addFont(rootBundle.load('assets/fonts/$file'));
    }
    await loader.load();
  }
}

Item _item(
  String id,
  ItemType type,
  String title, {
  DateTime? start,
  DateTime? end,
  DateTime? due,
  String? location,
  String? courseId,
  String body = '',
  List<String> tags = const [],
  List<WorkSession> sessions = const [],
  WishKind? wishKind,
  int? price,
  bool starred = false,
}) => Item(
  id: id,
  type: type,
  title: title,
  body: body,
  startAt: start,
  endAt: end,
  dueAt: due,
  location: location,
  courseId: courseId,
  tags: tags,
  workSessions: sessions,
  wishKind: wishKind,
  priceMinor: price,
  priceCurrency: price == null ? null : 'MYR',
  starred: starred,
  createdAt: DateTime(2026, 10, 12),
  updatedAt: DateTime(2026, 10, 12),
);

Future<FakeData> _seed() async {
  final data = FakeData(
    settings: const AppSettings(
      name: 'Alya',
      studyDays: {1, 2, 3, 4, 5, 6},
      activeStartMinutes: 8 * 60,
      activeEndMinutes: 22 * 60,
      onboardingDone: true,
      themeMode: AppThemeMode.light,
    ),
  );
  final s = data.schedule;
  await s.saveSemester(
    const Semester(
      id: 'sem',
      name: 'Sept 2026',
      week1Monday: LocalDate(2026, 9, 21),
      weekCount: 14,
      breakWeeks: [8],
      isActive: true,
    ),
  );
  const courses = [
    ('swe403', 'SWE403', 'Data Mining', 3),
    ('swe407', 'SWE407', 'Software Testing', 1),
    ('cst301', 'CST301', 'Big Data Analytics', 5),
    ('mat201', 'MAT201', 'Statistics', 0),
  ];
  for (final c in courses) {
    await s.saveCourse(
      Course(id: c.$1, code: c.$2, title: c.$3, colorIndex: c.$4),
    );
  }
  Future<void> session(String id, String course, int day, int start, int end,
      String venue) => s.saveSession(
    ClassSession(
      id: id,
      courseId: course,
      semesterId: 'sem',
      weekday: day,
      startMinutes: start * 60,
      endMinutes: end * 60,
      venue: venue,
      weekStart: 1,
      weekEnd: 14,
    ),
  );
  await session('s1', 'swe403', 1, 8, 10, 'A4#111');
  await session('s2', 'cst301', 1, 11, 13, 'B2-101');
  await session('s3', 'swe407', 3, 9, 11, 'A3-204');
  await session('s4', 'mat201', 2, 14, 16, 'LT2');
  await session('s5', 'cst301', 4, 10, 12, 'B2-101');
  await session('s6', 'swe407', 6, 9, 12, 'A3-204');
  // Big Data moved to another room today.
  await s.saveException(
    const ClassException(
      id: 'x1',
      sessionId: 's2',
      courseId: 'cst301',
      date: LocalDate(2026, 10, 19),
      kind: ClassExceptionKind.venueChanged,
      newVenue: 'C1-204',
    ),
  );
  // Software Testing on Wednesday is cancelled…
  await s.saveException(
    const ClassException(
      id: 'x2',
      sessionId: 's3',
      courseId: 'swe407',
      date: LocalDate(2026, 10, 21),
      kind: ClassExceptionKind.cancelled,
      note: 'Lecturer at a conference',
    ),
  );
  // …and replaced by a class this afternoon.
  await s.saveException(
    const ClassException(
      id: 'x3',
      courseId: 'swe407',
      date: LocalDate(2026, 10, 19),
      kind: ClassExceptionKind.extra,
      newDate: LocalDate(2026, 10, 19),
      newStartMinutes: 16 * 60,
      newEndMinutes: 17 * 60 + 30,
      newVenue: 'A3-204',
      note: 'Replacement class',
    ),
  );

  final items = data.items;
  await items.save(
    _item(
      't1',
      ItemType.task,
      'Tugas Big Data: presentasi kelompok',
      due: DateTime(2026, 10, 20, 23, 59),
      courseId: 'cst301',
      tags: const ['group'],
      sessions: [
        WorkSession(
          id: 'w1',
          startAt: DateTime(2026, 10, 19, 19),
          endAt: DateTime(2026, 10, 19, 21),
        ),
      ],
    ),
  );
  await items.save(
    _item(
      't2',
      ItemType.task,
      'Submit FYP report',
      due: DateTime(2026, 10, 23, 23, 59),
      tags: const ['fyp'],
    ),
  );
  await items.save(
    _item(
      't3',
      ItemType.task,
      'Lab sheet 3',
      due: DateTime(2026, 10, 18, 23, 59),
      courseId: 'swe407',
    ),
  );
  await items.save(
    _item(
      't4',
      ItemType.task,
      'Statistics quiz revision',
      due: DateTime(2026, 10, 27, 14),
      courseId: 'mat201',
    ),
  );
  await items.save(_item('t5', ItemType.task, 'Renew student card'));
  await items.save(
    _item(
      'e1',
      ItemType.event,
      'Group project meeting',
      start: DateTime(2026, 10, 20, 19),
      end: DateTime(2026, 10, 20, 20, 30),
      location: 'Library L2',
    ),
  );
  await items.save(
    _item(
      'e2',
      ItemType.event,
      'Futsal',
      start: DateTime(2026, 10, 22, 17),
      end: DateTime(2026, 10, 22, 18, 30),
      location: 'Sports complex',
    ),
  );
  await items.save(
    _item(
      'n1',
      ItemType.note,
      'Ide fitur CafeGo',
      body: '- filter wifi kencang\n- colokan dekat meja',
      tags: const ['idea'],
    ),
  );
  await items.save(
    _item(
      'w1',
      ItemType.someday,
      'Coba cafe baru di Sepang',
      wishKind: WishKind.activity,
    ),
  );
  await items.save(
    _item(
      'w2',
      ItemType.someday,
      'Mechanical keyboard',
      wishKind: WishKind.thing,
      price: 28900,
      starred: true,
    ),
  );

  var n = 0;
  Future<void> money(int day, int hour, int amount, ExpenseCategory cat,
      String note, {MoneyKind kind = MoneyKind.expense}) => data.expenses.save(
    Expense(
      id: 'm${n++}',
      amountMinor: amount,
      currency: 'MYR',
      category: cat,
      note: note,
      kind: kind,
      spentAt: DateTime(2026, 10, day, hour),
      createdAt: DateTime(2026, 10, day, hour),
    ),
  );
  await money(1, 9, 80000, ExpenseCategory.other, 'Part-time pay',
      kind: MoneyKind.income);
  await money(12, 12, 950, ExpenseCategory.food, 'Nasi lemak');
  await money(14, 8, 1200, ExpenseCategory.transport, 'Grab to campus');
  await money(16, 20, 4500, ExpenseCategory.shopping, 'Notebook & pens');
  await money(17, 15, 650, ExpenseCategory.drink, 'Iced latte');
  await money(18, 19, 3000, ExpenseCategory.bills, 'Phone top-up');
  await money(19, 8, 850, ExpenseCategory.drink, 'Kopi');
  await money(19, 10, 1250, ExpenseCategory.food, 'Chicken rice');
  return data;
}

void main() {
  testWidgets('portfolio screenshots', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.runAsync(_loadFonts);
    final data = await _seed();
    await pumpSelaApp(tester, data: data, clock: FakeClock(_now));

    Future<void> settle() async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    Future<void> capture(String name) async {
      await settle();
      final element = tester.element(find.byType(MaterialApp).first);
      await tester.runAsync(() async {
        final image = await captureImage(element);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await Directory(_out).create(recursive: true);
        await File('$_out/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    Future<void> tab(int index) async {
      await tester.tap(find.byType(NavigationDestination).at(index));
      await settle();
    }

    await capture('1-today');
    await tab(1);
    await capture('2-tasks');
    await tab(2);
    await capture('3-calendar-week');
    await tester.tap(find.text('Month'));
    await capture('4-calendar-month');
    await tab(3);
    await capture('5-money');
    await openSecondaryPage(tester, 'Timetable');
    await capture('6-timetable');
  });
}
