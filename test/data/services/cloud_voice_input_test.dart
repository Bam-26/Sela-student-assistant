import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sela/data/services/ai_http.dart';
import 'package:sela/data/services/cloud_transcriber.dart';
import 'package:sela/data/services/cloud_voice_input.dart';
import 'package:sela/domain/entities/ai_engine.dart';

import '../../helpers/fake_services.dart';

class _DelayedRead extends FakeAudioRecorder {
  final bytes = Completer<Uint8List?>();

  @override
  Future<Uint8List?> stop() => bytes.future;
}

void main() {
  late int uploads;
  late int callbacks;
  late Completer<AiHttpResponse> response;
  late Completer<void> sent;

  setUp(() {
    uploads = 0;
    callbacks = 0;
    response = Completer<AiHttpResponse>();
    sent = Completer<void>();
  });

  CloudVoiceInput engine(FakeAudioRecorder recorder) => CloudVoiceInput(
    recorder: recorder,
    transcriber: CloudTranscriber(
      choice: const EngineChoice(VoiceAiProvider.openai),
      keys: FakeAiKeyStore()..keys['openai'] = 'test-key',
      upload: (_, _, _, _) async {
        uploads++;
        sent.complete();
        return response.future;
      },
      postJson: (_, _, _) => throw StateError('No JSON requests expected'),
    ),
    onReport: (_, _) => callbacks++,
  );

  Future<void> start(CloudVoiceInput voice) => voice
      .start(
        onText: (_, _) => callbacks++,
        onDone: () => callbacks++,
        onFailed: () => callbacks++,
      )
      .then((ok) => expect(ok, isTrue));

  test(
    'cancel discards a recording without uploading or delivering callbacks',
    () async {
      final recorder = FakeAudioRecorder();
      final voice = engine(recorder);
      await start(voice);
      expect(recorder.recording, isTrue);
      await voice.cancel();
      await voice.stop();
      expect(recorder.recording, isFalse);
      expect(uploads, 0);
      expect(callbacks, 0);
    },
  );

  test('cancel while reading the clip prevents an upload', () async {
    final recorder = _DelayedRead();
    final voice = engine(recorder);
    await start(voice);
    final pending = voice.stop();
    await voice.cancel();
    recorder.bytes.complete(Uint8List.fromList([1, 2]));
    await pending;
    expect(uploads, 0);
    expect(callbacks, 0);
  });

  test('cancel ignores a response already in flight', () async {
    final voice = engine(FakeAudioRecorder());
    await start(voice);
    final pending = voice.stop();
    await sent.future;
    expect(uploads, 1);
    await voice.cancel();
    response.complete(const AiHttpResponse(200, '{"text":"meeting tomorrow"}'));
    await pending;
    expect(callbacks, 0);
  });

  test(
    'an empty clip reports failure and ends once, without a request',
    () async {
      final voice = engine(FakeAudioRecorder()..clip = null);
      await start(voice);
      await voice.stop();
      expect(uploads, 0);
      expect(callbacks, 2); // onFailed + onDone
    },
  );
}
