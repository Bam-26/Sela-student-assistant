import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/entities/class_exception.dart';
import '../../domain/entities/class_session.dart';
import '../../domain/entities/course.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/json_helpers.dart';
import '../../domain/entities/semester.dart';
import '../../domain/entities/suggestion_feedback.dart';
import '../../domain/entities/task_repeat.dart';
import '../../domain/entities/time_types.dart';
import '../../domain/entities/work_session.dart';
import 'database.dart';

// Entity ⇄ row mappers. Instants: epoch ms. Dates: ISO text. Enums: name.

DateTime _instant(int ms) => DateTime.fromMillisecondsSinceEpoch(ms);
DateTime? _instantOrNull(int? ms) => ms == null ? null : _instant(ms);

String _joinList(Iterable<Object> values) => values.join(',');

List<String> _splitList(String raw) =>
    raw.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

extension ItemRowMapper on ItemRow {
  Item toEntity() => Item(
    id: id,
    type: JsonX.readEnum(ItemType.values, type, ItemType.task),
    title: title,
    body: body,
    startAt: _instantOrNull(startAt),
    endAt: _instantOrNull(endAt),
    dueAt: _instantOrNull(dueAt),
    estimateMinutes: estimateMinutes,
    done: done,
    doneAt: _instantOrNull(doneAt),
    tags: _splitList(tags),
    courseId: courseId,
    location: location,
    createdAt: _instant(createdAt),
    updatedAt: _instant(updatedAt),
    source: JsonX.readEnum(ItemSource.values, source, ItemSource.manual),
    wishKind: WishKind.values.asNameMap()[wishKind],
    priceMinor: priceMinor,
    priceCurrency: priceCurrency,
    link: link,
    starred: starred,
    boughtAt: _instantOrNull(boughtAt),
    repeat: repeatJson == null
        ? null
        : TaskRepeat.fromJson(jsonDecode(repeatJson!) as Map<String, Object?>),
    seriesId: seriesId,
    workSessions: [
      for (final raw in jsonDecode(workSessionsJson) as List)
        WorkSession.fromJson(Map<String, Object?>.from(raw as Map)),
    ],
  );
}

extension ItemMapper on Item {
  /// Tags are stored comma-separated, so commas inside a tag are dropped.
  ItemsCompanion toCompanion() => ItemsCompanion.insert(
    id: id,
    type: type.name,
    title: title,
    body: Value(body),
    startAt: Value(startAt?.millisecondsSinceEpoch),
    endAt: Value(endAt?.millisecondsSinceEpoch),
    dueAt: Value(dueAt?.millisecondsSinceEpoch),
    estimateMinutes: Value(estimateMinutes),
    done: Value(done),
    doneAt: Value(doneAt?.millisecondsSinceEpoch),
    tags: Value(_joinList(tags.map((t) => t.replaceAll(',', ' ')))),
    courseId: Value(courseId),
    location: Value(location),
    createdAt: createdAt.millisecondsSinceEpoch,
    updatedAt: updatedAt.millisecondsSinceEpoch,
    source: source.name,
    wishKind: Value(wishKind?.name),
    priceMinor: Value(priceMinor),
    priceCurrency: Value(priceCurrency),
    link: Value(link),
    starred: Value(starred),
    boughtAt: Value(boughtAt?.millisecondsSinceEpoch),
    repeatJson: Value(repeat == null ? null : jsonEncode(repeat!.toJson())),
    seriesId: Value(seriesId),
    workSessionsJson: Value(
      jsonEncode(workSessions.map((s) => s.toJson()).toList()),
    ),
  );
}

extension ExpenseRowMapper on ExpenseRow {
  Expense toEntity() => Expense(
    id: id,
    amountMinor: amountMinor,
    currency: currency,
    category: JsonX.readEnum(
      ExpenseCategory.values,
      category,
      ExpenseCategory.other,
    ),
    note: note,
    spentAt: _instant(spentAt),
    createdAt: _instant(createdAt),
    kind: JsonX.readEnum(MoneyKind.values, kind, MoneyKind.expense),
  );
}

