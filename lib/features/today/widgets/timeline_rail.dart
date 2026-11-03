import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Width of the route line next to the timeline's time column.
const double timelineRailWidth = 14;

/// How one timeline row marks the route line.
enum RailMark {
  /// A class or event: a solid stretch of its color.
  bar,

  /// A cancelled or moved class: the outline of its stretch.
  hollowBar,

  /// A task: a ring on the line.
  station,

  /// A finished task: a filled dot on the line.
  stationDone,

  /// Free time: dots instead of a line.
  gap,
}

/// One row's piece of the route line. Decorative: the row's text says it all.
class TimelineRail extends StatelessWidget {
  const TimelineRail({super.key, required this.mark, required this.color});

  final RailMark mark;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return CustomPaint(
      painter: _RailPainter(
        mark: mark,
        color: color,
        line: t.line,
        background: t.background,
      ),
    );
  }
}

class _RailPainter extends CustomPainter {
  const _RailPainter({
    required this.mark,
    required this.color,
    required this.line,
    required this.background,
  });

  final RailMark mark;
  final Color color;
  final Color line;
  final Color background;

  /// Space under a bar, so two stretches read as separate.
  static const double _barGap = 6;

  /// Stations sit level with the row's first line of text.
  static const double _stationY = 16;
  static const double _stationRadius = 6;
  static const double _dotSpacing = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    if (mark == RailMark.gap) {
      final dot = Paint()..color = color;
      for (var y = _dotSpacing / 2; y < size.height; y += _dotSpacing) {
        canvas.drawCircle(Offset(cx, y), 1.5, dot);
      }
      return;
    }
    canvas.drawLine(
      Offset(cx, 0),
      Offset(cx, size.height),
      Paint()
        ..color = line
        ..strokeWidth = 2,
    );
    switch (mark) {
      case RailMark.bar:
      case RailMark.hollowBar:
        final bar = RRect.fromRectAndRadius(
          Rect.fromLTWH(1, 0, size.width - 2, size.height - _barGap),
          Radius.circular(size.width / 2),
        );
        if (mark == RailMark.bar) {
          canvas.drawRRect(bar, Paint()..color = color);
        } else {
          canvas.drawRRect(bar, Paint()..color = background);
          canvas.drawRRect(
            bar,
            Paint()
              ..color = color
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2,
          );
        }
      case RailMark.station:
        final c = Offset(cx, _stationY);
        canvas.drawCircle(c, _stationRadius, Paint()..color = background);
        canvas.drawCircle(
          c,
          _stationRadius,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
      case RailMark.stationDone:
        canvas.drawCircle(
          Offset(cx, _stationY),
          _stationRadius,
          Paint()..color = color,
        );
      case RailMark.gap:
        break;
    }
  }

  @override
  bool shouldRepaint(_RailPainter old) =>
      old.mark != mark ||
      old.color != color ||
      old.line != line ||
      old.background != background;
}
