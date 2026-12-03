import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/engines/recurrence_engine.dart';
import '../../domain/engines/timeline_builder.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/item_change.dart';
import '../../domain/entities/time_types.dart';
import '../../domain/entities/work_session.dart';

class WorkSessionWarning implements Exception {
  const WorkSessionWarning({
    required this.conflict,
    required this.afterDeadline,
  });
  final bool conflict, afterDeadline;
}

final workSessionActionsProvider = Provider((ref) => WorkSessionActions(ref));

/// Checks the latest timetable inside the same transaction as the task write.
class WorkSessionActions {
  WorkSessionActions(this.ref);
  final Ref ref;
  DateTime get _now => DateTime.fromMillisecondsSinceEpoch(
    ref.read(clockProvider).now().millisecondsSinceEpoch,
  );

  Future<Item> save(
    Item task,
    WorkSession session, {
    bool allowWarnings = false,
  }) async {
    if (task.type != ItemType.task ||
        task.done ||
        session.id.isEmpty ||
        !session.endAt.isAfter(session.startAt) ||
        session.endAt.difference(session.startAt).inMinutes > 1440) {
      throw const FormatException('Invalid work session');
    }
    late Item result;
    await ref.read(transactionRunnerProvider)(() async {
      final repo = ref.read(itemRepositoryProvider);
      if (await repo.getById(task.id) != task) throw StateError('Task changed');
      if (!allowWarnings && !session.done) await checkSession(task, session);
      result = task.normalizeSchedule().copyWith(
        workSessions: [
          for (final s in task.sessions)
            if (s.id != session.id) s,
          session,
        ],
        updatedAt: _now,
      );
      if (!await repo.apply(ItemChange(before: [task], after: [result]))) {
        throw StateError('Task changed');
      }
    });
    return result;
  }

  Future<void> checkDraft(Item task, Item? old, bool allowWarnings) async {
    if (task.type != ItemType.task) return;
    final ids = <String>{};
    for (final session in task.sessions) {
      if (!ids.add(session.id) ||
          !session.endAt.isAfter(session.startAt) ||
          session.endAt.difference(session.startAt).inMinutes > 1440) {
        throw const FormatException('Invalid work session');
      }
      final previous = old?.sessions
          .where((s) => s.id == session.id)
          .firstOrNull;
      if (!allowWarnings &&
          !session.done &&
          (previous == null ||
              previous.startAt != session.startAt ||
              previous.endAt != session.endAt)) {
        await checkSession(task, session);
      }
    }
  }

  Future<void> checkSession(Item task, WorkSession session) async {
    final all = await ref.read(itemRepositoryProvider).getAll();
    final snapshot = await ref.read(scheduleRepositoryProvider).snapshot();
    final engine = RecurrenceEngine(
      semester: snapshot.semesters.where((s) => s.isActive).firstOrNull,
      courses: snapshot.courses,
      sessions: snapshot.sessions,
      exceptions: snapshot.exceptions,
    );
    var conflict = false;
    final candidates = [
      for (final i in all)
        if (i.id != task.id) i,
      task.normalizeSchedule().copyWith(
        workSessions: task.sessions.where((s) => s.id != session.id).toList(),
      ),
    ];
    for (
      var d = LocalDate.fromDateTime(session.startAt);
      d.toDateTime().isBefore(session.endAt);
      d = d.addDays(1)
    ) {
      for (final e in scheduledEntries(
        date: d,
        occurrences: engine.occurrencesOn(d),
        items: candidates,
      )) {
        if (e.isBusy &&
            d.toDateTime(e.startMinutes).isBefore(session.endAt) &&
            d.toDateTime(e.endMinutes).isAfter(session.startAt)) {
          conflict = true;
        }
      }
    }
    final late = task.dueAt != null && session.endAt.isAfter(task.dueAt!);
    if (conflict || late) {
      throw WorkSessionWarning(conflict: conflict, afterDeadline: late);
    }
  }

  Future<Item> remove(Item task, String sessionId) async {
    final result = task.normalizeSchedule().copyWith(
      workSessions: task.sessions.where((s) => s.id != sessionId).toList(),
      updatedAt: _now,
    );
    if (!await ref
        .read(itemRepositoryProvider)
        .apply(ItemChange(before: [task], after: [result]))) {
      throw StateError('Task changed');
    }
    return result;
  }
}
