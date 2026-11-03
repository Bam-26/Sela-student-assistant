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

    if (mood == SelaMood.shy) {
      // Blush under the eyes.
      final blush = Paint()..color = const Color(0x99FF6B5B);
      for (final x in [0.22, 0.78]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * x, h * 0.59),
            width: w * 0.14,
            height: h * 0.09,
          ),
          blush,
        );
      }
    }

    final eyeY = h * 0.46;
    final eyeDx = w * 0.17;
    final eyeW = w * 0.11;
    final eyeH = switch (mood) {
      SelaMood.morning || SelaMood.cheerful || SelaMood.surprised => h * 0.2,
      _ => h * 0.16,
    };
    final inkPaint = Paint()..color = _ink;
    final brow = Paint()
      ..color = _ink
      ..strokeWidth = math.max(1, w * 0.04)
      ..strokeCap = StrokeCap.round;
    for (final sign in [-1.0, 1.0]) {
      final c = Offset(w / 2 + sign * eyeDx, eyeY);
      final halfClosed =
          mood == SelaMood.night ||
          mood == SelaMood.sleepy ||
          (mood == SelaMood.wink && sign > 0);
      if (halfClosed) {
        // Half-closed lids drawn as lower half-ovals.
        final r = Rect.fromCenter(
          center: c,
          width: eyeW * 1.2,
          height: h * 0.14,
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
      final outer = c.translate(sign * eyeW * 0.9, -eyeH * 0.85);
      final inner = c.translate(-sign * eyeW * 0.5, -eyeH * 0.6);
      if (mood == SelaMood.focus) {
        // Determined eyebrows, slanting down toward the middle.
        canvas.drawLine(outer, inner, brow);
      } else if (mood == SelaMood.sad) {
        // Worried eyebrows, slanting up toward the middle.
        canvas.drawLine(
          Offset(outer.dx, inner.dy),
          Offset(inner.dx, outer.dy),
          brow,
        );
      } else if (mood == SelaMood.thinking && sign > 0) {
        // One raised eyebrow.
        canvas.drawLine(
          Offset(inner.dx, outer.dy),
          outer.translate(0, -h * 0.024),
          brow,
        );
      }
    }

    final mouth = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, w * 0.045)
      ..strokeCap = StrokeCap.round;
    switch (mood) {
      case SelaMood.surprised:
        canvas.drawCircle(Offset(w / 2, h * 0.67), w * 0.035, mouth);
      case SelaMood.sleepy:
        canvas.drawCircle(Offset(w / 2, h * 0.67), w * 0.03, mouth);
      case SelaMood.thinking:
        canvas.drawLine(
          Offset(w * 0.44, h * 0.655),
          Offset(w * 0.56, h * 0.655),
          mouth,
        );
      case SelaMood.sad:
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w / 2, h * 0.7176),
            width: w * 0.16,
            height: h * 0.12,
          ),
          1.15 * math.pi,
          0.7 * math.pi,
          false,
          mouth,
        );
      case SelaMood.cheerful:
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w / 2, h * 0.635),
            width: w * 0.24,
            height: h * 0.18,
          ),
          0,
          math.pi,
          false,
          mouth,
        );
      default:
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w / 2, h * 0.62),
            width: mood == SelaMood.morning ? w * 0.22 : w * 0.16,
            height: h * 0.12,
          ),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          mouth,
        );
    }
  }

  @override
  bool shouldRepaint(SelaMascotPainter oldDelegate) => oldDelegate.mood != mood;
}
