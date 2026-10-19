import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The 8 course colors from docs/DESIGN.md. Courses store a `colorIndex`
/// that cycles through this list.
abstract final class CoursePalette {
  static const List<Color> colors = [
    Color(0xFFFF6B5B), // coral
    Color(0xFFFF9F1C), // tangerine
    Color(0xFFF7C548), // sunflower
    Color(0xFF2EC4B6), // mint
    Color(0xFF3A86FF), // sky
    Color(0xFF8338EC), // grape
    Color(0xFFFF5DA2), // bubblegum
    Color(0xFF8AC926), // lime
  ];

  static const List<String> names = [
    'coral',
    'tangerine',
    'sunflower',
    'mint',
    'sky',
    'grape',
    'bubblegum',
    'lime',
  ];

  /// Opacity of the block fill relative to the full color.
  static const double tintAmount = 0.14;

  static const Color _darkInk = Color(0xFF1F1D2B);
  static const Color _lightInk = Color(0xFFFFFFFF);

  /// Color for [index], cycling (negative indexes wrap too).
  static Color colorAt(int index) => colors[index % colors.length];

  /// Opaque 14% tint of [color] over [background] (block fill).
  static Color tint(Color color, {Color background = Colors.white}) =>
      Color.alphaBlend(color.withValues(alpha: tintAmount), background);

  /// Text color (dark ink or white) with the best contrast on [fill].
  static Color onColor(Color fill) {
    final dark = contrastRatio(_darkInk, fill);
    final light = contrastRatio(_lightInk, fill);
    return dark >= light ? _darkInk : _lightInk;
  }

  /// WCAG relative luminance.
  static double relativeLuminance(Color c) {
    double channel(double v) => v <= 0.03928
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * channel(c.r) +
        0.7152 * channel(c.g) +
        0.0722 * channel(c.b);
  }

  /// WCAG contrast ratio between two colors (1..21).
  static double contrastRatio(Color a, Color b) {
    final la = relativeLuminance(a);
    final lb = relativeLuminance(b);
    final hi = math.max(la, lb);
    final lo = math.min(la, lb);
    return (hi + 0.05) / (lo + 0.05);
  }
}
