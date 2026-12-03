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
import 'backup_validation.dart';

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
    this.clearSecrets,
  }) : _transaction = transaction ?? ((action) => action());

  static const format = 'sela-backup';
  static const version = 1;

  /// Record sections every backup must contain (possibly empty).
  static const _recordKeys = [
    'items',
    'expenses',
    'semesters',
    'courses',
    'sessions',
    'exceptions',
    'suggestionFeedback',
  ];

  final ItemRepository items;
  final ExpenseRepository expenses;
  final ScheduleRepository schedule;
  final RulesRepository rules;
  final SettingsRepository settings;
  final SuggestionFeedbackRepository feedback;
  final Clock clock;
  final TransactionRunner _transaction;
  final Future<void> Function()? clearSecrets;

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
    // A backup must not redirect an already-stored key, or silently enable
    // an external AI destination. Keep this device's choices and consent.
    final local = await settings.load();
    await _transaction(() async {
      await settings.save(
        parsed.settings.copyWith(
          textAi: local.textAi,
          voiceAi: local.voiceAi,
          aiEnabled: local.aiEnabled && parsed.settings.aiEnabled,
        ),
      );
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
  Future<void> resetAll() async {
    await clearSecrets?.call();
    await _transaction(() async {
      await settings.save(const AppSettings());
      await rules.clear();
      await items.replaceAll(const []);
      await expenses.replaceAll(const []);
      await schedule.replaceAll(const ScheduleSnapshot());
      await feedback.replaceAll(const []);
    });
  }

  /// Decodes everything up-front so bad input never deletes local data.
  _ParsedBackup _parse(String json) {
    if (json.length > maxBackupBytes ||
        utf8.encode(json).length > maxBackupBytes) {
      throw const BackupFormatException('Backup is too large');
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(json);
    } on FormatException {
      throw const BackupFormatException('Not valid JSON');
    }
    if (decoded is! Map<String, Object?> || decoded['format'] != format) {
      throw const BackupFormatException('Not a Sela backup');
    }
    final data = decoded;
    final fileVersion = data['version'];
    if (fileVersion != version) {
      throw const BackupFormatException('Unsupported backup version');
    }
    // Every export since v1 writes all sections. A missing one means a
    // truncated or hand-made file, and restoring it would wipe local data.
    if (data['settings'] is! Map<String, Object?> ||
        !data.containsKey('rules') ||
        !_recordKeys.every((key) => data[key] is List<Object?>)) {
      throw const BackupFormatException('Incomplete backup');
    }
    try {
      for (final key in _recordKeys) {
        if ((data[key]! as List<Object?>).length > maxBackupRecords) {
          throw const FormatException('Invalid record collection');
        }
      }
      List<T> list<T>(String key, T Function(Map<String, Object?>) fromJson) =>
          [
            for (final e in data[key] as List<Object?>? ?? const [])
              fromJson(e! as Map<String, Object?>),
          ];
      final rulesJson = data['rules'] as Map<String, Object?>?;
      final parsed = _ParsedBackup(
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
      validateBackupData(
        parsed.settings,
        parsed.items,
        parsed.expenses,
        parsed.schedule,
        rules: parsed.rules,
        feedback: parsed.feedback,
      );
      return parsed;
    } on Object {
      throw const BackupFormatException('Malformed backup');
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
