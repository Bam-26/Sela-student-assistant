/// Turns speech into text. Implementations never throw: a recognizer that
/// is missing, denied or failing just reports "not started" / done.
abstract interface class VoiceInput {
  /// Whether listening ends by itself when the speaker pauses (the phone's
  /// recognizer). A cloud engine records until [stop] is called.
  bool get stopsItself;

  /// Starts listening. [onText] gets the words so far (`isFinal` on the
  /// last one); [onDone] is called once when listening ends for any reason.
  /// [onFailed] is called before [onDone] when the engine heard the clip
  /// but could not turn it into text (the words are lost: say it again).
  /// [localeId] like `id_ID`; null = the phone's language.
  /// Returns false when it could not start (no recognizer, no permission).
  Future<bool> start({
    String? localeId,
    required void Function(String text, bool isFinal) onText,
    required void Function() onDone,
    void Function()? onFailed,
  });

  /// Stops listening; the final words still arrive through `onText`.
  Future<void> stop();

  /// Discards a recording and ignores any late transcript. Unlike [stop],
  /// leaving a screen must not submit the clip for transcription.
  Future<void> cancel();
}
