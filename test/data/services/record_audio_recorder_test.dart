import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:record/record.dart';
import 'package:sela/data/services/record_audio_recorder.dart';

class _NativeRecorder implements AudioRecorder {
  String? path;
  int starts = 0;
  bool failStart = false;
  bool failRead = false;
  Completer<void>? cancelGate;
  @override
  Future<bool> hasPermission({bool request = true}) async => true;
  @override
  Future<void> start(RecordConfig config, {required String path}) async {
    starts++;
    this.path = path;
    await File(path).writeAsBytes([1, 2, 3]);
    if (failStart) throw StateError('Native start failed');
  }

  @override
  Future<String?> stop() async => failRead ? '$path.missing' : path;
  @override
  Future<void> cancel() async {
    await cancelGate?.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  late Directory directory;
  setUp(() async {
    final root = await Directory('.dart_tool').create(recursive: true);
    directory = await root.createTemp('sela-recorder-test-');
  });
  tearDown(() async {
    // Delete only this test's newly-created directory inside the workspace.
    final prefix =
        '${Directory('.dart_tool').absolute.path}${Platform.pathSeparator}';
    if (!directory.absolute.path.startsWith(prefix)) {
      throw StateError('Unexpected test directory');
    }
    await directory.delete(recursive: true);
  });
  test('new recording waits for the old cancellation and cleanup', () async {
    final native = _NativeRecorder();
    final recorder = RecordAudioRecorder(native, () async => directory);
    expect(await recorder.start(), isTrue);
    native.cancelGate = Completer<void>();
    final cancelling = recorder.cancel();
    final restarting = recorder.start();
    await Future<void>.value();
    expect(native.starts, 1);
    native.cancelGate!.complete();
    await cancelling;
    expect(await restarting, isTrue);
    expect(native.starts, 2);
    expect(await File(native.path!).exists(), isTrue);
    expect(await recorder.stop(), [1, 2, 3]);
    expect(await File(native.path!).exists(), isFalse);
  });
  test('failed start and failed reads also remove temporary audio', () async {
    final native = _NativeRecorder()..failStart = true;
    final recorder = RecordAudioRecorder(native, () async => directory);
    expect(await recorder.start(), isFalse);
    expect(await File(native.path!).exists(), isFalse);
    native.failStart = false;
    native.failRead = true;
    expect(await recorder.start(), isTrue);
    expect(await recorder.stop(), isNull);
    expect(await File(native.path!).exists(), isFalse);
  });

  test('oversized native clips are rejected and removed', () async {
    final native = _NativeRecorder();
    final recorder = RecordAudioRecorder(native, () async => directory);
    expect(await recorder.start(), isTrue);
    await File(native.path!).writeAsBytes(List.filled(2 * 1024 * 1024 + 1, 0));
    expect(await recorder.stop(), isNull);
    expect(await File(native.path!).exists(), isFalse);
  });
}
