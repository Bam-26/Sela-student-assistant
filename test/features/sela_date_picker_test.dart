import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/widgets/sela_date_picker.dart';

import '../helpers/pump_app.dart';

void main() {
  Future<void> open(
    WidgetTester tester, {
    ValueChanged<DateTime?>? result,
    SelectableDayPredicate? selectable,
    DateTime? initial,
  }) async {
    await tester.pumpWidget(
      localizedTestApp(
        Builder(
          builder: (context) {
            return TextButton(
              onPressed: () async {
                final date = await showSelaDatePicker(
                  context: context,
                  initialDate: initial ?? DateTime(2026, 12, 9),
                  firstDate: DateTime(2026, 12, 5),
                  lastDate: DateTime(2027, 2, 10),
                  currentDate: DateTime(2026, 12, 1),
                  selectableDayPredicate: selectable,
                );
                result?.call(date);
              },
              child: const Text('Open'),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  Finder key(String value) => find.byKey(ValueKey(value));

  testWidgets('bounds, browsing, selected date and confirmation', (
    tester,
  ) async {
    DateTime? saved;
    await open(tester, result: (date) => saved = date);
    expect(
      tester.widget<IconButton>(key('datePickerPrevious')).onPressed,
      isNull,
    );
    expect(
      tester.widget<TextButton>(key('datePickerDay-2026-12-4')).onPressed,
      isNull,
    );
    expect(tester.widget<TextButton>(key('datePickerToday')).onPressed, isNull);
    await tester.tap(key('datePickerNext'));
    await tester.pumpAndSettle();
    expect(find.text('January'), findsOneWidget);
    expect(find.text('2027'), findsOneWidget);
    expect(find.text('Wed, 9 Dec'), findsOneWidget);
    await tester.tap(key('datePickerDay-2027-1-31'));
    await tester.tap(key('datePickerConfirm'));
    await tester.pumpAndSettle();
    expect(saved, DateTime(2027, 1, 31));
  });

  testWidgets('restricted weekdays and cancellation preserve the caller', (
    tester,
  ) async {
    DateTime? result = DateTime(2000);
    await open(
      tester,
      initial: DateTime(2026, 12, 7),
      selectable: (date) => date.weekday == DateTime.monday,
      result: (date) => result = date,
    );
    expect(
      tester.widget<TextButton>(key('datePickerDay-2026-12-8')).onPressed,
      isNull,
    );
    expect(
      tester.widget<TextButton>(key('datePickerDay-2026-12-14')).onPressed,
      isNotNull,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isNull);
  });

  testWidgets('clean stamp has no typing toggle and confirms on one row', (
    tester,
  ) async {
    DateTime? saved;
    await open(tester, result: (date) => saved = date);
    expect(key('datePickerInputToggle'), findsNothing);
    expect(find.byType(EditableText), findsNothing);
    final label = find.text('Use date');
    final check = find.descendant(
      of: key('datePickerConfirm'),
      matching: find.byIcon(Icons.check),
    );
    expect(
      (tester.getCenter(label).dy - tester.getCenter(check).dy).abs(),
      lessThan(2),
    );
    await tester.tap(key('datePickerDay-2026-12-18'));
    await tester.tap(key('datePickerConfirm'));
    await tester.pumpAndSettle();
    expect(saved, DateTime(2026, 12, 18));
  });

  testWidgets('month and year selection keeps navigation inside bounds', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(key('datePickerYearField-2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2027').last);
    await tester.pumpAndSettle();
    expect(find.text('February'), findsOneWidget);
    expect(tester.widget<IconButton>(key('datePickerNext')).onPressed, isNull);
    expect(
      tester.widget<TextButton>(key('datePickerDay-2027-2-11')).onPressed,
      isNull,
    );
  });

  testWidgets('small screen and large text keep labelled tap targets', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    } finally {
      semantics.dispose();
    }
  });
}
