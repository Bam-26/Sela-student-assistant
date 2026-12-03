import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/engines/event_deletion.dart';
import '../../domain/engines/free_slot_finder.dart';
import '../../domain/engines/occurrence_changes.dart';
import '../../domain/engines/recurrence_engine.dart';
import '../../domain/engines/rule_extractor.dart';
import '../../domain/engines/task_changes.dart';
import '../../domain/engines/timeline_builder.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/class_session.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/item_change.dart';
import '../../domain/entities/time_types.dart';
import '../../domain/entities/work_session.dart';
import '../../domain/parsing/local_parser.dart';
import '../../domain/parsing/parse_outcome.dart';
import '../../domain/parsing/parse_result.dart';
import '../../domain/parsing/smart_parse.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/repositories/item_repository.dart';
import '../../domain/repositories/rules_repository.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../../domain/services/ai_service.dart';
import '../items/work_session_actions.dart';

/// Text waiting to be placed in the input bar (e.g. a tapped example).
final inputPrefillProvider = NotifierProvider<InputPrefill, String?>(
  InputPrefill.new,
);

class InputPrefill extends Notifier<String?> {
  @override
  String? build() => null;

  void request(String text) => state = text;

  void clear() => state = null;
}

final smartInputProvider = Provider<SmartInput>(
  (ref) => SmartInput(
    ref,
    items: ref.watch(itemRepositoryProvider),
    expenses: ref.watch(expenseRepositoryProvider),
    schedule: ref.watch(scheduleRepositoryProvider),
    rules: ref.watch(rulesRepositoryProvider),
    ai: ref.watch(aiServiceProvider),
    newId: ref.watch(idGeneratorProvider),
  ),
);

/// Parses smart-input text and saves the result to the right repository
/// (items, expenses, or class exceptions).
class SmartInput {
  SmartInput(
    this._ref, {
    required this.items,
    required this.expenses,
    required this.schedule,
    required this.rules,
    required this.ai,
    required this.newId,
  });

  final Ref _ref;
  final ItemRepository items;
  final ExpenseRepository expenses;
  final ScheduleRepository schedule;
  final RulesRepository rules;
  final AiService ai;
  final String Function() newId;

  AppSettings get _settings =>
      _ref.read(settingsProvider).value ?? const AppSettings();

  /// Whole milliseconds, as stored, so a saved value still equals the
  /// stored one and Undo's compare-and-swap can match it.
  DateTime get _now => DateTime.fromMillisecondsSinceEpoch(
    _ref.read(clockProvider).now().millisecondsSinceEpoch,
  );

  /// Whether a low-confidence parse will be sent to the AI.
  bool get aiUsable => ai.isAvailable && _settings.aiEnabled;

  Future<LocalParser> _parser() async => LocalParser(
    clock: _ref.read(clockProvider),
    courses: await schedule.getCourses(),
    settings: _settings,
  );

  /// "My Rules" lines Sela did not understand (AI context, SPEC F8).
  Future<List<String>> _unrecognizedRules() async {
    final doc = await rules.load();
    return doc == null ? const [] : extractRules(doc.markdown).unrecognized;
  }

  /// Offline parse only (live preview while typing).
  Future<ParseResult> parseLocal(String text) async =>
      await _changeCommand(text) ?? (await _parser()).parse(text);