extension ExpenseMapper on Expense {
  ExpensesCompanion toCompanion() => ExpensesCompanion.insert(
    id: id,
    amountMinor: amountMinor,
    currency: currency,
    category: category.name,
    note: Value(note),
    spentAt: spentAt.millisecondsSinceEpoch,
    createdAt: createdAt.millisecondsSinceEpoch,
    kind: Value(kind.name),
  );
}

extension SemesterRowMapper on SemesterRow {
  Semester toEntity() => Semester(
    id: id,
    name: name,
    week1Monday: LocalDate.parse(week1Monday),
    weekCount: weekCount,
    breakWeeks: _splitList(breakWeeks).map(int.parse).toList(),
    isActive: isActive,
  );
}

extension SemesterMapper on Semester {
  SemestersCompanion toCompanion() => SemestersCompanion.insert(
    id: id,
    name: name,
    week1Monday: week1Monday.toIso(),
    weekCount: weekCount,
    breakWeeks: Value(_joinList(breakWeeks)),
    isActive: Value(isActive),
  );
}

extension CourseRowMapper on CourseRow {
  Course toEntity() => Course(
    id: id,
    code: code,
    title: title,
    lecturer: lecturer,
    colorIndex: colorIndex,
    isElective: isElective,
  );
}

extension CourseMapper on Course {
  CoursesCompanion toCompanion() => CoursesCompanion.insert(
    id: id,
    code: code,
    title: title,
    lecturer: Value(lecturer),
    colorIndex: Value(colorIndex),
    isElective: Value(isElective),
  );
}

extension ClassSessionRowMapper on ClassSessionRow {
  ClassSession toEntity() => ClassSession(
    id: id,
    courseId: courseId,
    semesterId: semesterId,
    weekday: weekday,
    startMinutes: startMinutes,
    endMinutes: endMinutes,
    venue: venue,
    weekStart: weekStart,
    weekEnd: weekEnd,
  );
}

extension ClassSessionMapper on ClassSession {
  ClassSessionsCompanion toCompanion() => ClassSessionsCompanion.insert(
    id: id,
    courseId: courseId,
    semesterId: semesterId,
    weekday: weekday,
    startMinutes: startMinutes,
    endMinutes: endMinutes,
    venue: Value(venue),
    weekStart: weekStart,
    weekEnd: weekEnd,
  );
}

extension ClassExceptionRowMapper on ClassExceptionRow {
  ClassException toEntity() => ClassException(
    id: id,
    sessionId: sessionId,
    courseId: courseId,
    date: LocalDate.parse(date),
    kind: JsonX.readEnum(
      ClassExceptionKind.values,
      kind,
      ClassExceptionKind.cancelled,
    ),
    newDate: newDate == null ? null : LocalDate.parse(newDate!),
    newStartMinutes: newStartMinutes,
    newEndMinutes: newEndMinutes,
    newVenue: newVenue,
    note: note,
  );
}

extension ClassExceptionMapper on ClassException {
  ClassExceptionsCompanion toCompanion() => ClassExceptionsCompanion.insert(
    id: id,
    sessionId: Value(sessionId),
    courseId: courseId,
    date: date.toIso(),
    kind: kind.name,
    newDate: Value(newDate?.toIso()),
    newStartMinutes: Value(newStartMinutes),
    newEndMinutes: Value(newEndMinutes),
    newVenue: Value(newVenue),
    note: Value(note),
  );
}

extension SuggestionFeedbackRowMapper on SuggestionFeedbackRow {
  SuggestionFeedback toEntity() => SuggestionFeedback(
    id: id,
    date: LocalDate.parse(date),
    slotStartMinutes: slotStart,
    itemId: itemId,
    action: JsonX.readEnum(
      SuggestionAction.values,
      action,
      SuggestionAction.dismissed,
    ),
  );
}

extension SuggestionFeedbackMapper on SuggestionFeedback {
  SuggestionFeedbackTableCompanion toCompanion() =>
      SuggestionFeedbackTableCompanion.insert(
        id: id,
        date: date.toIso(),
        slotStart: slotStartMinutes,
        itemId: Value(itemId),
        action: action.name,
      );
}
