import 'dart:convert';

import '../../core/clock.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/class_exception.dart';
import '../../domain/entities/class_session.dart';
import '../../domain/entities/course.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/rules_doc.dart';
import '../../domain/entities/semester.dart';
import '../../domain/entities/suggestion_feedback.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/repositories/item_repository.dart';
import '../../domain/repositories/rules_repository.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/repositories/suggestion_feedback_repository.dart';
import '../../domain/services/backup_service.dart';

/// Runs [action] atomically (e.g. a Drift transaction). Defaults to direct.
typedef TransactionRunner = Future<void> Function(
  Future<void> Function() action,
);

/// [BackupService] built on the repository interfaces, so it works with the
/// Drift repositories and the in-memory fakes alike.
class JsonBackupService implements BackupService {
  JsonBackupService({
    required this.items,
    required this.expenses,
    required this.schedule,
    required this.rules,
    required this.settings,
    required this.feedback,
    required this.clock,
    TransactionRunner? transaction,
  }) : _transaction = transaction ?? ((action) => action());

  static const format = 'sela-backup';
  static const version = 1;

  final ItemRepository items;
  final ExpenseRepository expenses;
  final ScheduleRepository schedule;
  final RulesRepository rules;
  final SettingsRepository settings;
  final SuggestionFeedbackRepository feedback;
  final Clock clock;
  final TransactionRunner _transaction;

  @override
  Future<String> exportJson() async {
    final snap = await schedule.snapshot();
    final rulesDoc = await rules.load();
    final data = <String, Object?>{
      'format': format,
      'version': version,
      'exportedAt': clock.now().toUtc().toIso8601String(),
      'settings': (await settings.load()).toJson(),
      'rules': rulesDoc?.toJson(),
      'items': [for (final i in await items.getAll()) i.toJson()],
      'expenses': [for (final e in await expenses.getAll()) e.toJson()],
      'semesters': [for (final s in snap.semesters) s.toJson()],
      'courses': [for (final c in snap.courses) c.toJson()],
      'sessions': [for (final s in snap.sessions) s.toJson()],
      'exceptions': [for (final e in snap.exceptions) e.toJson()],
      'suggestionFeedback': [
        for (final f in await feedback.getAll()) f.toJson(),
      ],
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  @override
  Future<void> importJson(String json) async {
    final parsed = _parse(json);
    await _transaction(() async {
      await settings.save(parsed.settings);
      if (parsed.rules == null) {
        await rules.clear();
      } else {
        await rules.save(parsed.rules!);
      }
      await items.replaceAll(parsed.items);
      await expenses.replaceAll(parsed.expenses);
      await schedule.replaceAll(parsed.schedule);
      await feedback.replaceAll(parsed.feedback);
    });
  }

  @override
  Future<void> resetAll() => _transaction(() async {
    await settings.save(const AppSettings());
    await rules.clear();
    await items.replaceAll(const []);
    await expenses.replaceAll(const []);
    await schedule.replaceAll(const ScheduleSnapshot());
    await feedback.replaceAll(const []);
  });

  /// Decodes everything up-front so bad input never deletes local data.
  _ParsedBackup _parse(String json) {
    final Object? decoded;
    try {
      decoded = jsonDecode(json);
    } on FormatException catch (e) {
      throw BackupFormatException('Not valid JSON: ${e.message}');
    }
    if (decoded is! Map<String, Object?> || decoded['format'] != format) {
      throw const BackupFormatException('Not a Sela backup');
    }
    final data = decoded;
    final fileVersion = data['version'];
    if (fileVersion is! int || fileVersion > version) {
      throw BackupFormatException('Unsupported backup version: $fileVersion');
    }
    try {
      List<T> list<T>(String key, T Function(Map<String, Object?>) fromJson) =>
          [
            for (final e in data[key] as List<Object?>? ?? const [])
              fromJson(e! as Map<String, Object?>),
          ];
      final rulesJson = data['rules'] as Map<String, Object?>?;
      return _ParsedBackup(
        settings: AppSettings.fromJson(
          data['settings'] as Map<String, Object?>? ?? const {},
        ),
        rules: rulesJson == null ? null : RulesDoc.fromJson(rulesJson),
        items: list('items', Item.fromJson),
        expenses: list('expenses', Expense.fromJson),
        schedule: ScheduleSnapshot(
          semesters: list('semesters', Semester.fromJson),
          courses: list('courses', Course.fromJson),
          sessions: list('sessions', ClassSession.fromJson),
          exceptions: list('exceptions', ClassException.fromJson),
        ),
        feedback: list('suggestionFeedback', SuggestionFeedback.fromJson),
      );
    } on Object catch (e) {
      throw BackupFormatException('Malformed backup: $e');
    }
  }
}

class _ParsedBackup {
  const _ParsedBackup({
    required this.settings,
    required this.rules,
    required this.items,
    required this.expenses,
    required this.schedule,
    required this.feedback,
  });

  final AppSettings settings;
  final RulesDoc? rules;
  final List<Item> items;
  final List<Expense> expenses;
  final ScheduleSnapshot schedule;
  final List<SuggestionFeedback> feedback;
}
