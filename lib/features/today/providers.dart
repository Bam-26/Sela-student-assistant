import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/engines/academic_week.dart';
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
class ScheduleSource {
  const ScheduleSource({
    required this.items,
    required this.settings,
    required this.semester,
    required this.engine,
  });

  final List<Item> items;
  final AppSettings settings;
  final Semester? semester;
  final RecurrenceEngine engine;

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
/// when items, the schedule or settings change, and every minute.
final dayTimelineProvider =
    Provider.family<AsyncValue<DayTimelineData>, LocalDate>((ref, date) {
      final now = ref.watch(nowProvider);
      return ref.watch(scheduleSourceProvider).whenData((source) {
        final s = source.settings;
        return DayTimelineData(
          date: date,
          now: now,
          items: source.items,
          academicWeek: source.academicWeekOf(date),
          entries: buildTimeline(
            date: date,
            occurrences: source.engine.occurrencesOn(date),
            items: source.items,
            windowStart: s.activeStartMinutes,
            windowEnd: s.activeEndMinutes,
            now: now,
          ),
        );
      });
    });
