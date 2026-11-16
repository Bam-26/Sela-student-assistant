import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'stempel.dart';

/// A dashed tear line across a card with a punched notch at each end:
/// circles in the page color, cut in half by the card's edge (the card
/// clips them). Used by the Sela card and the parse preview's stub.
class TearLine extends StatelessWidget {
  const TearLine({super.key});

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    Widget notch() => Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(color: t.background, shape: BoxShape.circle),
    );
    return SizedBox(
      height: 2,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(painter: PerforationPainter(color: t.line)),
          ),
          Positioned(left: -6, top: -5, child: notch()),
          Positioned(right: -6, top: -5, child: notch()),
        ],
      ),
    );
  }
}
