import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

void main() {
  for (final tab in [
    'Today',
    'Tasks',
    'Calendar',
    'Notes',
    'Wishlist',
    'Money',
  ]) {
    testWidgets('$tab supports labelled 44px targets at text scale 1.3', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpSelaApp(tester);
        if (tab == 'Notes' || tab == 'Wishlist') {
          await openSecondaryPage(tester, tab);
        } else {
          await tester.tap(find.widgetWithText(NavigationDestination, tab));
        }
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        if (tab == 'Today') {
          await tester.enterText(
            find.byKey(const ValueKey('smartInputField')),
            'meeting tomorrow at 14:00',
          );
          for (var i = 0; i < 5; i++) {
            await tester.pump(const Duration(milliseconds: 200));
          }
        }
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    });
  }
}
