import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/widgets/stempel.dart';

Widget _app(Widget child, {double textScale = 1}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  test('deadline tickets punch both outer edges as well as the tear line', () {
    const border = TicketBorder(
      stubWidth: 76,
      edgeNotches: true,
      side: BorderSide(width: 1.5),
    );
    final path = border.getOuterPath(const Rect.fromLTWH(0, 0, 300, 112));
    expect(path.contains(const Offset(2, 56)), isFalse);
    expect(path.contains(const Offset(298, 56)), isFalse);
    expect(path.contains(const Offset(76, 2)), isFalse);
    expect(path.contains(const Offset(76, 110)), isFalse);
    expect(path.contains(const Offset(140, 56)), isTrue);
  });

  test('TicketBorder punches notches on the tear line', () {
    const border = TicketBorder(stubWidth: 60);
    final path = border.getOuterPath(const Rect.fromLTWH(0, 0, 200, 80));
    expect(path.contains(const Offset(60, 2)), isFalse, reason: 'top notch');
    expect(
      path.contains(const Offset(60, 78)),
      isFalse,
      reason: 'bottom notch',
    );
    expect(path.contains(const Offset(60, 40)), isTrue, reason: 'tear line');
    expect(path.contains(const Offset(100, 2)), isTrue, reason: 'body');
  });

  testWidgets('a ticket shows both parts and reports taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        Ticket(
          fill: Colors.white,
          stub: const Text('08:00'),
          body: const Text('SWE403'),
          onTap: () => taps++,
        ),
      ),
    );
    expect(find.text('08:00'), findsOneWidget);
    await tester.tap(find.text('SWE403'));
    expect(taps, 1);
  });

  testWidgets('a stamp keeps its text and straightens at large text', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const StampLabel(label: 'Cancelled')));
    await tester.pumpAndSettle();
    expect(find.text('Cancelled'), findsOneWidget);
    Matrix4 matrix() => tester
        .widget<Transform>(
          find
              .descendant(
                of: find.byType(StampLabel),
                matching: find.byType(Transform),
              )
              .last,
        )
        .transform;
    expect(matrix().isIdentity(), isFalse);

    await tester.pumpWidget(
      _app(const StampLabel(label: 'Cancelled'), textScale: 1.3),
    );
    await tester.pumpAndSettle();
    expect(matrix().isIdentity(), isTrue);
  });

  testWidgets('receipt paper shows its content', (tester) async {
    await tester.pumpWidget(_app(const ReceiptPaper(child: Text('RM 23.50'))));
    expect(find.text('RM 23.50'), findsOneWidget);
  });
}
