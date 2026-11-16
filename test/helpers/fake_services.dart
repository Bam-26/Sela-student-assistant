import 'dart:async';

import 'package:sela/domain/entities/planned_notification.dart';
import 'package:sela/domain/parsing/parse_context.dart';
import 'package:sela/domain/parsing/parse_result.dart';
import 'package:sela/domain/services/ai_key_store.dart';
import 'package:sela/domain/services/ai_service.dart';
import 'package:sela/domain/services/backup_file_service.dart';
import 'package:sela/domain/services/notification_scheduler.dart';
import 'package:sela/domain/services/timetable_file_picker.dart';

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
  Future<void> delete(String slot) async => keys.remove(slot);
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
  FakeNotificationScheduler({this.granted = false, this.launch});

  bool granted;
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
    granted = true;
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
