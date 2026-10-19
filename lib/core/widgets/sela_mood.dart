import 'package:flutter/painting.dart';

import '../theme/tokens.dart';

/// Sela's mood, which drives the mascot's color and face.
enum SelaMood {
  morning(SelaMascotColors.morning),
  day(SelaMascotColors.day),
  focus(SelaMascotColors.focus),
  night(SelaMascotColors.night);

  const SelaMood(this.color);

  final Color color;

  /// Mood by time of day: morning 05–11, day 11–17, night 17–05.
  /// [focus] is never returned here; it is used while a suggestion is shown.
  static SelaMood forTime(DateTime time) {
    final h = time.hour;
    if (h >= 5 && h < 11) return SelaMood.morning;
    if (h >= 11 && h < 17) return SelaMood.day;
    return SelaMood.night;
  }
}

/// Standard mascot sizes from DESIGN.md.
abstract final class SelaMascotSize {
  static const double inline = 28;
  static const double card = 44;
  static const double onboarding = 96;
}
