import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'sela_mood.dart';

export 'sela_mood.dart';

/// Sela, drawn in code: a soft squircle blob with two eyes and a smile.
/// Bobs gently (2 s loop, 2 px) unless the platform asks to reduce motion.
class SelaMascot extends StatefulWidget {
  const SelaMascot({
    super.key,
    this.mood = SelaMood.day,
    this.size = SelaMascotSize.card,
    this.animate = true,
  });

  final SelaMood mood;
  final double size;
  final bool animate;

  @override
  State<SelaMascot> createState() => _SelaMascotState();
}

class _SelaMascotState extends State<SelaMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bob = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(SelaMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.animate && !reduce) {
      if (!_bob.isAnimating) _bob.repeat();
    } else {
      _bob
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bobAmplitude = (2.0 * widget.size / SelaMascotSize.card).clamp(
      1.0,
      4.0,
    );
    return Semantics(
      label: AppLocalizations.of(context).mascotLabel,
      image: true,
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _bob,
          builder: (context, child) => Transform.translate(
            offset: Offset(
              0,
              -(1 - math.cos(_bob.value * 2 * math.pi)) / 2 * bobAmplitude,
            ),
            child: child,
          ),
          child: CustomPaint(
            painter: SelaMascotPainter(widget.mood),
            size: Size.square(widget.size),
          ),
        ),
      ),
    );
  }
}

/// Paints Sela for a given [mood]. Public so it can be golden-tested later.
class SelaMascotPainter extends CustomPainter {
  const SelaMascotPainter(this.mood);

  final SelaMood mood;

  static const _ink = Color(0xFF1F1D2B);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // Leave a little headroom for the bob.
    final body = Rect.fromLTWH(w * 0.06, h * 0.1, w * 0.88, h * 0.84);
    final rrect = RRect.fromRectAndRadius(body, Radius.circular(w * 0.36));

    canvas.drawRRect(
      rrect.shift(Offset(0, h * 0.03)),
      Paint()..color = mood.color.withValues(alpha: 0.25),
    );
    canvas.drawRRect(rrect, Paint()..color = mood.color);
    // Soft highlight top-left.
    canvas.drawOval(
      Rect.fromLTWH(w * 0.2, h * 0.18, w * 0.22, h * 0.12),
      Paint()..color = Colors.white.withValues(alpha: 0.28),
    );

    final eyeY = h * 0.46;
    final eyeDx = w * 0.17;
    final eyeW = w * 0.11;
    final eyeH = switch (mood) {
      SelaMood.morning => h * 0.2,
      SelaMood.night => h * 0.07,
      _ => h * 0.16,
    };
    final inkPaint = Paint()..color = _ink;
    for (final sign in [-1.0, 1.0]) {
      final c = Offset(w / 2 + sign * eyeDx, eyeY);
      if (mood == SelaMood.night) {
        // Sleepy: half-closed lids drawn as lower half-ovals.
        final r = Rect.fromCenter(
          center: c,
          width: eyeW * 1.2,
          height: eyeH * 2,
        );
        canvas.drawArc(r, 0, math.pi, true, inkPaint);
      } else {
        canvas.drawOval(
          Rect.fromCenter(center: c, width: eyeW, height: eyeH),
          inkPaint,
        );
        canvas.drawCircle(
          c.translate(-eyeW * 0.15, -eyeH * 0.2),
          eyeW * 0.18,
          Paint()..color = Colors.white,
        );
      }
      if (mood == SelaMood.focus) {
        // Determined eyebrows, slanting down toward the middle.
        final brow = Paint()
          ..color = _ink
          ..strokeWidth = math.max(1, w * 0.04)
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          c.translate(sign * eyeW * 0.9, -eyeH * 0.85),
          c.translate(-sign * eyeW * 0.5, -eyeH * 0.6),
          brow,
        );
      }
    }

    final smile = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, w * 0.045)
      ..strokeCap = StrokeCap.round;
    final smileW = mood == SelaMood.morning ? w * 0.22 : w * 0.16;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w / 2, h * 0.62),
        width: smileW,
        height: h * 0.12,
      ),
      0.15 * math.pi,
      0.7 * math.pi,
      false,
      smile,
    );
  }

  @override
  bool shouldRepaint(SelaMascotPainter oldDelegate) => oldDelegate.mood != mood;
}
