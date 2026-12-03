import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../domain/services/audio_recorder.dart';

/// [AudioRecorderService] with the `record` package. The clip lives in the
/// app's temp folder only until it is read, then it is deleted.
class RecordAudioRecorder implements AudioRecorderService {
  RecordAudioRecorder([
    AudioRecorder? recorder,
    Future<Directory> Function()? temporaryDirectory,
  ]) : _recorder = recorder ?? AudioRecorder(),
       _temporaryDirectory = temporaryDirectory ?? getTemporaryDirectory;

  final AudioRecorder _recorder;
  final Future<Directory> Function() _temporaryDirectory;
  File? _clip;
  Future<void> _pending = Future<void>.value();

  Future<T> _serial<T>(Future<T> Function() action) {
    final result = _pending.then((_) => action());
    _pending = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  @override
  Future<bool> start() => _serial(() async {
    try {
      if (!await _recorder.hasPermission()) return false;
      final dir = await _temporaryDirectory();
      _clip = File('${dir.path}/sela-voice.wav');
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: _clip!.path,
      );
      return true;
    } on Object {
      await _cancel();
      return false;
    }
  });

  @override
  Future<Uint8List?> stop() => _serial(() async {
    try {
      final path = await _recorder.stop();
      if (path == null) return null;
      final file = File(path);
      if (await file.length() > 2 * 1024 * 1024) return null;
      final bytes = await file.readAsBytes();
      if (bytes.length > 2 * 1024 * 1024) return null;
      return bytes.isEmpty ? null : bytes;
    } on Object {
      return null;
    } finally {
      await _deleteClip();
    }
  });

  @override
  Future<void> cancel() => _serial(_cancel);

  Future<void> _cancel() async {
    try {
      await _recorder.cancel();
    } on Object {
      // Nothing was being recorded.
    } finally {
      await _deleteClip();
    }
  }

  Future<void> _deleteClip() async {
    final file = _clip;
    _clip = null;
    try {
      if (file != null && await file.exists()) await file.delete();
    } on Object {
      // The platform may already have deleted the cancelled recording.
    }
  }
}
