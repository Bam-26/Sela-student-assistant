import 'dart:async';

import '../../domain/services/ai_outcome.dart';
import '../../domain/services/audio_recorder.dart';
import '../../domain/services/voice_input.dart';
import 'cloud_transcriber.dart';

/// [VoiceInput] with the user's voice AI: records a clip, then sends it
/// when the user taps stop (or after [maxLength]). There are no live
/// words; the whole sentence arrives at the end.
class CloudVoiceInput implements VoiceInput {
  CloudVoiceInput({
    required this.recorder,
    required this.transcriber,
    this.onReport,
    this.maxLength = const Duration(seconds: 30),
  });

  final AudioRecorderService recorder;
  final CloudTranscriber transcriber;

  /// Told how each transcription ended and how long the clip was.
  final void Function(AiOutcome outcome, Duration clip)? onReport;
  final Duration maxLength;

  Timer? _limit;
  DateTime? _startedAt;
  String? _localeId;
  void Function(String text, bool isFinal)? _onText;
  void Function()? _onDone;
  void Function()? _onFailed;
  int _generation = 0;

  @override
  bool get stopsItself => false;

  @override
  Future<bool> start({
    String? localeId,
    required void Function(String text, bool isFinal) onText,
    required void Function() onDone,
    void Function()? onFailed,
  }) async {
    final generation = ++_generation;
    if (!await recorder.start()) return false;
    if (generation != _generation) {
      await recorder.cancel();
      return false;
    }
    _localeId = localeId;
    _onText = onText;
    _onDone = onDone;
    _onFailed = onFailed;
    _startedAt = DateTime.now();
    _limit = Timer(maxLength, stop);
    return true;
  }

  @override
  Future<void> stop() async {
    final onText = _onText;
    final onDone = _onDone;
    final onFailed = _onFailed;
    final startedAt = _startedAt;
    final generation = _generation;
    if (onDone == null) return;
    _limit?.cancel();
    _onText = _onDone = _onFailed = null;
    final clip = startedAt == null
        ? Duration.zero
        : DateTime.now().difference(startedAt);
    final wav = await recorder.stop();
    if (generation != _generation) return;
    if (wav == null) {
      onFailed?.call();
      onDone();
      return;
    }
    final (outcome, text) = await transcriber.transcribe(
      wav,
      localeId: _localeId,
    );
    if (generation != _generation) return;
    onReport?.call(outcome, clip);
    if (text != null) {
      onText?.call(text, true);
    } else {
      onFailed?.call();
    }
    onDone();
  }

  @override
  Future<void> cancel() async {
    _generation++;
    _limit?.cancel();
    final recording = _onDone != null;
    _onText = _onDone = _onFailed = null;
    if (recording) await recorder.cancel();
  }
}
