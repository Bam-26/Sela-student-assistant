import 'dart:async';
import 'dart:typed_data';

import 'package:sela/domain/entities/planned_notification.dart';
import 'package:sela/domain/parsing/parse_context.dart';
import 'package:sela/domain/parsing/parse_result.dart';
import 'package:sela/domain/services/ai_key_store.dart';
import 'package:sela/domain/services/ai_service.dart';
import 'package:sela/domain/services/audio_recorder.dart';
import 'package:sela/domain/services/backup_file_service.dart';
import 'package:sela/domain/services/notification_scheduler.dart';
import 'package:sela/domain/services/timetable_file_picker.dart';
import 'package:sela/domain/services/voice_input.dart';

/// Returns [html] instead of opening the platform picker (null = cancel).
class FakeTimetableFilePicker implements TimetableFilePicker {
  FakeTimetableFilePicker(this.html);

  String? html;
  int calls = 0;

  @override
  Future<String?> pickHtml() async {
    calls++;
    return html;
  }
}

/// An [AiService] whose answer the test sets (or makes throw).
/// [AiKeyStore] in memory.
class FakeAiKeyStore implements AiKeyStore {
  final keys = <String, String>{};

  @override
  Future<String?> read(String slot) async => keys[slot];

  @override
  Future<bool> write(String slot, String key) async {
    final v = key.trim();
    v.isEmpty ? keys.remove(slot) : keys[slot] = v;
    return true;
  }

  @override
  Future<bool> delete(String slot) async {
    keys.remove(slot);
    return true;
  }

  @override
  Future<bool> clear() async {
    keys.clear();
    return true;
  }
}

/// A [VoiceInput] the test drives: call [say] and [finish].
class FakeVoiceInput implements VoiceInput {
  FakeVoiceInput({this.canStart = true});

  @override
  bool get stopsItself => true;

  bool canStart;
  String? localeId;
  int stops = 0;
  void Function(String text, bool isFinal)? _onText;
  void Function()? _onDone;

  bool get listening => _onDone != null;

  @override
  Future<bool> start({
    String? localeId,
    required void Function(String text, bool isFinal) onText,
    required void Function() onDone,
    void Function()? onFailed,
  }) async {
    if (!canStart) return false;
    this.localeId = localeId;
    _onText = onText;
    _onDone = onDone;
    return true;
  }

  void say(String text, {bool isFinal = false}) => _onText?.call(text, isFinal);

  void finish() {
    final done = _onDone;
    _onDone = null;
    done?.call();
  }

  @override
  Future<void> stop() async {
    stops++;
    finish();
  }

  @override
  Future<void> cancel() async {
    _onText = null;
    _onDone = null;
  }
}

/// An [AudioRecorderService] that "records" [clip].
class FakeAudioRecorder implements AudioRecorderService {
  FakeAudioRecorder({this.canStart = true});

  bool canStart;
  bool recording = false;
  Uint8List? clip = Uint8List.fromList([1, 2, 3, 4]);

  @override
  Future<bool> start() async => recording = canStart;

  @override
  Future<Uint8List?> stop() async {
    recording = false;
    return clip;
  }

  @override
  Future<void> cancel() async => recording = false;
}

class FakeAiService implements AiService {
  FakeAiService({this.result, this.error, this.available = true});

  ParseResult? result;
  Object? error;
  bool available;
  final calls = <String>[];
  final contexts = <ParseContext>[];

  @override
  bool get isAvailable => available;

  @override
  Future<ParseResult?> parse(String text, ParseContext ctx) async {
    calls.add(text);
    contexts.add(ctx);
    if (error case final e?) throw e;
    return result;
  }
}

/// Records applied plans and lets tests "tap" notifications.
class FakeNotificationScheduler implements NotificationScheduler {
  FakeNotificationScheduler({
    this.granted = false,
    this.launch,
    this.grantOnRequest = true,
  });

  bool granted;
  final bool grantOnRequest;
  String? launch;
  int permissionRequests = 0;
  final plans = <List<PlannedNotification>>[];
  final _taps = StreamController<String>.broadcast();

  /// The last applied plan (empty before the first).
  List<PlannedNotification> get current =>
      plans.isEmpty ? const [] : plans.last;

  void tap(String payload) => _taps.add(payload);

  @override
  Future<bool> isPermissionGranted() async => granted;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    granted = grantOnRequest;
    return granted;
  }

  @override
  Future<void> apply(List<PlannedNotification> plan) async =>
      plans.add(List.of(plan));

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<String?> launchPayload() async => launch;
}

/// Records shared backups and returns [picked] when asked to pick one.
class FakeBackupFileService implements BackupFileService {
  FakeBackupFileService({this.picked});

  String? picked;
  final shared = <(String fileName, String json)>[];

  @override
  Future<void> share(String json, String fileName) async =>
      shared.add((fileName, json));

  @override
  Future<String?> pickJson() async => picked;
}