  Future<ParseResult?> _changeCommand(String text) async {
    // "note: ubah format laporan" is a note, not a change to a task.
    if (LocalParser.isNoteOrWishEntry(text)) return null;
    text = text.replaceAll(
      RegExp(r'\bdi\s*mundur(?:in|kan)?\b', caseSensitive: false),
      'diundur',
    );
    final work = await _workCommand(text);
    if (work != null) return work;
    final cancellation = await _cancelCommand(text);
    if (cancellation != null) return cancellation;
    final cue = RegExp(
      r'\b(?:diundur|undur|dipindah|pindah|reschedule|postpone|diganti|ubah)\b',
      caseSensitive: false,
    ).firstMatch(text);
    if (cue == null) return null;
    final parser = await _parser();
    final before = parser.parse(
      text
          .substring(0, cue.start)
          .replaceFirst(
            RegExp(
              r'\b(?:deadline|due|tenggat)\s*[:=]?\s*$',
              caseSensitive: false,
            ),
            '',
          ),
    );
    final after = parser.parse(
      text
          .substring(cue.end)
          .replaceFirst(
            RegExp(r'^\s*(?:ke|jadi|to)\s+', caseSensitive: false),
            '',
          ),
    );
    String name(String value) => value
        .toLowerCase()
        .replaceAll(RegExp(r'^(?:tugas|task|event|acara)\s+'), '')
        .trim();
    final candidates = (await items.getAll())
        .where(
          (i) =>
              (i.type == ItemType.task || i.type == ItemType.event) &&
              !i.done &&
              (name(i.title) == name(before.title) ||
                  (i.type == ItemType.task &&
                      name(
                            i.title.replaceFirst(
                              RegExp(
                                r'\s+(?:deadline|due|tenggat)$',
                                caseSensitive: false,
                              ),
                              '',
                            ),
                          ) ==
                          name(before.title))),
        )
        .toList();
    final isClass = RegExp(
      r'\b(?:kelas|class|kuliah|lecture)\b',
      caseSensitive: false,
    ).hasMatch(text.substring(0, cue.start));
    final target = !isClass && candidates.length == 1
        ? candidates.single
        : null;
    final explicitDate = after.matchedSpans.any((s) => s.kind == SpanKind.date);
    if (after.start == null && after.venue == null && !explicitDate) {
      return ParseResult(
        type: ParseType.task,
        title: before.title,
        changeExisting: true,
        confidence: .8,
      );
    }
    return ParseResult(
      type: isClass
          ? ParseType.classExtra
          : target?.type == ItemType.event
          ? ParseType.event
          : ParseType.task,
      title: target?.title ?? before.title,
      courseId: isClass ? before.courseId : null,
      date: explicitDate
          ? after.date
          : before.date ??
                (target == null
                    ? after.date
                    : LocalDate.fromDateTime(
                        target.dueAt ??
                            target.startAt ??
                            _ref.read(clockProvider).now(),
                      )),
      start: after.start,
      end: after.end,
      venue: after.venue,
      confidence: .8,
      changeExisting: true,
      changeTarget: target,
      ambiguousTaskTime:
          target?.type == ItemType.task &&
          target!.sessions.isNotEmpty &&
          after.start != null &&
          !RegExp(
            r'\b(?:deadline|due|tenggat)\b',
            caseSensitive: false,
          ).hasMatch(text),
      changeDate: before.date,
    );
  }

