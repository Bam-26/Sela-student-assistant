import '../engines/class_occurrence.dart';
import '../engines/occurrence_changes.dart';
import '../entities/class_exception.dart';
import '../entities/class_session.dart';
import '../entities/expense.dart';
import '../entities/item.dart';
import '../entities/item_change.dart';
import '../entities/time_types.dart';
import 'parse_result.dart';

/// What saving a [ParseResult] produces (or why it can't be saved yet).
sealed class ParseOutcome {
  const ParseOutcome();
}

class ItemOutcome extends ParseOutcome {
  const ItemOutcome(this.item, {this.previous});
  final Item item;
  final Item? previous;
}

class ItemCancellationOutcome extends ParseOutcome {
  const ItemCancellationOutcome(this.change);
  final ItemChange change;
}

class ExpenseOutcome extends ParseOutcome {
  const ExpenseOutcome(this.expense);
  final Expense expense;
}

class ClassChangeOutcome extends ParseOutcome {
  const ClassChangeOutcome(this.exception, {this.previous});
  final ClassException exception;
  final ClassException? previous;
}

enum ParseProblem {
  needsTitle,
  needsTime,
  needsAmount,
  needsIncomeAmount,
  needsCourse,
  noClass,
  invalidRepeat,
  needsChangeTarget,
  needsTaskTimePurpose,
  workConflict,
  workAfterDeadline,
}

class ProblemOutcome extends ParseOutcome {
  const ProblemOutcome(this.problem);
  final ParseProblem problem;
}

/// The task due time when only a date is known.
const endOfDayMinutes = 23 * 60 + 59;

