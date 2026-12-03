import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/widgets/sela_snack_bar.dart';

void main() {
  for (final message in ['Saved task', 'Deleted', 'Done · next Fri, Feb 5']) {
    testWidgets('$message expires after three seconds, including Undo', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  selaSnackBar(
                    content: Text(message),
                    action: message == 'Saved task'
                        ? null
                        : SnackBarAction(label: 'Undo', onPressed: () {}),
                  ),
                ),
                child: const Text('Show'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
      final bar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(bar.duration, const Duration(seconds: 3));
      expect(bar.persist, isFalse);
      await tester.pump(const Duration(milliseconds: 2900));
      expect(find.byType(SnackBar), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  testWidgets('Undo is still usable before timeout', (tester) async {
    var undone = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                selaSnackBar(
                  content: const Text('Deleted'),
                  action: SnackBarAction(
                    label: 'Undo',
                    onPressed: () => undone = true,
                  ),
                ),
              ),
              child: const Text('Show'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Show'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(undone, isTrue);
    expect(find.byType(SnackBar), findsNothing);
  });
}
