import '../../core/widgets/sela_mood.dart';
import '../../domain/engines/class_occurrence.dart';
import '../../domain/engines/close_day.dart';
import 'providers.dart';

/// The Today header's mood: surprised when a class today changed, cheerful
/// when today's tasks are all done, otherwise [timeMood].
SelaMood headerMood(DayTimelineData? day, SelaMood timeMood) {
  if (day == null) return timeMood;
  final changed = day.entries.any(
    (e) => switch (e.occurrence?.status) {
      OccurrenceStatus.cancelled ||
      OccurrenceStatus.movedAway ||
      OccurrenceStatus.movedHere ||
      OccurrenceStatus.venueChanged => true,
      _ => false,
    },
  );
  if (changed) return SelaMood.surprised;
  final tasks = closeDayTasks(day.items, day.date);
  if (tasks.isNotEmpty && unfinished(tasks).isEmpty) return SelaMood.cheerful;
  return timeMood;
}