  Future<ParseResult?> _workCommand(String text) async {
    if (RegExp(
      r'^\s*(?:note|catat|catatan|wishlist)\b',
      caseSensitive: false,
    ).hasMatch(text)) {
      return null;
    }
    final cue = RegExp(
      r'\b(?:kerjakan|kerjain|mengerjakan|work on)\s+',
      caseSensitive: false,
    ).firstMatch(text);
    if (cue == null) return null;
    final duration = RegExp(
      r'\b(?:selama|for)\s+(\d+(?:[.,]\d+)?)\s*(jam|hours?|h|menit|minutes?|mins?)\b',
      caseSensitive: false,
    ).firstMatch(text);
    final raw = duration == null
        ? text
        : text.replaceRange(duration.start, duration.end, '');
    final workCue = RegExp(
      r'\b(?:kerjakan|kerjain|mengerjakan|work on)\s+',
      caseSensitive: false,
    ).firstMatch(raw)!;
    final parser = await _parser();
    final parsed = parser.parse(raw.substring(workCue.end));
    String name(String v) =>
        v.toLowerCase().replaceFirst(RegExp(r'^(?:tugas|task)\s+'), '').trim();
    final matches = (await items.getAll())
        .where(
          (i) =>
              i.type == ItemType.task &&
              !i.done &&
              name(i.title) == name(parsed.title),
        )
        .toList();
    final task = matches.length == 1 ? matches.single : null;
    final day =
        parsed.date ??
        parser.parse(raw.substring(0, workCue.start)).date ??
        LocalDate.fromDateTime(_ref.read(clockProvider).now());
    final amount = duration == null
        ? null
        : double.tryParse(duration.group(1)!.replaceAll(',', '.'));
    final length = amount == null
        ? null
        : (amount *
                  (RegExp(
                        r'^(?:jam|h|hour)',
                        caseSensitive: false,
                      ).hasMatch(duration!.group(2)!)
                      ? 60
                      : 1))
              .round();
    int? start = parsed.start;
    if (start == null && length != null && length > 0 && length <= 1440) {
      final snap = await schedule.snapshot();
      final engine = RecurrenceEngine(
        semester: snap.semesters.where((s) => s.isActive).firstOrNull,
        courses: snap.courses,
        sessions: snap.sessions,
        exceptions: snap.exceptions,
      );
      final slots = findFreeSlots(
        date: day,
        windowStart: _settings.activeStartMinutes,
        windowEnd: _settings.activeWindowEnd,
        now: _ref.read(clockProvider).now(),
        busy: busyRanges(
          date: day,
          occurrences: engine.occurrencesOn(day),
          items: await items.getAll(),
        ),
      );
      start = slots.where((s) => s.end - s.start >= length).firstOrNull?.start;
    }
    return ParseResult(
      type: ParseType.task,
      title: task?.title ?? parsed.title,
      date: day,
      start: start,
      end: start == null || length == null || length <= 0 || length > 1440
          ? null
          : start + length,
      changeExisting: true,
      scheduleWork: true,
      changeTarget: task,
      confidence: .8,
    );
  }

  Future<ParseResult?> _cancelCommand(String text) async {
    final cue = RegExp(
      r'\b(?:(?:di\s*)?cancel(?:led|ed)?|dibatalkan|dibatalin|batalkan|batal)\b',
      caseSensitive: false,
    );
    if (!cue.hasMatch(text) ||
        RegExp(
          r'^\s*(?:note|catat|catatan|wishlist)\b',
          caseSensitive: false,
        ).hasMatch(text)) {
      return null;
    }
    final parser = await _parser();
    if (RegExp(
          r'\b(?:kelas|class|kuliah|lecture)\b',
          caseSensitive: false,
        ).hasMatch(text) ||
        parser.parse(text).type == ParseType.classCancel) {
      return null;
    }
    final reference = text
        .replaceAll(cue, ' ')
        .replaceAll(RegExp(r'\bdi\s+hari\b', caseSensitive: false), ' ');
    final parsed = parser.parse(reference);
    String name(String value) => value
        .toLowerCase()
        .replaceAll(RegExp(r'^(?:tugas|task|event|acara)\s+'), '')
        .replaceAll(RegExp(r'(?:\s+(?:di|pada|hari|on|for|the))+$'), '')
        .trim();
    final matches = (await items.getAll()).where((item) {
      if ((item.type != ItemType.task && item.type != ItemType.event) ||
          item.done ||
          name(item.title) != name(parsed.title)) {
        return false;
      }
      final start = item.type == ItemType.task
          ? item.dueAt ?? item.startAt
          : item.startAt;
      final date = parsed.date;
      if (date == null) return item.repeat == null;
      if (start == null) return false;
      final first = LocalDate.fromDateTime(start);
      if (item.type == ItemType.event && item.repeat != null) {
        return !date.isBefore(first) &&
            item.repeat!.onOrAfter(date) == date &&
            (parsed.start == null ||
                parsed.start == MinutesOfDay.fromDateTime(start));
      }
      return first == date &&
          (parsed.start == null ||
              parsed.start == MinutesOfDay.fromDateTime(start));
    }).toList();
    final target = matches.length == 1 ? matches.single : null;
    final at = target?.dueAt ?? target?.startAt;
    return ParseResult(
      type:
          target?.type == ItemType.task ||
              RegExp(
                r'\b(?:tugas|task)\b',
                caseSensitive: false,
              ).hasMatch(reference)
          ? ParseType.task
          : ParseType.event,
      title: target?.title ?? name(parsed.title),
      date: parsed.date ?? (at == null ? null : LocalDate.fromDateTime(at)),
      start:
          parsed.start ?? (at == null ? null : MinutesOfDay.fromDateTime(at)),
      confidence: .8,
      changeExisting: true,
      cancelExisting: true,
      changeTarget: target,
      changeDate: parsed.date,
    );
  }

