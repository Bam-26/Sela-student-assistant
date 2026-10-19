import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/engines/academic_week.dart';
import '../../domain/engines/recurrence_engine.dart';
import '../../domain/engines/timeline_builder.dart';
import '../../domain/entities/item.dart';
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

/// The timeline of any [LocalDate] (Today and, later, Calendar). Recomputes
/// when items, the schedule or settings change, and every minute.
final dayTimelineProvider =
    Provider.family<AsyncValue<DayTimelineData>, LocalDate>((ref, date) {
      final items = ref.watch(itemsProvider);
      final semester = ref.watch(activeSemesterProvider);
      final courses = ref.watch(coursesProvider);
      final sessions = ref.watch(activeSessionsProvider);
      final exceptions = ref.watch(exceptionsProvider);
      final settings = ref.watch(settingsProvider);
      final now = ref.watch(nowProvider);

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

      final s = settings.requireValue;
      final sem = semester.requireValue;
      final engine = RecurrenceEngine(
        semester: sem,
        courses: courses.requireValue,
        sessions: sessions.requireValue,
        exceptions: exceptions.requireValue,
      );
      final allItems = items.requireValue;
      return AsyncData(
        DayTimelineData(
          date: date,
          now: now,
          items: allItems,
          academicWeek: sem == null ? null : academicWeek(date, sem),
          entries: buildTimeline(
            date: date,
            occurrences: engine.occurrencesOn(date),
            items: allItems,
            windowStart: s.activeStartMinutes,
            windowEnd: s.activeEndMinutes,
            now: now,
          ),
        ),
      );
    });
