import '../entities/app_settings.dart';
import '../entities/item.dart';
import '../entities/planned_notification.dart';
import '../entities/time_types.dart';
import 'briefing_composer.dart';
import 'event_recurrence.dart';

/// How many days (today included) the notification plan covers.
const planDays = 7;

/// Plans every local notification for [days] days from [now] (SPEC F9):
/// - a morning briefing at `settings.morningBriefingMinutes` each day;
/// - a tomorrow summary at `settings.tomorrowSummaryMinutes` each day
///   (tapping it opens "Close the day");
/// - a reminder `settings.classReminderMinutes` before each class that
///   happens (cancelled / moved-away skipped, moved and replacement classes
///   at their new time and room); 0 = no class reminders;
/// - a reminder at each unfinished scheduled task's start, and before each
///   event (same lead time as classes).
///
/// Anything at or before [now] is skipped. Ids are stable for the same
/// thing at the same time, so re-planning gives the same ids. Sorted by time.
List<PlannedNotification> planNotifications({
  required DateTime now,
  required AppSettings settings,
  required BriefingComposer composer,
  int days = planDays,
}) {
  if (!settings.notificationsEnabled) return const [];
  final today = LocalDate.fromDateTime(now);
  final end = today.addDays(days).toDateTime();
  final lead = settings.classReminderMinutes;
  final plan = <PlannedNotification>[];

  void add(
    String key,
    DateTime at,
    NotificationChannel channel,
    Briefing text, [
    String payload = NotificationPayload.today,
  ]) {
    if (!at.isAfter(now) || !at.isBefore(end)) return;
    plan.add(
      PlannedNotification(
        id: stableNotificationId(key),
        at: at,
        channel: channel,
        title: text.title,
        body: text.body,
        payload: payload,
      ),
    );
  }

  for (var i = 0; i < days; i++) {
    final date = today.addDays(i);
    final day = date.toIso();
    final morningAt = date.toDateTime(settings.morningBriefingMinutes);
    if (morningAt.isAfter(now)) {
      add(
        'morning:$day',
        morningAt,
        NotificationChannel.briefings,
        composer.morning(date),
      );
    }
    final summaryAt = date.toDateTime(settings.tomorrowSummaryMinutes);
    if (summaryAt.isAfter(now)) {
      add(
        'tomorrow:$day',
        summaryAt,
        NotificationChannel.briefings,
        composer.tomorrowSummary(date),
        NotificationPayload.closeDay,
      );
    }
    if (lead <= 0) continue;
    for (final o in composer.engine.occurrencesOn(date)) {
      if (!o.isBusy) continue;
      add(
        'class:${o.course.id}:$day:${o.startMinutes}',
        o.start.subtract(Duration(minutes: lead)),
        NotificationChannel.classes,
        composer.classReminder(o, lead),
      );
    }
  }

  for (final task in composer.items.where(
    (i) => i.type == ItemType.task && !i.done,
  )) {
    for (final session in task.sessions.where((s) => !s.done)) {
      add(
        'work:${task.id}:${session.id}',
        session.startAt,
        NotificationChannel.tasks,
        composer.itemReminder(
          task.copyWith(startAt: session.startAt, endAt: session.endAt),
        ),
      );
    }
  }
  for (final original in composer.items.where((i) => i.type != ItemType.task)) {
    for (final item in eventInstances(
      original,
      today,
      today.addDays(days + 1),
    )) {
      final start = item.startAt;
      if (start == null) continue;
      final at = switch (item.type) {
        ItemType.task when !item.done => start,
        ItemType.event => start.subtract(
          Duration(minutes: lead.clamp(0, 1440)),
        ),
        _ => null,
      };
      if (at == null) continue;
      add(
        'item:${item.id}:${start.millisecondsSinceEpoch}',
        at,
        NotificationChannel.tasks,
        composer.itemReminder(item),
      );
    }
  }

  plan.sort((a, b) {
    final byTime = a.at.compareTo(b.at);
    return byTime != 0 ? byTime : a.id.compareTo(b.id);
  });
  return plan;
}
