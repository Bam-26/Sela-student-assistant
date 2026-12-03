import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Stempel's shared pieces (docs/DESIGN.md): tickets, stamps, perforations
/// and receipt paper.

/// Dash pattern shared by perforations and dashed outlines.
const double _dash = 4;
const double _gap = 3.5;

Path _dashed(Path source) {
  final out = Path();
  for (final PathMetric m in source.computeMetrics()) {
    var d = 0.0;
    while (d < m.length) {
      out.addPath(m.extractPath(d, d + _dash), Offset.zero);
      d += _dash + _gap;
    }
  }
  return out;
}

/// A rounded rectangle with a punched notch at the top and bottom of the
/// tear line, [stubWidth] from the left. Optional (dashed) outline.
class TicketBorder extends ShapeBorder {
  const TicketBorder({
    required this.stubWidth,
    this.radius = SelaRadii.card,
    this.notch = 6,
    this.outline,
    this.side = BorderSide.none,
    this.edgeNotches = false,
  });

  final double stubWidth;
  final double radius;
  final double notch;

  /// When set, a dashed outline in this color.
  final Color? outline;
  final BorderSide side;
  final bool edgeNotches;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final r = Radius.circular(radius);
    final n = Radius.circular(notch);
    final x = rect.left + stubWidth;
    final path = Path()
      ..moveTo(rect.left + radius, rect.top)
      ..lineTo(x - notch, rect.top)
      ..arcToPoint(Offset(x + notch, rect.top), radius: n, clockwise: false)
      ..lineTo(rect.right - radius, rect.top)
      ..arcToPoint(Offset(rect.right, rect.top + radius), radius: r)
      ..lineTo(rect.right, rect.bottom - radius)
      ..arcToPoint(Offset(rect.right - radius, rect.bottom), radius: r)
      ..lineTo(x + notch, rect.bottom)
      ..arcToPoint(Offset(x - notch, rect.bottom), radius: n, clockwise: false)
      ..lineTo(rect.left + radius, rect.bottom)
      ..arcToPoint(Offset(rect.left, rect.bottom - radius), radius: r)
      ..lineTo(rect.left, rect.top + radius)
      ..arcToPoint(Offset(rect.left + radius, rect.top), radius: r)
      ..close();
    if (!edgeNotches) return path;
    return Path.combine(
      PathOperation.difference,
      path,
      Path()
        ..addOval(Rect.fromCircle(center: rect.centerLeft, radius: notch))
        ..addOval(Rect.fromCircle(center: rect.centerRight, radius: notch)),
    );
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final color = outline;
    if (color != null) {
      canvas.drawPath(
        _dashed(getOuterPath(rect)),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
    if (side.style == BorderStyle.solid && side.width > 0) {
      canvas.drawPath(
        getOuterPath(rect.deflate(side.width / 2)),
        Paint()
          ..color = side.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = side.width,
      );
    }
  }

  @override
  ShapeBorder scale(double t) => TicketBorder(
    stubWidth: stubWidth * t,
    radius: radius * t,
    notch: notch * t,
    outline: outline,
    side: side.scale(t),
    edgeNotches: edgeNotches,
  );

  // Material animates shape changes; an equal shape must not count as one.
  @override
  bool operator ==(Object other) =>
      other is TicketBorder &&
      other.stubWidth == stubWidth &&
      other.radius == radius &&
      other.notch == notch &&
      other.outline == outline &&
      other.side == side &&
      other.edgeNotches == edgeNotches;

  @override
  int get hashCode =>
      Object.hash(stubWidth, radius, notch, outline, side, edgeNotches);
}

/// A tear-off ticket: a stub, a dashed tear line and a body.
class Ticket extends StatelessWidget {
  const Ticket({
    super.key,
    required this.fill,
    required this.stub,
    required this.body,
    this.stubColor,
    this.stubWidth = 68,
    this.tearColor,
    this.outline,
    this.minHeight = 64,
    this.bodyPadding = const EdgeInsets.fromLTRB(
      SelaSpacing.md,
      SelaSpacing.sm,
      SelaSpacing.sm,
      SelaSpacing.sm,
    ),
    this.onTap,
    this.onLongPress,
    this.side = BorderSide.none,
    this.edgeNotches = false,
    this.radius = SelaRadii.card,
  });

  final Color fill;

  /// Defaults to [fill].
  final Color? stubColor;
  final Widget stub;
  final Widget body;

  /// In text units: it grows with the text scale.
  final double stubWidth;
  final Color? tearColor;

