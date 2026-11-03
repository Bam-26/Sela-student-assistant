import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/engines/recurrence_engine.dart';
import '../../domain/engines/rule_extractor.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/class_session.dart';
import '../../domain/parsing/local_parser.dart';
import '../../domain/parsing/parse_outcome.dart';
import '../../domain/parsing/parse_result.dart';
import '../../domain/parsing/smart_parse.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/repositories/item_repository.dart';
import '../../domain/repositories/rules_repository.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../../domain/services/ai_service.dart';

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
      (await _parser()).parse(text);

  /// The full pipeline: local first, AI when unsure. When nothing
  /// understood it, the result is a plain task.
  Future<ParseResult> parse(String text) async {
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
    // An expense without a currency (type switched in the preview) is in
    // the settings currency.
    final result = parsed.type == ParseType.expense && parsed.currency == null
        ? parsed.copyWith(
            currency: parsed.priceCurrency ?? _settings.currency,
          )
        : parsed;
    final now = _ref.read(clockProvider).now();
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
        break;
    }
    return outcome;
  }
}
