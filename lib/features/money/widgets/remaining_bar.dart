import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// A flat bar filled from the left to [fraction] (0..1) of its width, with
/// a small "[percent]%" tag above the end of the fill. Full means nothing
/// spent; it shrinks to the left as money is spent.
class RemainingBar extends StatelessWidget {
  const RemainingBar({
    super.key,
    required this.fraction,
    required this.percent,
    required this.color,
    required this.track,
  });

  final double fraction;
  final int percent;
  final Color color;
  final Color track;

  static const _barHeight = 12.0;
  static const _tagHeight = 18.0;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final f = fraction.clamp(0.0, 1.0);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 300);
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final tag = Container(
            key: const ValueKey('moneyRemainingPercent'),
            height: _tagHeight,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            color: color,
            // widthFactor 1 keeps the tag as wide as its text; a Container
            // `alignment` would stretch it across the whole bar.
            child: Center(
              widthFactor: 1,
              child: Text(
                '$percent%',
                style: SelaType.mono(
                  11,
                  color: t.surface,
                  weight: FontWeight.w500,
                ),
              ),
            ),
          );
          return SizedBox(
            height: _tagHeight + 4 + _barHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: _barHeight,
                  child: ColoredBox(color: track),
                ),
                AnimatedPositioned(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  left: 0,
                  bottom: 0,
                  height: _barHeight,
                  width: width * f,
                  child: AnimatedContainer(duration: duration, color: color),
                ),
                // The tag sits over the end of the fill, kept inside the bar.
                AnimatedAlign(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  alignment: Alignment(f * 2 - 1, -1),
                  child: tag,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
