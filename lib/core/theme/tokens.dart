import 'package:flutter/material.dart';

/// Design tokens from docs/DESIGN.md (Stempel). One instance per brightness.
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
    required this.chrome,
    required this.onChrome,
    required this.chromeMuted,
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

  /// The navy bar under every tab: input bar and navigation.
  final Color chrome;
  final Color onChrome;
  final Color chromeMuted;
  final Color sunny;
  final Color success;
  final Color danger;
  final Color warning;

  static const light = SelaTokens(
    background: Color(0xFFDFE5EA),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFEEF1F3),
    ink: Color(0xFF14213D),
    inkMuted: Color(0xFF4A566E),
    line: Color(0xFFB7C1CD),
    brand: Color(0xFF14213D),
    onBrand: Color(0xFFFFFFFF),
    brandSoft: Color(0xFFBCCADB),
    chrome: Color(0xFF14213D),
    onChrome: Color(0xFFFFFFFF),
    chromeMuted: Color(0xFFB4BED1),
    sunny: Color(0xFFF7C548),
    success: Color(0xFF0E7C58),
    danger: Color(0xFFC4122F),
    warning: Color(0xFFA84E00),
  );

  static const dark = SelaTokens(
    background: Color(0xFF0E1730),
    surface: Color(0xFF1A2646),
    surfaceAlt: Color(0xFF243256),
    ink: Color(0xFFF1F4F9),
    inkMuted: Color(0xFFAAB6CC),
    line: Color(0xFF384872),
    brand: Color(0xFFF7C548),
    onBrand: Color(0xFF14213D),
    brandSoft: Color(0xFF34466F),
    chrome: Color(0xFF07102A),
    onChrome: Color(0xFFFFFFFF),
    chromeMuted: Color(0xFFA3AFC6),
    sunny: Color(0xFFF7C548),
    success: Color(0xFF45D6A2),
    danger: Color(0xFFFF7D88),
    warning: Color(0xFFF5A524),
  );

  static SelaTokens of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// Ink of a stamp. A stamp sits on its own white patch in both themes, so
/// these do not change with brightness.
abstract final class SelaStamp {
  static const red = Color(0xFFC4122F);
  static const ink = Color(0xFF14213D);
  static const patch = Color(0xF2FFFFFF);
}

/// Corner radii and spacing.
abstract final class SelaRadii {
  static const double card = 10;
  static const double block = 8;
  static const double input = 8;
  static const double pill = 4;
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

/// Reading text.
const selaFontFamily = 'Barlow';

/// Times, course codes, headings, stamps.
const selaDisplayFamily = 'BarlowCondensed';

/// Weeks and money.
const selaMonoFamily = 'DMMono';

/// Stempel's type styles that a [TextTheme] slot can't name.
abstract final class SelaType {
  /// All small caps from the font itself: the string stays as written, so
  /// screen readers and localized text are untouched.
  static const caps = [FontFeature.enable('smcp'), FontFeature.enable('c2sc')];

  /// Condensed heading in caps.
  static TextStyle display(
    double size, {
    Color? color,
    FontWeight weight = FontWeight.w700,
    double tracking = 0.4,
    double? height,
  }) => TextStyle(
    fontFamily: selaDisplayFamily,
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: tracking,
    height: height,
    fontFeatures: caps,
  );

  /// Condensed digits for a ticket's time.
  static TextStyle time(double size, {Color? color}) => TextStyle(
    fontFamily: selaDisplayFamily,
    fontSize: size,
    fontWeight: FontWeight.w700,
    color: color,
    height: 1.05,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  /// Monospaced figures: weeks and money.
  static TextStyle mono(
    double size, {
    Color? color,
    FontWeight weight = FontWeight.w400,
  }) => TextStyle(
    fontFamily: selaMonoFamily,
    fontSize: size,
    fontWeight: weight,
    color: color,
  );
}
