import 'package:flutter/painting.dart';

import '../theme/tokens.dart';

/// Sela's mood, which drives the mascot's color and face.
enum SelaMood {
  morning(SelaMascotColors.morning),
  day(SelaMascotColors.day),
  focus(SelaMascotColors.focus),
  night(SelaMascotColors.night),

  /// Today's tasks are all done.
  cheerful(SelaMascotColors.cheerful),

  /// A class today was cancelled, moved or changed room.
  surprised(SelaMascotColors.surprised),

  /// Parsing or saving a line.
  thinking(SelaMascotColors.thinking),

  /// Just saved a line.
  wink(SelaMascotColors.wink),

  /// Empty states.
  shy(SelaMascotColors.shy),

  /// Error states.
  sad(SelaMascotColors.sad),

  /// Past midnight.
  sleepy(SelaMascotColors.sleepy);

  const SelaMood(this.color);

  final Color color;

  /// Mood by time of day: sleepy 00–05, morning 05–11, day 11–17, night 17–24.
  /// The other moods are never returned here; they follow what is happening.
  static SelaMood forTime(DateTime time) {
    final h = time.hour;
    if (h < 5) return SelaMood.sleepy;
    if (h < 11) return SelaMood.morning;
    if (h < 17) return SelaMood.day;
    return SelaMood.night;
  }
}

/// Standard mascot sizes from DESIGN.md.
abstract final class SelaMascotSize {
  static const double inline = 28;
  static const double card = 44;
  static const double onboarding = 96;
}
