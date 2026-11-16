import '../../domain/engines/class_occurrence.dart';
import '../../domain/engines/timeline_builder.dart';

/// How many classes on this timeline differ from the regular schedule. A
/// class moved within the same day has two entries but counts once.
int dayChangeCount(Iterable<TimelineEntry> entries) {
  var count = 0;
  for (final e in entries) {
    final o = e.occurrence;
    if (o == null || o.status == OccurrenceStatus.normal) continue;
    final movedWithinDay =
        o.status == OccurrenceStatus.movedHere && o.originalDate == o.date;
    if (!movedWithinDay) count++;
  }
  return count;
}

/// The index of the class to go to next: the first one still ahead or
/// running at [nowMinutes] that hasn't been cancelled or moved away. Null
/// when there is none.
int? nextClassIndex(List<TimelineEntry> entries, int nowMinutes) {
  for (var i = 0; i < entries.length; i++) {
    final e = entries[i];
    final o = e.occurrence;
    if (o == null || e.endMinutes <= nowMinutes) continue;
    if (o.status == OccurrenceStatus.cancelled ||
        o.status == OccurrenceStatus.movedAway) {
      continue;
    }
    return i;
  }
  return null;
}
