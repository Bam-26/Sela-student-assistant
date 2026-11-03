import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/widgets/hide_with_keyboard.dart';

void main() {
  testWidgets('hidden while the keyboard is open, keeps its state', (
    tester,
  ) async {
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: HideWithKeyboard(child: Text('card'))),
      ),
    );
    expect(find.text('card'), findsOneWidget);

    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await tester.pump();
    expect(find.text('card'), findsNothing);
    expect(find.text('card', skipOffstage: false), findsOneWidget);

    tester.view.resetViewInsets();
    await tester.pump();
    expect(find.text('card'), findsOneWidget);
  });
}
