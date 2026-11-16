import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';

/// A square task checkbox (44 px tap target). Turning it done plays a small
/// dot burst (≤ 400 ms), skipped when the platform asks to reduce motion.
class DoneCheck extends StatefulWidget {
  const DoneCheck({
    super.key,
    required this.done,
    required this.onChanged,
    required this.semanticLabel,
  });

  final bool done;
  final VoidCallback onChanged;
  final String semanticLabel;

  @override
  State<DoneCheck> createState() => _DoneCheckState();
}

class _DoneCheckState extends State<DoneCheck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );

  @override
  void didUpdateWidget(DoneCheck oldWidget) {
    super.didUpdateWidget(oldWidget);
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!oldWidget.done && widget.done && !reduce) {
      _burst.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return Semantics(
      checked: widget.done,
      label: widget.semanticLabel,
      button: true,
      child: InkResponse(
        onTap: widget.onChanged,
        radius: 22,
        child: SizedBox.square(
          dimension: 44,
          child: AnimatedBuilder(
            animation: _burst,
            builder: (context, child) =>
                CustomPaint(painter: _BurstPainter(_burst.value), child: child),
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  color: widget.done ? t.success : Colors.transparent,
                  border: Border.all(
                    color: widget.done ? t.success : t.inkMuted,
                    width: 2,
                  ),
                ),
                child: widget.done
                    ? Icon(
                        Icons.check,
                        size: 14,
                        color: CoursePalette.onColor(t.success),
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final center = size.center(Offset.zero);
    final eased = Curves.easeOut.transform(progress);
    final distance = 12 + 12 * eased;
    final radius = 2.5 * (1 - progress);
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final paint = Paint()
        ..color = CoursePalette.colorAt(i).withValues(alpha: 1 - progress);
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * distance,
        radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.progress != progress;
}
