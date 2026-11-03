import 'package:flutter/material.dart';

/// Design tokens from docs/DESIGN.md. One instance per brightness.
@immutable
class SelaTokens {
  const SelaTokens({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.ink,
    required this.inkMuted,
    required this.line,
    required this.brand,
    required this.onBrand,
    required this.brandSoft,
    required this.sunny,
    required this.success,
    required this.danger,
    required this.warning,
  });

  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color ink;
  final Color inkMuted;
  final Color line;
  final Color brand;

  /// Text and icons on [brand] (≥ 4.5:1 in both themes).
  final Color onBrand;
  final Color brandSoft;
  final Color sunny;
  final Color success;
  final Color danger;
  final Color warning;

  static const light = SelaTokens(
    background: Color(0xFFFBF8F3),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF3EEE6),
    ink: Color(0xFF1F1D2B),
    inkMuted: Color(0xFF6B6878),
    line: Color(0xFFE7E1D8),
    brand: Color(0xFF5B5BD6),
    onBrand: Color(0xFFFFFFFF),
    brandSoft: Color(0xFFE9E8FB),
    sunny: Color(0xFFFFB020),
    success: Color(0xFF2BB673),
    danger: Color(0xFFE5484D),
    warning: Color(0xFFF5A524),
  );

  static const dark = SelaTokens(
    background: Color(0xFF16151D),
    surface: Color(0xFF201F29),
    surfaceAlt: Color(0xFF2A2934),
    ink: Color(0xFFF2F0F7),
    inkMuted: Color(0xFFA09DB0),
    line: Color(0xFF34323F),
    brand: Color(0xFF8B8BF0),
    onBrand: Color(0xFF16151D),
    // Not specified in DESIGN.md: a deep brand tint that works on dark surfaces.
    brandSoft: Color(0xFF2E2D52),
    sunny: Color(0xFFFFB020),
    success: Color(0xFF2BB673),
    danger: Color(0xFFE5484D),
    warning: Color(0xFFF5A524),
  );

  static SelaTokens of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// Corner radii and spacing.
abstract final class SelaRadii {
  static const double card = 20;
  static const double block = 14;
  static const double input = 28;
  static const double pill = 999;
}

abstract final class SelaSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Mascot palette (independent of brightness).
abstract final class SelaMascotColors {
  static const morning = Color(0xFFFFB020);
  static const day = Color(0xFF5B5BD6);
  static const focus = Color(0xFF2EC4B6);
  static const night = Color(0xFF8338EC);
}

const selaFontFamily = 'PlusJakartaSans';
