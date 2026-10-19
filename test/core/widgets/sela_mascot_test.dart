import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/widgets/sela_mascot.dart';

import '../../helpers/pump_app.dart';

void main() {
  const sizes = [
    SelaMascotSize.inline,
    SelaMascotSize.card,
    SelaMascotSize.onboarding,
  ];

  for (final mood in SelaMood.values) {
    for (final size in sizes) {
      testWidgets('renders $mood at $size', (tester) async {
        await tester.pumpWidget(
          localizedTestApp(
            Center(
              child: SelaMascot(mood: mood, size: size),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(SelaMascot)), Size.square(size));
      });
    }
  }

  testWidgets('does not animate when animations are disabled', (tester) async {
    await tester.pumpWidget(
      localizedTestApp(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Center(child: SelaMascot()),
        ),
      ),
    );
    expect(tester.hasRunningAnimations, isFalse);
    // Would time out if the bob were still running.
    await tester.pumpAndSettle();
  });

  testWidgets('bobs when animations are enabled', (tester) async {
    await tester.pumpWidget(
      localizedTestApp(const Center(child: SelaMascot())),
    );
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('has a semantic label', (tester) async {
    await tester.pumpWidget(
      localizedTestApp(const Center(child: SelaMascot())),
    );
    expect(find.bySemanticsLabel('Sela, your assistant'), findsOneWidget);
  });
}
