import 'package:flutter/services.dart';

/// Small haptic cues for key actions (save, delete, done, move). Failures
/// (no vibrator, tests) are ignored.
abstract final class Haptics {
  /// Something was saved or completed.
  static void success() => HapticFeedback.lightImpact().ignore();

  /// Something was removed.
  static void delete() => HapticFeedback.mediumImpact().ignore();

  /// A selection changed (tabs, chips).
  static void select() => HapticFeedback.selectionClick().ignore();
}
