import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/theme/app_theme.dart';
import 'package:sela/features/money/widgets/remaining_bar.dart';

Future<void> pumpBar(WidgetTester tester, double fraction, int percent) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 300,
            child: RemainingBar(
              fraction: fraction,
              percent: percent,
              color: Colors.black,
              track: Colors.grey,
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  const tagKey = ValueKey('moneyRemainingPercent');

  testWidgets('percent tag stays as wide as its text, not the bar', (
    tester,
  ) async {
    await pumpBar(tester, 0.88, 88);
    await tester.pumpAndSettle();

    final bar = tester.getRect(find.byType(RemainingBar));
    final tag = tester.getRect(find.byKey(tagKey));
    expect(find.text('88%'), findsOneWidget);
    expect(tag.width, lessThan(bar.width / 3));
  });

  testWidgets('percent tag sits over the end of the fill', (tester) async {
    await pumpBar(tester, 0.88, 88);
    await tester.pumpAndSettle();

    final bar = tester.getRect(find.byType(RemainingBar));
    final tag = tester.getRect(find.byKey(tagKey));
    // Alignment(0.76, -1) puts the tag in the right part of the bar.
    expect(tag.center.dx, greaterThan(bar.left + bar.width * 0.6));
    expect(tag.right, lessThanOrEqualTo(bar.right));
  });
}
