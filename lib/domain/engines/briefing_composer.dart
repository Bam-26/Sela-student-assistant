import '../entities/expense.dart';
import '../entities/item.dart';
import '../entities/time_types.dart';
import '../parsing/money_parser.dart';
import 'briefing_facts.dart';
import 'briefing_texts.dart';
import 'close_day.dart';
import 'recurrence_engine.dart';

/// A notification-sized text from Sela.
class Briefing {
  const Briefing(this.title, this.body);

  final String title;
  final String body;

  @override
  String toString() => '$title — $body';
}

/// Writes Sela's briefings (SPEC F9/F10) in [languageCode] (`en` / `id`):
/// class count, class changes (cancelled, moved, room change, replacement),
/// events, deadlines within 2 days and today's spending.
class BriefingComposer {
  BriefingComposer({
    required this.engine,
    required this.items,
    this.expenses = const [],
    this.currency = 'MYR',
    this.name = '',
    String languageCode = 'en',
  }) : texts = BriefingTexts.of(languageCode);

  final RecurrenceEngine engine;
  final List<Item> items;
  final List<Expense> expenses;

  /// Main currency: only expenses in it are totalled.
  final String currency;

  /// What Sela calls the user ('' = no name).
  final String name;
  final BriefingTexts texts;

  /// Facts of [date] (see [collectDayFacts]).
  DayFacts factsOf(LocalDate date) => collectDayFacts(
    date: date,
    engine: engine,
    items: items,
    expenses: expenses,
    currency: currency,
  );

  /// Morning briefing about [date] itself.
  Briefing morning(LocalDate date) {
    final facts = factsOf(date);
    final body = facts.isFree
        ? texts.freeToday()
        : _describe(facts, texts.classesToday(facts.classCount), date);
    return Briefing(texts.morningTitle(name.trim()), body);
  }

  /// Evening summary sent on [today] about the next day, plus today's
  /// spending total.
  Briefing tomorrowSummary(LocalDate today) {
    final facts = factsOf(today.addDays(1));
    final about = facts.isFree
        ? texts.freeTomorrow()
        : _describe(facts, texts.classesTomorrow(facts.classCount), today);
    final spend = texts.spentToday(_spent(today));
    return Briefing(texts.tomorrowTitle(), '$about $spend');
  }

  /// The "Close the day" line for [date]: tasks done and spending.
  Briefing closeDay(LocalDate date) {
    final tasks = closeDayTasks(items, date);
    final done = tasks.where((t) => t.done).length;
    return Briefing(
      texts.closeDayTitle(),
      '${texts.closeDayTasks(done, tasks.length)} '
      '${texts.spentToday(_spent(date))}',
    );
  }

  /// Reminder [minutesBefore] a class (SPEC F9).
  Briefing classReminder(ClassOccurrence o, int minutesBefore) {
    final status = switch (o.status) {
      OccurrenceStatus.venueChanged => ClassChangeKind.roomChanged,
      OccurrenceStatus.extra => ClassChangeKind.replacement,
      OccurrenceStatus.movedHere => ClassChangeKind.movedHere,
      _ => null,
    };
    final parts = [
      o.course.title.isEmpty ? o.course.code : o.course.title,
      '${texts.at(o.startMinutes)}–${texts.at(o.endMinutes)}',
      ?o.venue,
      if (status != null) texts.classStatus(status),
    ];
    return Briefing(
      texts.classReminderTitle(o.course.code, minutesBefore),
      parts.join(' · '),
    );
  }

  /// Reminder at a task's scheduled time, or before an event.
  Briefing itemReminder(Item item) {
    final start = item.startAt!;
    final startText = texts.at(MinutesOfDay.fromDateTime(start));
    if (item.type == ItemType.event) {
      return Briefing(
        item.title,
        texts.withVenue(texts.eventStarts(startText), item.location),
      );
    }
    final end = item.endAt;
    return Briefing(
      texts.taskReminderTitle(item.title),
      end == null
          ? texts.now()
          : '$startText–${texts.at(MinutesOfDay.fromDateTime(end))}',
    );
  }

  /// Sentences for a day with something on it. Day names and deadline
  /// distances are relative to [speakingOn].
  String _describe(DayFacts facts, String classes, LocalDate speakingOn) {
    String dayLabel(LocalDate d) {
      final away = d.differenceInDays(speakingOn);
      if (away == 0) return '';
      if (away > 0 && away < 7) return '${texts.weekdays[d.weekday - 1]} ';
      return '${d.day}/${d.month} ';
    }

    final changes = [for (final c in facts.changes) texts.change(c, dayLabel)];
    final sentences = [
      changes.isEmpty ? '$classes.' : '$classes — ${changes.join(', ')}.',
      if (facts.events.isNotEmpty)
        texts.events([
          for (final e in facts.events)
            '${e.title} ${texts.at(MinutesOfDay.fromDateTime(e.startAt!))}',
        ]),
      if (facts.work.isNotEmpty)
        texts.workSessions([
          for (final w in facts.work)
            '${w.item.title} '
                '${texts.at(MinutesOfDay.fromDateTime(w.session.startAt))}',
        ]),
      if (facts.deadlines.isNotEmpty)
        '${[for (final d in facts.deadlines) texts.deadline(d.item.title, d.date.differenceInDays(speakingOn))].join(', ')}.',
    ];
    return sentences.join(' ');
  }

  String? _spent(LocalDate date) {
    final minor = factsOf(date).spentMinor;
    return minor == 0 ? null : formatMoney(minor, currency);
  }
}
