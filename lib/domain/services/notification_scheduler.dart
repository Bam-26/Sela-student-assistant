import '../entities/planned_notification.dart';

/// Shows local notifications (SPEC F9). The real implementation wraps
/// flutter_local_notifications; tests use a fake. Implementations never
/// throw: platform failures are logged and ignored.
abstract interface class NotificationScheduler {
  /// Whether the user allows notifications (Android 13+ runtime permission).
  Future<bool> isPermissionGranted();

  /// Asks for the permission when needed; returns whether it is granted.
  Future<bool> requestPermission();

  /// Replaces everything scheduled with [plan] (cancel all, schedule all).
  Future<void> apply(List<PlannedNotification> plan);

  /// Payloads of notifications tapped while the app runs.
  Stream<String> get taps;

  /// The payload of the notification that launched the app, if any.
  Future<String?> launchPayload();
}