  /// The full pipeline: local first, AI when unsure. When nothing
  /// understood it, the result is a plain task.
  Future<ParseResult> parse(String text) async {
    final command = await _changeCommand(text);
    if (command != null) return command;
    final result = await smartParse(
      text,
      local: await _parser(),
      ai: ai,
      aiEnabled: _settings.aiEnabled,
      userRules: await _unrecognizedRules(),
    );
    return isNotUnderstood(result) && result.type != ParseType.task
        ? result.copyWith(type: ParseType.task)
        : result;
  }

  /// Saves [result]; returns what was saved, or a [ProblemOutcome] (and
  /// saves nothing) when something is missing.
  Future<ParseOutcome> save(ParseResult parsed) async {
    if (parsed.changeExisting) return _saveChange(parsed);
    // Money without a currency (type switched in the preview) is in the
    // settings currency.
    final result = parsed.type.isMoney && parsed.currency == null
        ? parsed.copyWith(currency: parsed.priceCurrency ?? _settings.currency)
        : parsed;
    final now = _now;
    final needsSchedule =
        result.type == ParseType.classCancel ||
        result.type == ParseType.classExtra;
    RecurrenceEngine? engine;
    var sessions = const <ClassSession>[];
    if (needsSchedule) {
      final semester = await schedule.getActiveSemester();
      sessions = semester == null
          ? await schedule.getSessions()
          : await schedule.getSessions(semesterId: semester.id);
      engine = RecurrenceEngine(
        semester: semester,
        courses: await schedule.getCourses(),
        sessions: sessions,
        exceptions: await schedule.getExceptions(),
      );
    }
    final outcome = outcomeOf(
      result,
      now: now,
      id: newId(),
      sessions: sessions,
      occurrencesOn: engine?.occurrencesOn,
      defaultCurrency: _settings.currency,
    );
    switch (outcome) {
      case ItemOutcome(:final item):
        await items.save(item);
      case ExpenseOutcome(:final expense):
        await expenses.save(expense);
      case ClassChangeOutcome(:final exception):
        await schedule.saveException(exception);
      case ProblemOutcome():
      case ItemCancellationOutcome():
        break;
    }
    return outcome;
  }

