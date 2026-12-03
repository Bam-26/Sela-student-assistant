import 'package:speech_to_text/speech_to_text.dart';

import '../../domain/services/voice_input.dart';

/// [VoiceInput] with the phone's own speech recognizer (speech_to_text):
/// free, no key, live words, offline when the language pack is installed.
/// The first start asks for the microphone permission.
class PhoneVoiceInput implements VoiceInput {
  PhoneVoiceInput([SpeechToText? speech]) : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;
  void Function()? _onDone;
  int _generation = 0;

  void _finish() {
    final done = _onDone;
    _onDone = null;
    done?.call();
  }

  @override
  bool get stopsItself => true;

  @override
  Future<bool> start({
    String? localeId,
    required void Function(String text, bool isFinal) onText,
    required void Function() onDone,
    void Function()? onFailed,
  }) async {
    final generation = ++_generation;
    try {
      final ready = await _speech.initialize(
        onError: (_) {
          _finish();
        },
        onStatus: (status) {
          // initialize installs these listeners only once. Always finish
          // the current session, rather than capturing the first one.
          if (status == SpeechToText.doneStatus) _finish();
        },
      );
      if (!ready || generation != _generation) return false;
      _onDone = onDone;
      await _speech.listen(
        onResult: (r) {
          if (generation == _generation) {
            onText(r.recognizedWords, r.finalResult);
          }
        },
        listenOptions: SpeechListenOptions(
          localeId: localeId,
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 3),
        ),
      );
      return true;
    } on Object {
      _onDone = null;
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _speech.stop();
    } on Object {
      _finish();
    }
  }

  @override
  Future<void> cancel() async {
    _generation++;
    _onDone = null;
    try {
      await _speech.cancel();
    } on Object {
      // No active recognizer, or the screen has already closed.
    }
  }
}
