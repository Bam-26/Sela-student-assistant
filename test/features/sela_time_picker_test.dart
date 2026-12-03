import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/widgets/pickers.dart';
import 'package:sela/core/widgets/sela_time_picker.dart';

import '../helpers/pump_app.dart';

Finder key(String value) => find.byKey(ValueKey(value));

Future<void> tap(WidgetTester tester, String value) async {
  await tester.ensureVisible(key(value));
  await tester.tap(key(value));
  await tester.pumpAndSettle();
}

Future<void> digits(WidgetTester tester, String text) async {
  for (final digit in text.split('')) {
    await tap(tester, 'timeKey-$digit');
  }
}

void main() {
  Future<void> open(
    WidgetTester tester, {
    bool range = false,
    String? skip,
    ValueChanged<SelaTimeChoice?>? result,
  }) async {
    await tester.pumpWidget(
      localizedTestApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result?.call(
                await showSelaTimePicker(
                  context: context,
                  initialMinutes: 14 * 60 + 30,
                  range: range,
                  skipText: skip,
                ),
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'two-digit entry shows 3_ and automatically moves hour to minute',
    (tester) async {
      SelaTimeChoice? selected;
      await open(tester, result: (value) => selected = value);
      await digits(tester, '12');
      await digits(tester, '3');
      expect(find.text('3_'), findsOneWidget);
      await digits(tester, '5');
      expect(find.text('35'), findsOneWidget);
      await tap(tester, 'timeConfirm');
      expect(selected?.start, 12 * 60 + 35);
    },
  );

  testWidgets(
    'partial digits and invalid times cannot confirm; backspace corrects',
    (tester) async {
      SelaTimeChoice? selected;
      await open(tester, result: (value) => selected = value);
      await digits(tester, '2');
      await tap(tester, 'timeConfirm');
      expect(find.text('Complete both digits first.'), findsOneWidget);
      await digits(tester, '4');
      expect(find.text('Use hours 00–23 and minutes 00–59.'), findsOneWidget);
      await digits(tester, '23');
      await digits(tester, '6');
      await tap(tester, 'timeKey-back');
      await digits(tester, '59');
      await tap(tester, 'timeConfirm');
      expect(selected?.start, 23 * 60 + 59);
    },
  );

  testWidgets('range labels separate Start and End and preserve next-day end', (
    tester,
  ) async {
    SelaTimeChoice? selected;
    await open(tester, range: true, result: (value) => selected = value);
    expect(find.text('START TIME'), findsOneWidget);
    await digits(tester, '2200');
    await tap(tester, 'timeConfirm');
    expect(find.text('END TIME'), findsOneWidget);
    await digits(tester, '0235');
    await tap(tester, 'timeConfirm');
    expect(selected, (start: 22 * 60, end: 26 * 60 + 35));
  });

  testWidgets(
    'end can be skipped, while system back cancels the complete range',
    (tester) async {
      SelaTimeChoice? selected;
      await open(tester, range: true, result: (value) => selected = value);
      await tap(tester, 'timeConfirm');
      await tap(tester, 'timeCancel');
      expect(selected, (start: 14 * 60 + 30, end: null));
      selected = null;
      await open(tester, range: true, result: (value) => selected = value);
      await tap(tester, 'timeConfirm');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(selected, isNull);
    },
  );

  testWidgets(
    'explicit skip differs from dismissal and ignores the outside barrier',
    (tester) async {
      SelaTimeChoice? selected;
      var returned = false;
      await open(
        tester,
        skip: 'No set time',
        result: (value) {
          selected = value;
          returned = true;
        },
      );
      await tester.tapAt(const Offset(2, 2));
      await tester.pumpAndSettle();
      expect(returned, isFalse);
      await tap(tester, 'timeCancel');
      expect(selected, (start: null, end: null));
    },
  );

  testWidgets(
    'shared time tiles label the picker according to their function',
    (tester) async {
      await tester.pumpWidget(
        localizedTestApp(
          Column(
            children: [
              TimeOfDayTile(label: 'Start', minutes: 600, onChanged: (_) {}),
              TimeOfDayTile(label: 'End', minutes: 660, onChanged: (_) {}),
              TimeField(
                label: 'Morning briefing',
                minutes: 420,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      );
      for (final entry in {
        'Start': 'START TIME',
        'End': 'END TIME',
        'Morning briefing': 'MORNING BRIEFING',
      }.entries) {
        await tester.tap(find.text(entry.key));
        await tester.pumpAndSettle();
        expect(find.text(entry.value), findsOneWidget);
        await tap(tester, 'timeCancel');
      }
    },
  );

  testWidgets('small screen and enlarged text keep footer and keypad usable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SelaTimeChoice? selected;
    await open(tester, range: true, result: (value) => selected = value);
    await digits(tester, '1235');
    await tap(tester, 'timeConfirm');
    await digits(tester, '1435');
    await tap(tester, 'timeConfirm');
    expect(selected, (start: 12 * 60 + 35, end: 14 * 60 + 35));
    expect(tester.takeException(), isNull);
  });
}