/// Turns a (possibly user-edited) parse into the entity to save.
///
/// - Task due = date at start (or 23:59); a time without a date = today.
/// - Event needs a start; no date = today.
/// - Expense or income: "now", or on the parsed date at the current time.
/// - Wish: a Thing keeps its price (in [ParseResult.wishPriceCurrency], else
///   [defaultCurrency]); an Activity never has one.
/// - classExtra: end defaults to the length of one of the course's
///   sessions (else 2 h).
/// - classCancel: the course's regular occurrence on the date, or (no date)
///   its next one that hasn't ended, within two weeks. A typed time picks the
///   session starting (else running) then; several sessions on the date and
///   no time asks for the time instead of guessing.
ParseOutcome outcomeOf(
  ParseResult r, {
  required DateTime now,
  required String id,
  List<ClassSession> sessions = const [],
  List<ClassOccurrence> Function(LocalDate date)? occurrencesOn,
  String defaultCurrency = 'MYR',
}) {
  final today = LocalDate.fromDateTime(now);
  if (r.repeatIssue) return const ProblemOutcome(ParseProblem.invalidRepeat);
  if ((r.type == ParseType.task || r.type == ParseType.event) &&
      r.repeat != null &&
      (!r.repeat!.isValid || r.repeat!.onOrAfter(r.date ?? today) == null)) {
    return const ProblemOutcome(ParseProblem.invalidRepeat);
  }
  final title = r.title.trim();
  final source = r.origin == ParseOrigin.ai ? ItemSource.ai : ItemSource.parser;
  Item item(ItemType type) => Item(
    id: id,
    type: type,
    title: title,
    tags: r.tags,
    courseId: r.courseId,
    location: r.venue,
    estimateMinutes: type == ItemType.someday ? r.estimateMinutes : null,
    createdAt: now,
    updatedAt: now,
    source: source,
    repeat: type == ItemType.task || type == ItemType.event ? r.repeat : null,
  );

  switch (r.type) {
    case ParseType.task:
      if (title.isEmpty) return const ProblemOutcome(ParseProblem.needsTitle);
      final day =
          r.repeat?.onOrAfter(r.date ?? today) ??
          r.date ??
          (r.start != null ? today : null);
      return ItemOutcome(
        item(ItemType.task).copyWith(
          dueAt: day?.toDateTime(
            r.start ??
                (r.dueAt == null
                    ? endOfDayMinutes
                    : MinutesOfDay.fromDateTime(r.dueAt!)),
          ),
        ),
      );
    case ParseType.event:
      if (title.isEmpty) return const ProblemOutcome(ParseProblem.needsTitle);
      final start = r.start;
      if (start == null) return const ProblemOutcome(ParseProblem.needsTime);
      final day = r.repeat?.onOrAfter(r.date ?? today) ?? r.date ?? today;
      final end = r.end;
      return ItemOutcome(
        item(ItemType.event).copyWith(
          startAt: day.toDateTime(start),
          endAt: end != null && end > start ? day.toDateTime(end) : null,
        ),
      );
    case ParseType.note:
      if (title.isEmpty) return const ProblemOutcome(ParseProblem.needsTitle);
      return ItemOutcome(item(ItemType.note));
    case ParseType.someday:
      if (title.isEmpty) return const ProblemOutcome(ParseProblem.needsTitle);
      final kind = r.effectiveWishKind;
      final price = kind == WishKind.thing ? r.wishPriceMinor : null;
      return ItemOutcome(
        item(ItemType.someday).copyWith(
          wishKind: kind,
          priceMinor: price,
          priceCurrency: price == null
              ? null
              : (r.wishPriceCurrency ?? defaultCurrency),
          link: r.link,
        ),
      );
    case ParseType.expense:
    case ParseType.income:
      final income = r.type == ParseType.income;
      final amount = r.wishPriceMinor;
      if (amount == null || amount <= 0) {
        return ProblemOutcome(
          income ? ParseProblem.needsIncomeAmount : ParseProblem.needsAmount,
        );
      }
      final date = r.date;
      return ExpenseOutcome(
        Expense(
          id: id,
          amountMinor: amount,
          currency: r.wishPriceCurrency ?? 'MYR',
          kind: income ? MoneyKind.income : MoneyKind.expense,
          category: income
              ? ExpenseCategory.other
              : r.category ?? ExpenseCategory.other,
          note: title.isEmpty ? null : title,
          spentAt: date == null || date == today
              ? now
              : date.toDateTime(MinutesOfDay.fromDateTime(now)),
          createdAt: now,
        ),
      );
    case ParseType.classExtra:
      final courseId = r.courseId;
      if (courseId == null) {
        return const ProblemOutcome(ParseProblem.needsCourse);
      }
      final start = r.start;
      if (start == null) return const ProblemOutcome(ParseProblem.needsTime);
      final usual = sessions.where((s) => s.courseId == courseId).firstOrNull;
      final length = usual == null
          ? 120
          : usual.endMinutes - usual.startMinutes;
      final end = r.end != null && r.end! > start ? r.end! : start + length;
      final date = r.date ?? today;
      return ClassChangeOutcome(
        ClassException(
          id: id,
          courseId: courseId,
          date: date,
          kind: ClassExceptionKind.extra,
          newDate: date,
          newStartMinutes: start,
          newEndMinutes: end.clamp(start + 1, MinutesOfDay.perDay),
          newVenue: r.venue,
        ),
      );
    case ParseType.classCancel:
      final courseId = r.courseId;
      if (courseId == null) {
        return const ProblemOutcome(ParseProblem.needsCourse);
      }
      final lookup = occurrencesOn;
      if (lookup == null) return const ProblemOutcome(ParseProblem.noClass);
      bool cancellable(ClassOccurrence o) =>
          o.course.id == courseId &&
          o.session != null &&
          (o.status == OccurrenceStatus.normal ||
              o.status == OccurrenceStatus.venueChanged ||
              o.status == OccurrenceStatus.movedHere);
      final days = r.date != null
          ? [r.date!]
          : [for (var i = 0; i < 14; i++) today.addDays(i)];
      final at = r.start;
      for (final day in days) {
        final candidates = [
          for (final o in lookup(day))
            if (cancellable(o) && (r.date != null || o.end.isAfter(now))) o,
        ];
        if (candidates.isEmpty) continue;
        final ClassOccurrence target;
        if (at != null) {
          // Exact start first, else the session running at that time.
          final match =
              candidates.where((o) => o.startMinutes == at).firstOrNull ??
              candidates
                  .where((o) => o.startMinutes <= at && at < o.endMinutes)
                  .firstOrNull;
          if (match == null) continue;
          target = match;
        } else if (r.date != null && candidates.length > 1) {
          // Several sessions that day: never guess which one to cancel.
          return const ProblemOutcome(ParseProblem.needsTime);
        } else {
          target = candidates.first;
        }
        return ClassChangeOutcome(
          cancelOccurrence(
            target,
            target.exception?.id ?? id,
          ).copyWith(date: target.exception?.date ?? target.date),
          previous: target.exception,
        );
      }
      return const ProblemOutcome(ParseProblem.noClass);
  }
}
