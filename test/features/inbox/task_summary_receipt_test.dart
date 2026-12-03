import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/theme/tokens.dart';
import 'package:sela/core/widgets/segment_switch.dart';
import 'package:sela/features/inbox/widgets/task_summary_receipt.dart';

import '../../helpers/pump_app.dart';

Text _count(WidgetTester tester, String key) => tester.widget<Text>(
  find.descendant(
    of: find.byKey(ValueKey('taskCount-$key')),
    matching: find.byType(Text),
  ).last,
);

void main() {
  testWidgets('prints the three counts; overdue is red only when any', (
    tester,
  ) async {
    await tester.pumpWidget(
      localizedTestApp(
        const TaskSummaryReceipt(open: 5, undated: 2, overdue: 1),
      ),
    );
    expect(_count(tester, 'open').data, '5');
    expect(_count(tester, 'undated').data, '2');
    expect(_count(tester, 'overdue').data, '1');
    final t = SelaTokens.of(tester.element(find.byType(TaskSummaryReceipt)));
    expect(_count(tester, 'overdue').style?.color, t.danger);

    await tester.pumpWidget(
      localizedTestApp(
        const TaskSummaryReceipt(open: 0, undated: 0, overdue: 0),
      ),
    );
    expect(_count(tester, 'overdue').style?.color, t.ink);
  });

  testWidgets('a switch keeps long labels on one row and reports taps', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    String? picked;
    const values = ['open', 'undated', 'upcoming', 'overdue', 'done'];
    await tester.pumpWidget(
      localizedTestApp(
        SegmentSwitch<String>(
          values: values,
          value: 'open',
          label: (v) => v == 'undated' ? 'Tanpa tanggal' : v,
          keyOf: (v) => 'seg-$v',
          expand: true,
          onChanged: (v) => picked = v,
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final tops = {
      for (final v in values)
        tester.getTopLeft(find.byKey(ValueKey('seg-$v'))).dy,
    };
    expect(tops, hasLength(1));
    expect(tester.widget<SegmentButton>(find.byKey(const ValueKey('seg-open')))
        .selected, isTrue);
    await tester.tap(find.byKey(const ValueKey('seg-done')));
    expect(picked, 'done');
  });
}
