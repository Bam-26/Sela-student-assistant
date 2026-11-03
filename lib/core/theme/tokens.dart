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
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF2F2F6),
    ink: Color(0xFF15141F),
    inkMuted: Color(0xFF62606E),
    line: Color(0xFFE3E3EA),
    brand: Color(0xFF4A47C9),
    onBrand: Color(0xFFFFFFFF),
    brandSoft: Color(0xFFECECFB),
    sunny: Color(0xFFFFB020),
    success: Color(0xFF2BB673),
    danger: Color(0xFFCD2B31),
    warning: Color(0xFFF5A524),
  );

  static const dark = SelaTokens(
    background: Color(0xFF101016),
    surface: Color(0xFF1A1A22),
    surfaceAlt: Color(0xFF24242E),
    ink: Color(0xFFF4F4F8),
    inkMuted: Color(0xFFA3A1B0),
    line: Color(0xFF2F2F3A),
    brand: Color(0xFF9A99F5),
    onBrand: Color(0xFF101016),
    brandSoft: Color(0xFF2A2950),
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
  static const double card = 16;
  static const double block = 12;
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
  static const cheerful = Color(0xFFFF6B5B);
  static const surprised = Color(0xFFFF9F1C);
  static const thinking = Color(0xFF3A86FF);
  static const wink = Color(0xFFFF5DA2);
  static const shy = Color(0xFFF7C548);
  static const sad = Color(0xFF7C8BA1);
  static const sleepy = Color(0xFF6F6BD8);
}

const selaFontFamily = 'PlusJakartaSans';
