import 'dart:typed_data';

/// Records one short clip from the microphone for a cloud voice engine.
/// Implementations never throw.
abstract interface class AudioRecorderService {
  /// Starts recording; false without a microphone or its permission.
  Future<bool> start();

  /// Stops and returns the clip as WAV bytes (16 kHz mono), or null when
  /// nothing was recorded.
  Future<Uint8List?> stop();

  /// Stops and throws the clip away.
  Future<void> cancel();
}
