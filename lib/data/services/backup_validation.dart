import '../../domain/entities/app_settings.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/rules_doc.dart';
import '../../domain/entities/suggestion_feedback.dart';
import '../../domain/parsing/wish_link.dart';
import '../../domain/repositories/schedule_repository.dart';

const maxBackupBytes = 10 * 1024 * 1024;
const maxBackupRecords = 50000;

/// Validate untrusted backup values before the first database write.
void validateBackupData(
  AppSettings settings,
  List<Item> items,
  List<Expense> expenses,
  ScheduleSnapshot schedule, {
  RulesDoc? rules,
  List<SuggestionFeedback> feedback = const [],
}) {
  void require(bool ok) {
    if (!ok) throw const FormatException('Invalid backup values');
  }

  bool minutes(int n, {bool end = false}) => n >= 0 && n <= (end ? 1440 : 1439);
  void unique(Iterable<String> ids) {
    final seen = <String>{};
    for (final id in ids) {
      require(id.isNotEmpty && id.length <= 256 && seen.add(id));
    }
  }

  require(settings.studyDays.every((d) => d >= 1 && d <= 7));
  require(
    minutes(settings.activeStartMinutes) &&
        minutes(settings.activeEndMinutes, end: true) &&
        minutes(settings.morningBriefingMinutes) &&
        minutes(settings.tomorrowSummaryMinutes) &&
        settings.classReminderMinutes >= 0 &&
        settings.classReminderMinutes <= 1440,
  );
  require(
    settings.currency.isNotEmpty &&
        settings.currency.length <= 16 &&
        settings.name.length <= 4096,
  );
  unique(items.map((i) => i.id));
  unique(expenses.map((e) => e.id));
  unique(schedule.semesters.map((s) => s.id));
  unique(schedule.courses.map((c) => c.id));
  unique(schedule.sessions.map((s) => s.id));
  unique(schedule.exceptions.map((e) => e.id));
  unique(feedback.map((f) => f.id));
  require(
    rules == null ||
        (rules.markdown.length <= 100000 &&
            '\n'.allMatches(rules.markdown).length <= 2000),
  );
  for (final entry in feedback) {
    require(
      minutes(entry.slotStartMinutes) &&
          entry.date.year >= 1 &&
          entry.date.year <= 9999,
    );
  }
  final courses = schedule.courses.map((c) => c.id).toSet();
  final semesters = schedule.semesters.map((s) => s.id).toSet();
  final sessions = schedule.sessions.map((s) => s.id).toSet();
  require(schedule.semesters.where((s) => s.isActive).length <= 1);
  for (final item in items) {
    unique(item.workSessions.map((s) => s.id));
    require(item.workSessions.length <= 10000);
    require(item.workSessions.isEmpty || item.type == ItemType.task);
    for (final session in item.workSessions) {
      require(
        session.startAt.year >= 1 &&
            session.endAt.year <= 9999 &&
            session.endAt.isAfter(session.startAt) &&
            session.endAt.difference(session.startAt).inMinutes <= 1440,
      );
    }
    require(
      item.link == null ||
          (item.link!.length <= 4096 && normalizeWishLink(item.link) != null),
    );
    require(
      item.priceMinor == null ||
          (item.priceMinor! > 0 && item.priceMinor! <= 9007199254740991),
    );
    require(
      item.title.isNotEmpty &&
          item.title.length <= 4096 &&
          item.body.length <= 1024 * 1024 &&
          item.tags.length <= 100 &&
          item.tags.every((t) => t.length <= 100),
    );
    for (final date in [
      item.createdAt,
      item.updatedAt,
      item.startAt,
      item.endAt,
      item.dueAt,
      item.doneAt,
    ]) {
      require(date == null || (date.year >= 1 && date.year <= 9999));
    }
    require(
      item.endAt == null ||
          item.startAt == null ||
          !item.endAt!.isBefore(item.startAt!),
    );
    // Tasks repeat from their deadline, events from their start (SPEC
    // natural-language recurrence).
    require(
      item.repeat == null ||
          (item.repeat!.isValid &&
              ((item.type == ItemType.task && item.dueAt != null) ||
                  (item.type == ItemType.event && item.startAt != null))),
    );
    require(
      item.estimateMinutes == null ||
          (item.estimateMinutes! > 0 && item.estimateMinutes! <= 1440),
    );
  }
  for (final expense in expenses) {
    require(
      expense.amountMinor > 0 &&
          expense.amountMinor <= 9007199254740991 &&
          expense.currency.isNotEmpty &&
          expense.currency.length <= 16,
    );
  }
  for (final semester in schedule.semesters) {
    require(
      semester.weekCount >= 1 &&
          semester.weekCount <= 104 &&
          semester.breakWeeks.length <= 104 &&
          semester.breakWeeks.every((w) => w >= 1 && w <= 208) &&
          semester.week1Monday.weekday == 1,
    );
  }
  for (final course in schedule.courses) {
    require(course.code.length <= 256 && course.title.length <= 4096);
  }
  for (final session in schedule.sessions) {
    require(
      courses.contains(session.courseId) &&
          semesters.contains(session.semesterId) &&
          session.weekday >= 1 &&
          session.weekday <= 7 &&
          minutes(session.startMinutes) &&
          minutes(session.endMinutes, end: true) &&
          session.endMinutes > session.startMinutes &&
          session.weekStart >= 1 &&
          session.weekEnd >= session.weekStart &&
          session.weekEnd <= 104,
    );
  }
  for (final exception in schedule.exceptions) {
    require(
      courses.contains(exception.courseId) &&
          (exception.sessionId == null ||
              sessions.contains(exception.sessionId)) &&
          (exception.newStartMinutes == null ||
              minutes(exception.newStartMinutes!)) &&
          (exception.newEndMinutes == null ||
              minutes(exception.newEndMinutes!, end: true)) &&
          (exception.newStartMinutes == null ||
              exception.newEndMinutes == null ||
              exception.newEndMinutes! > exception.newStartMinutes!),
    );
  }
}
