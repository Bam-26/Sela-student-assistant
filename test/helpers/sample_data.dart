import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/class_exception.dart';
import 'package:sela/domain/entities/class_session.dart';
import 'package:sela/domain/entities/course.dart';
import 'package:sela/domain/entities/expense.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/rules_doc.dart';
import 'package:sela/domain/entities/semester.dart';
import 'package:sela/domain/entities/suggestion_feedback.dart';
import 'package:sela/domain/entities/time_types.dart';

/// Fully-populated sample entities for tests (every optional field set).
abstract final class Sample {
  static final created = DateTime(2026, 10, 19, 8, 30);

  static Item task({
    String id = 'task-1',
    String title = 'FYP report',
    DateTime? createdAt,
  }) => Item(
    id: id,
    type: ItemType.task,
    title: title,
    body: '## Outline\n- intro',
    startAt: DateTime(2026, 10, 20, 13),
    endAt: DateTime(2026, 10, 20, 15),
    dueAt: DateTime(2026, 10, 22, 23, 59),
    estimateMinutes: 120,
    done: true,
    doneAt: DateTime(2026, 10, 20, 15, 5),
    tags: const ['paper', 'fyp'],
    courseId: 'course-swe403',
    location: 'Library',
    createdAt: createdAt ?? created,
    updatedAt: created.add(const Duration(hours: 1)),
    source: ItemSource.parser,
  );

  static Item note({String id = 'note-1', DateTime? createdAt}) => Item(
    id: id,
    type: ItemType.note,
    title: 'Idea',
    body: 'Try *café Y*',
    createdAt: createdAt ?? created,
    updatedAt: createdAt ?? created,
  );

  static Expense expense({
    String id = 'exp-1',
    int amountMinor = 850,
    DateTime? spentAt,
  }) => Expense(
    id: id,
    amountMinor: amountMinor,
    currency: 'MYR',
    category: ExpenseCategory.food,
    note: 'Nasi lemak',
    spentAt: spentAt ?? DateTime(2026, 10, 19, 12, 15),
    createdAt: created,
  );

  static Semester semester({String id = 'sem-1', bool isActive = true}) =>
      Semester(
        id: id,
        name: 'Sept 2026',
        week1Monday: const LocalDate(2026, 9, 21),
        weekCount: 14,
        breakWeeks: const [8, 15],
        isActive: isActive,
      );

  static Course course({String id = 'course-swe403', String code = 'SWE403'}) =>
      Course(
        id: id,
        code: code,
        title: 'Data Mining',
        lecturer: 'Dr. Lim',
        colorIndex: 3,
        isElective: true,
      );

  static ClassSession session({
    String id = 'session-1',
    String courseId = 'course-swe403',
    String semesterId = 'sem-1',
    int weekday = 1,
    int startMinutes = 8 * 60,
  }) => ClassSession(
    id: id,
    courseId: courseId,
    semesterId: semesterId,
    weekday: weekday,
    startMinutes: startMinutes,
    endMinutes: startMinutes + 120,
    venue: 'A4#111',
    weekStart: 1,
    weekEnd: 14,
  );

  static ClassException exception({
    String id = 'exc-1',
    String? sessionId = 'session-1',
    String courseId = 'course-swe403',
    LocalDate date = const LocalDate(2026, 10, 19),
  }) => ClassException(
    id: id,
    sessionId: sessionId,
    courseId: courseId,
    date: date,
    kind: ClassExceptionKind.rescheduled,
    newDate: const LocalDate(2026, 10, 23),
    newStartMinutes: 14 * 60,
    newEndMinutes: 16 * 60,
    newVenue: 'B2-101',
    note: 'Lecturer away',
  );

  static RulesDoc rules() => RulesDoc(
    markdown: '- No study suggestions after 22:00.',
    updatedAt: created,
  );

  static AppSettings settings() => const AppSettings(
    name: 'Bea',
    locale: 'id',
    studyDays: {1, 2, 3, 4, 5, 6},
    activeStartMinutes: 8 * 60,
    activeEndMinutes: 22 * 60 + 30,
    morningBriefingMinutes: 6 * 60 + 45,
    tomorrowSummaryMinutes: 21 * 60,
    classReminderMinutes: 10,
    currency: 'IDR',
    aiEnabled: false,
    themeMode: AppThemeMode.dark,
    onboardingDone: true,
  );

  static SuggestionFeedback feedback({
    String id = 'fb-1',
    LocalDate date = const LocalDate(2026, 10, 19),
    int slotStartMinutes = 13 * 60,
  }) => SuggestionFeedback(
    id: id,
    date: date,
    slotStartMinutes: slotStartMinutes,
    itemId: 'task-1',
    action: SuggestionAction.dismissed,
  );
}
