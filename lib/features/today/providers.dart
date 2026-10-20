import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/engines/academic_week.dart';
import '../../domain/engines/free_slot_finder.dart';
import '../../domain/engines/recurrence_engine.dart';
import '../../domain/engines/timeline_builder.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/semester.dart';
import '../../domain/entities/time_types.dart';
import '../items/providers.dart';
import '../schedule/providers.dart';

/// Everything a day view needs: the ordered timeline plus header data.
class DayTimelineData {
  const DayTimelineData({
    required this.date,
    required this.entries,
    required this.items,
    required this.now,
    this.academicWeek,
  });

  final LocalDate date;
  final List<TimelineEntry> entries;

  /// All items (for "due soon" / "unscheduled" sections).
  final List<Item> items;
  final DateTime now;

  /// Teaching week of [date] in the active semester (null outside/breaks).
  final int? academicWeek;

  bool get isToday => LocalDate.fromDateTime(now) == date;

  /// Whether anything besides free slots is on the timeline.
  bool get hasScheduled =>
      entries.any((e) => e.kind != TimelineEntryKind.freeSlot);
}

/// Everything needed to compute any date's schedule (no "now"): items,
/// settings, the active semester and a [RecurrenceEngine] over it.
///
/// Immutable; a new one is built only when one of its inputs changes, so
/// [entriesOn] is cached per date and survives the minute tick.
class ScheduleSource {
  ScheduleSource({
    required this.items,
    required this.settings,
    required this.semester,
    required this.engine,
  });

  final List<Item> items;
  final AppSettings settings;
  final Semester? semester;
  final RecurrenceEngine engine;
  final Map<LocalDate, List<TimelineEntry>> _entries = {};

  /// Classes, events and scheduled tasks on [date] (cached, unmodifiable).
  List<TimelineEntry> entriesOn(LocalDate date) =>
      _entries[date] ??= List.unmodifiable(
        scheduledEntries(
          date: date,
          occurrences: engine.occurrencesOn(date),
          items: items,
        ),
      );

  /// The busy ranges on [date] (see [busyRanges]).
  List<MinuteRange> busyOn(LocalDate date) => [
    for (final e in entriesOn(date))
      if (e.isBusy) e.range,
  ];

  /// Teaching week of [date] (null outside the semester / in breaks).
  int? academicWeekOf(LocalDate date) {
    final sem = semester;
    return sem == null ? null : academicWeek(date, sem);
  }
}

/// Combines items, the schedule and settings; loading until all are loaded.
/// Used by the day timeline and the Calendar views.
final scheduleSourceProvider = Provider<AsyncValue<ScheduleSource>>((ref) {
  final items = ref.watch(itemsProvider);
  final semester = ref.watch(activeSemesterProvider);
  final courses = ref.watch(coursesProvider);
  final sessions = ref.watch(activeSessionsProvider);
  final exceptions = ref.watch(exceptionsProvider);
  final settings = ref.watch(settingsProvider);

  final all = <AsyncValue<Object?>>[
    items,
    semester,
    courses,
    sessions,
    exceptions,
    settings,
  ];
  for (final v in all) {
    if (v.hasError && !v.hasValue) {
      return AsyncValue.error(v.error!, v.stackTrace!);
    }
  }
  if (all.any((v) => !v.hasValue)) return const AsyncValue.loading();

  final sem = semester.requireValue;
  return AsyncData(
    ScheduleSource(
      items: items.requireValue,
      settings: settings.requireValue,
      semester: sem,
      engine: RecurrenceEngine(
        semester: sem,
        courses: courses.requireValue,
        sessions: sessions.requireValue,
        exceptions: exceptions.requireValue,
      ),
    ),
  );
});

/// Retry after a load error: re-subscribes every stream behind
/// [scheduleSourceProvider].
void retryScheduleSource(WidgetRef ref) {
  ref
    ..invalidate(itemsProvider)
    ..invalidate(activeSemesterProvider)
    ..invalidate(coursesProvider)
    ..invalidate(activeSessionsProvider)
    ..invalidate(exceptionsProvider)
    ..invalidate(settingsProvider);
}

/// The timeline of any [LocalDate] (Today, Calendar's Day page). Recomputes
/// when items, the schedule or settings change. Only today's timeline also
/// follows the minute tick (now-line, free slots trimmed at now); other
/// dates recompute when the day changes, since "now" can't affect them
/// until then.
final dayTimelineProvider =
    Provider.family<AsyncValue<DayTimelineData>, LocalDate>((ref, date) {
      final today = ref.watch(todayProvider);
      final now = date == today
          ? ref.watch(nowProvider)
          : ref.read(nowProvider);
      return ref.watch(scheduleSourceProvider).whenData((source) {
        final s = source.settings;
        return DayTimelineData(
          date: date,
          now: now,
          items: source.items,
          academicWeek: source.academicWeekOf(date),
          entries: timelineWithFreeSlots(
            date: date,
            entries: source.entriesOn(date),
            windowStart: s.activeStartMinutes,
            windowEnd: s.activeEndMinutes,
            now: now,
          ),
        );
      });
    });