  /// Dashed outline, for tickets that aren't printed yet (free slots).
  final Color? outline;
  final double minHeight;
  final EdgeInsetsGeometry bodyPadding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final BorderSide side;
  final bool edgeNotches;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final width = MediaQuery.textScalerOf(context).scale(stubWidth);
    final border = TicketBorder(
      stubWidth: width,
      outline: outline,
      side: side,
      edgeNotches: edgeNotches,
      radius: radius,
    );
    return Material(
      color: fill,
      shape: border,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        customBorder: border,
        onTap: onTap,
        onLongPress: onLongPress,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ColoredBox(
                  color: stubColor ?? Colors.transparent,
                  child: SizedBox(
                    width: width - 1,
                    child: Center(child: stub),
                  ),
                ),
                SizedBox(
                  width: 2,
                  child: CustomPaint(
                    painter: PerforationPainter(
                      color: tearColor ?? outline ?? t.line,
                      vertical: true,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(padding: bodyPadding, child: body),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A ticket's stub: start time big, a smaller second line under it.
class TicketTime extends StatelessWidget {
  const TicketTime({
    super.key,
    required this.time,
    required this.color,
    this.detail,
    this.size = 22,
    this.struck = false,
  });

  final String time;
  final String? detail;
  final Color color;
  final double size;
  final bool struck;

  @override
  Widget build(BuildContext context) {
    final decoration = struck ? TextDecoration.lineThrough : null;
    final detail = this.detail;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          time,
          maxLines: 1,
          style: SelaType.time(
            size,
            color: color,
          ).copyWith(decoration: decoration),
        ),
        if (detail != null)
          Text(
            detail,
            maxLines: 1,
            style: SelaType.time(
              size * 0.66,
              color: color,
            ).copyWith(fontWeight: FontWeight.w600, decoration: decoration),
          ),
      ],
    );
  }
}

/// A dashed line.
class PerforationPainter extends CustomPainter {
  const PerforationPainter({required this.color, this.vertical = false});

  final Color color;
  final bool vertical;

  @override
  void paint(Canvas canvas, Size size) {
    final line = vertical
        ? (Path()
            ..moveTo(size.width / 2, 0)
            ..lineTo(size.width / 2, size.height))
        : (Path()
            ..moveTo(0, size.height / 2)
            ..lineTo(size.width, size.height / 2));
    canvas.drawPath(
      _dashed(line),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(PerforationPainter old) =>
      old.color != color || old.vertical != vertical;
}

/// A horizontal perforation between receipt lines.
class DashedLine extends StatelessWidget {
  const DashedLine({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 2,
    width: double.infinity,
    child: CustomPaint(
      painter: PerforationPainter(color: SelaTokens.of(context).line),
    ),
  );
}

/// A rubber stamp: the word in a thick box on a white patch, slightly askew,
/// thumped on when it first appears. Straight at large text sizes, and no
/// thump when the platform asks to reduce motion.
class StampLabel extends StatelessWidget {
  const StampLabel({
    super.key,
    required this.label,
    this.color = SelaStamp.red,
    this.angle = -0.08,
  });

  final String label;
  final Color color;

  /// Radians.
  final double angle;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final large = MediaQuery.textScalerOf(context).scale(10) > 11.5;
    final stamp = Transform.rotate(
      angle: large ? 0 : angle,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: SelaStamp.patch,
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(SelaRadii.pill),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 1, 6, 3),
          child: Text(
            label,
            maxLines: 1,
            style: SelaType.display(16, color: color, tracking: 0.7),
          ),
        ),
      ),
    );
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: reduce
          ? stamp
          : TweenAnimationBuilder<double>(
              tween: Tween(begin: 1.45, end: 1),
              duration: const Duration(milliseconds: 170),
              curve: Curves.easeOutCubic,
              builder: (context, scale, child) => Opacity(
                opacity: ((1.45 - scale) / 0.25).clamp(0.0, 1.0),
                child: Transform.scale(scale: scale, child: child),
              ),
              child: stamp,
            ),
    );
  }
}

/// A till receipt: white paper with a torn zigzag bottom edge.
class ReceiptPaper extends StatelessWidget {
  const ReceiptPaper({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipPath(
    clipper: const _ReceiptClipper(),
    child: ColoredBox(
      color: SelaTokens.of(context).surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          SelaSpacing.lg,
          SelaSpacing.lg,
          SelaSpacing.lg,
          SelaSpacing.xl,
        ),
        child: child,
      ),
    ),
  );
}

class _ReceiptClipper extends CustomClipper<Path> {
  const _ReceiptClipper();

  static const double _tooth = 12;
  static const double _depth = 7;

  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - _depth);
    var x = size.width;
    var down = true;
    while (x > 0) {
      x = (x - _tooth / 2).clamp(0.0, size.width);
      path.lineTo(x, down ? size.height : size.height - _depth);
      down = !down;
    }
    return path..close();
  }

  @override
  bool shouldReclip(_ReceiptClipper oldClipper) => false;
}
