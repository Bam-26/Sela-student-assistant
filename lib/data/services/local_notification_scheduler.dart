import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/entities/planned_notification.dart';
import '../../domain/services/notification_scheduler.dart';

/// [NotificationScheduler] on flutter_local_notifications. Android channels
/// "Briefings", "Classes", "Tasks"; inexact scheduling only (no exact-alarm
/// permission). Initializes lazily on first use. Scheduling failures propagate
/// to the reminder coordinator, which reports them and permits a later retry.
class LocalNotificationScheduler implements NotificationScheduler {
  LocalNotificationScheduler([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  final _taps = StreamController<String>.broadcast();
  Future<bool>? _ready;

  static const _channels = {
    NotificationChannel.briefings: ('sela_briefings', 'Briefings'),
    NotificationChannel.classes: ('sela_classes', 'Classes'),
    NotificationChannel.tasks: ('sela_tasks', 'Tasks'),
  };

  Future<bool> _init() => _ready ??= _initialize();

  Future<bool> _initialize() async {
    try {
      tzdata.initializeTimeZones();
      try {
        final zone = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(zone.identifier));
      } on Object {
        // Instants stay correct (TZDateTime.from keeps the moment); only
        // the zone name is unknown.
        debugPrint('Time zone lookup failed, using UTC');
      }
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@drawable/ic_notification'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null) _taps.add(payload);
        },
      );
      final android = _android;
      if (android != null) {
        for (final (id, name) in _channels.values) {
          await android.createNotificationChannel(
            AndroidNotificationChannel(id, name),
          );
        }
      }
      return true;
    } on Object {
      debugPrint('Notifications unavailable');
      return false;
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> isPermissionGranted() async {
    if (!await _init()) return false;
    try {
      final android = _android;
      if (android != null) {
        return await android.areNotificationsEnabled() ?? false;
      }
      final ios = await _ios?.checkPermissions();
      return ios?.isEnabled ?? false;
    } on Object {
      debugPrint('Notification permission check failed');
      return false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    if (!await _init()) return false;
    try {
      final android = _android;
      if (android != null) {
        return await android.requestNotificationsPermission() ?? false;
      }
      return await _ios?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    } on Object {
      debugPrint('Notification permission request failed');
      return false;
    }
  }

  @override
  Future<void> apply(List<PlannedNotification> plan) async {
    if (!await _init()) return;
    try {
      await _plugin.cancelAllPendingNotifications();
      if (plan.isEmpty || !await isPermissionGranted()) return;
      for (final n in plan) {
        final (channelId, channelName) = _channels[n.channel]!;
        await _plugin.zonedSchedule(
          id: n.id,
          scheduledDate: tz.TZDateTime.from(n.at, tz.local),
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              channelId,
              channelName,
              icon: 'ic_notification',
              color: const Color(0xFF5B5BD6),
              styleInformation: BigTextStyleInformation(n.body),
            ),
            iOS: const DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: n.title,
          body: n.body,
          payload: n.payload,
        );
      }
    } on Object {
      debugPrint('Scheduling notifications failed');
      rethrow;
    }
  }

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<String?> launchPayload() async {
    if (!await _init()) return null;
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details == null || !details.didNotificationLaunchApp) return null;
      return details.notificationResponse?.payload;
    } on Object {
      debugPrint('Reading the launch notification failed');
      return null;
    }
  }
}
