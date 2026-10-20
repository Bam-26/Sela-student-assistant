import 'package:equatable/equatable.dart';

/// Android notification channels (also used to group on iOS).
enum NotificationChannel { briefings, classes, tasks }

/// What a notification tap opens. Stored as the notification payload.
abstract final class NotificationPayload {
  /// The Today tab.
  static const today = 'today';

  /// Today + the "Close the day" sheet (evening summary).
  static const closeDay = 'closeDay';
}

/// One local notification the app wants delivered at [at].
class PlannedNotification extends Equatable {
  const PlannedNotification({
    required this.id,
    required this.at,
    required this.channel,
    required this.title,
    required this.body,
    required this.payload,
  });

  /// Stable across runs for the same thing (see [stableNotificationId]).
  final int id;

  /// Local time to show it (inexact on Android).
  final DateTime at;
  final NotificationChannel channel;
  final String title;
  final String body;

  /// One of [NotificationPayload].
  final String payload;

  @override
  List<Object?> get props => [id, at, channel, title, body, payload];

  @override
  String toString() => 'PlannedNotification($id $at ${channel.name} "$title")';
}

/// A positive 31-bit id from [key] (FNV-1a), stable across runs and
/// platforms — unlike `String.hashCode`. Android ids are 32-bit ints.
int stableNotificationId(String key) {
  var hash = 0x811c9dc5;
  for (final unit in key.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash & 0x7fffffff;
}