  Future<ParseOutcome> _saveChange(ParseResult r) async {
    final now = _now;
    final today = LocalDate.fromDateTime(now);
    if (r.ambiguousTaskTime) {
      return const ProblemOutcome(ParseProblem.needsTaskTimePurpose);
    }
    if (r.scheduleWork) {
      if (r.changeTarget == null ||
          r.title != r.changeTarget!.title ||
          r.type != ParseType.task) {
        return const ProblemOutcome(ParseProblem.needsChangeTarget);
      }
      if (r.date == null ||
          r.start == null ||
          r.end == null ||
          r.end! <= r.start!) {
        return const ProblemOutcome(ParseProblem.needsTime);
      }
      try {
        return ItemOutcome(
          await _ref
              .read(workSessionActionsProvider)
              .save(
                r.changeTarget!,
                WorkSession(
                  id: newId(),
                  startAt: r.date!.toDateTime(r.start!),
                  endAt: r.date!.toDateTime(r.end!),
                ),
              ),
          previous: r.changeTarget,
        );
      } on WorkSessionWarning catch (warning) {
        return ProblemOutcome(
          warning.conflict
              ? ParseProblem.workConflict
              : ParseProblem.workAfterDeadline,
        );
      } on Object {
        return const ProblemOutcome(ParseProblem.needsChangeTarget);
      }
    }
    if (r.type == ParseType.classExtra) {
      if (r.courseId == null) {
        return const ProblemOutcome(ParseProblem.needsChangeTarget);
      }
      final semester = await schedule.getActiveSemester();
      final engine = RecurrenceEngine(
        semester: semester,
        courses: await schedule.getCourses(),
        sessions: await schedule.getSessions(semesterId: semester?.id),
        exceptions: await schedule.getExceptions(),
      );
      final matches = engine
          .occurrencesOn(r.changeDate ?? r.date ?? today)
          .where(
            (o) =>
                o.course.id == r.courseId &&
                o.session != null &&
                o.status != OccurrenceStatus.movedAway &&
                o.status != OccurrenceStatus.cancelled,
          )
          .toList();
      if (matches.length != 1) {
        return const ProblemOutcome(ParseProblem.needsChangeTarget);
      }
      final o = matches.single;
      final start = r.start ?? o.startMinutes;
      final end = r.end ?? start + o.endMinutes - o.startMinutes;
      if (end > 1440) return const ProblemOutcome(ParseProblem.needsTime);
      final change = moveOccurrence(
        o,
        o.exception?.id ?? newId(),
        newDate: r.date ?? o.date,
        newStartMinutes: start,
        newEndMinutes: end,
        newVenue: r.venue,
      ).copyWith(date: o.exception?.date ?? o.date);
      await schedule.saveException(change);
      return ClassChangeOutcome(change, previous: o.exception);
    }
    final old = r.changeTarget;
    if (old != null &&
        ((old.type == ItemType.task && r.type != ParseType.task) ||
            (old.type == ItemType.event && r.type != ParseType.event) ||
            r.title != old.title)) {
      return const ProblemOutcome(ParseProblem.needsChangeTarget);
    }
    if (r.cancelExisting) {
      if (old == null) {
        return const ProblemOutcome(ParseProblem.needsChangeTarget);
      }
      final date = r.date;
      final at = old.type == ItemType.task
          ? old.dueAt ?? old.startAt
          : old.startAt;
      if (r.start != null &&
          (at == null || r.start != MinutesOfDay.fromDateTime(at))) {
        return const ProblemOutcome(ParseProblem.needsChangeTarget);
      }
      if (date != null &&
          (at == null ||
              (old.type == ItemType.event && old.repeat != null
                  ? date.isBefore(LocalDate.fromDateTime(at)) ||
                        old.repeat!.onOrAfter(date) != date
                  : LocalDate.fromDateTime(at) != date))) {
        return const ProblemOutcome(ParseProblem.needsChangeTarget);
      }
      if (old.repeat != null && date == null) {
        return const ProblemOutcome(ParseProblem.needsChangeTarget);
      }
      final change = old.type == ItemType.event && old.repeat != null
          ? eventDeletionChange(
              old,
              date!,
              now,
              onlyOccurrence: true,
              followingId: newId(),
            )
          : deletionChange(old, now, onlyOccurrence: old.repeat != null);
      if (!await items.apply(change)) {
        return const ProblemOutcome(ParseProblem.needsChangeTarget);
      }
      return ItemCancellationOutcome(change);
    }
    if (old == null || (r.date == null && r.start == null && r.venue == null)) {
      return const ProblemOutcome(ParseProblem.needsChangeTarget);
    }
    final date =
        r.date ?? LocalDate.fromDateTime(old.dueAt ?? old.startAt ?? now);
    final at = date.toDateTime(
      r.start ?? MinutesOfDay.fromDateTime(old.dueAt ?? old.startAt ?? now),
    );
    final updated = old.type == ItemType.task
        ? old.copyWith(
            dueAt: at,
            location: r.venue ?? old.location,
            updatedAt: now,
          )
        : old.copyWith(
            startAt: at,
            endAt: r.end != null
                ? date.toDateTime(r.end!)
                : old.endAt == null
                ? null
                : at.add(old.endAt!.difference(old.startAt!)),
            location: r.venue ?? old.location,
            updatedAt: now,
          );
    if (!await items.apply(ItemChange(before: [old], after: [updated]))) {
      return const ProblemOutcome(ParseProblem.needsChangeTarget);
    }
    return ItemOutcome(updated, previous: old);
  }
}
