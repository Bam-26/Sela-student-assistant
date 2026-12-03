import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/data/services/local_notification_scheduler.dart';
import 'package:sela/domain/entities/planned_notification.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  final calls = <String>[];
  var allowed = false;
  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    calls.clear();
    allowed = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call.method);
          switch (call.method) {
            case 'initialize':
              return true;
            case 'areNotificationsEnabled':
              return allowed;
            case 'requestNotificationsPermission':
              allowed = true;
              return true;
            default:
              return null;
          }
        });
  });
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });
  final plan = [
    PlannedNotification(
      id: 1,
      at: DateTime(2030, 1, 1, 12),
      channel: NotificationChannel.tasks,
      title: 'Task',
      body: 'Test',
      payload: NotificationPayload.today,
    ),
  ];
  test('permission request reaches the Android plugin', () async {
    final scheduler = LocalNotificationScheduler();
    expect(await scheduler.requestPermission(), isTrue);
    expect(calls, contains('requestNotificationsPermission'));
  });
  test('blocked permission clears pending alarms without scheduling', () async {
    await LocalNotificationScheduler().apply(plan);
    expect(calls, contains('cancelAllPendingNotifications'));
    expect(calls, isNot(contains('zonedSchedule')));
  });
  test('granted permission schedules and an empty plan cancels', () async {
    allowed = true;
    final scheduler = LocalNotificationScheduler();
    await scheduler.apply(plan);
    expect(calls, contains('zonedSchedule'));
    calls.clear();
    await scheduler.apply(const []);
    expect(calls, ['cancelAllPendingNotifications']);
  });
}
