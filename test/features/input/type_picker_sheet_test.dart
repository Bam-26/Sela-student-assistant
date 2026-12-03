import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/widgets/stempel.dart';
import 'package:sela/domain/parsing/parse_result.dart';
import 'package:sela/features/input/widgets/type_picker_sheet.dart';

import '../../helpers/pump_app.dart';

Future<void> _open(
  WidgetTester tester,
  ParseType current,
  ValueChanged<ParseType?> onResult,
) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    localizedTestApp(
      Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            final picked = await pickParseType(context, current);
            onResult(picked);
          },
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('one ticket per type; only the current one is stamped', (
    tester,
  ) async {
    await _open(tester, ParseType.task, (_) {});
    expect(find.text('What is it?'), findsOneWidget);
    for (final type in ParseType.values) {
      expect(find.byKey(ValueKey('pick-${type.name}')), findsOneWidget);
    }
    expect(find.byType(StampLabel), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('pick-task')),
        matching: find.byType(StampLabel),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a ticket returns its type', (tester) async {
    ParseType? result;
    await _open(tester, ParseType.task, (r) => result = r);
    await tester.tap(find.byKey(const ValueKey('pick-event')));
    await tester.pumpAndSettle();
    expect(result, ParseType.event);
  });
}
