import 'dart:async';

import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/class_exception.dart';
import 'package:sela/domain/entities/class_session.dart';
import 'package:sela/domain/entities/course.dart';
import 'package:sela/domain/entities/expense.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/item_change.dart';
import 'package:sela/domain/entities/rules_doc.dart';
import 'package:sela/domain/entities/semester.dart';
import 'package:sela/domain/entities/suggestion_feedback.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/repositories/expense_repository.dart';
import 'package:sela/domain/repositories/item_repository.dart';
import 'package:sela/domain/repositories/rules_repository.dart';
import 'package:sela/domain/repositories/schedule_repository.dart';
import 'package:sela/domain/repositories/settings_repository.dart';
import 'package:sela/domain/repositories/suggestion_feedback_repository.dart';

/// Change notifier shared by the fakes: `watch` streams emit the current
/// value on listen and again after every change (like Drift's `watch`).
class _Changes {
  final _controller = StreamController<void>.broadcast(sync: true);

  void notify() => _controller.add(null);

  Stream<T> watch<T>(T Function() read) => Stream.multi((out) {
    out.add(read());
    final sub = _controller.stream.listen((_) => out.add(read()));
    out.onCancel = sub.cancel;
  });
}

class FakeItemRepository implements ItemRepository {
  FakeItemRepository([Iterable<Item> initial = const []]) {
    for (final i in initial) {
      _items[i.id] = i;
    }
  }

  final _items = <String, Item>{};
  final _changes = _Changes();

  List<Item> _sorted([ItemType? type]) =>
      _items.values.where((i) => type == null || i.type == type).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  @override
  Stream<List<Item>> watchAll() => _changes.watch(_sorted);

  @override
  Stream<List<Item>> watchByType(ItemType type) =>
      _changes.watch(() => _sorted(type));

  @override
  Future<List<Item>> getAll() async => _sorted();

  @override
  Future<Item?> getById(String id) async => _items[id];

  @override
  Future<void> save(Item item) async {
    _items[item.id] = item;
    _changes.notify();
  }

  @override
  Future<void> delete(String id) async {
    _items.remove(id);
    _changes.notify();
  }

  @override
  Future<bool> apply(ItemChange change) async {
    final before = {for (final item in change.before) item.id: item};
    final after = {for (final item in change.after) item.id: item};
    if (before.length != change.before.length ||
        after.length != change.after.length) {
      return false;
    }
    for (final id in {...before.keys, ...after.keys}) {
      if (_items[id] != before[id]) return false;
    }
    for (final id in before.keys) {
      _items.remove(id);
    }
    _items.addAll(after);
    _changes.notify();
    return true;
  }

  @override
  Future<void> replaceAll(List<Item> items) async {
    _items
      ..clear()
      ..addEntries(items.map((i) => MapEntry(i.id, i)));
    _changes.notify();
  }
}

class FakeExpenseRepository implements ExpenseRepository {
  FakeExpenseRepository([Iterable<Expense> initial = const []]) {
    for (final e in initial) {
      _expenses[e.id] = e;
    }
  }

  final _expenses = <String, Expense>{};
  final _changes = _Changes();

  List<Expense> _sorted([DateTime? from, DateTime? to]) =>
      _expenses.values
          .where(
            (e) =>
                from == null ||
                to == null ||
                (!e.spentAt.isBefore(from) && e.spentAt.isBefore(to)),
          )
          .toList()
        ..sort((a, b) {
          final bySpent = b.spentAt.compareTo(a.spentAt);
          return bySpent != 0 ? bySpent : b.createdAt.compareTo(a.createdAt);
        });

  @override
  Stream<List<Expense>> watchAll() => _changes.watch(_sorted);

  @override
  Stream<List<Expense>> watchBetween(DateTime from, DateTime to) =>
      _changes.watch(() => _sorted(from, to));

  @override
  Future<List<Expense>> getAll() async => _sorted();

  @override
  Future<Expense?> getById(String id) async => _expenses[id];

  @override
  Future<void> save(Expense expense) async {
    _expenses[expense.id] = expense;
    _changes.notify();
  }

  @override
  Future<void> delete(String id) async {
    _expenses.remove(id);
    _changes.notify();
  }

  @override
  Future<void> replaceAll(List<Expense> expenses) async {
    _expenses
      ..clear()
      ..addEntries(expenses.map((e) => MapEntry(e.id, e)));
    _changes.notify();
  }
}

class FakeRulesRepository implements RulesRepository {
  FakeRulesRepository([this._doc]);

  RulesDoc? _doc;
  final _changes = _Changes();

  @override
  Stream<RulesDoc?> watch() => _changes.watch(() => _doc);

  @override
  Future<RulesDoc?> load() async => _doc;

  @override
  Future<void> save(RulesDoc doc) async {
    _doc = doc;
    _changes.notify();
  }

  @override
  Future<void> clear() async {
    _doc = null;
    _changes.notify();
  }
}

class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([this._settings = const AppSettings()]);

  AppSettings _settings;
  final _changes = _Changes();

  @override
  Stream<AppSettings> watch() => _changes.watch(() => _settings);

  @override
  Future<AppSettings> load() async => _settings;

  @override
  Future<void> save(AppSettings settings) async {
    _settings = settings;
    _changes.notify();
  }
}

class FakeSuggestionFeedbackRepository implements SuggestionFeedbackRepository {
  final _feedback = <String, SuggestionFeedback>{};
  final _changes = _Changes();

  List<SuggestionFeedback> _sorted([LocalDate? date]) =>
      _feedback.values.where((f) => date == null || f.date == date).toList()
        ..sort((a, b) {
          final byDate = a.date.compareTo(b.date);
          return byDate != 0
              ? byDate
              : a.slotStartMinutes.compareTo(b.slotStartMinutes);
        });

  @override
  Stream<List<SuggestionFeedback>> watchForDate(LocalDate date) =>
      _changes.watch(() => _sorted(date));

  @override
  Future<List<SuggestionFeedback>> getForDate(LocalDate date) async =>
      _sorted(date);

  @override
  Future<List<SuggestionFeedback>> getAll() async => _sorted();

  @override
  Future<void> add(SuggestionFeedback feedback) async {
    _feedback[feedback.id] = feedback;
    _changes.notify();
  }

  @override
  Future<void> deleteBefore(LocalDate date) async {
    _feedback.removeWhere((_, f) => f.date.isBefore(date));
    _changes.notify();
  }

  @override
  Future<void> replaceAll(List<SuggestionFeedback> feedback) async {
    _feedback
      ..clear()
      ..addEntries(feedback.map((f) => MapEntry(f.id, f)));
    _changes.notify();
  }
}

class FakeScheduleRepository implements ScheduleRepository {
  final _semesters = <String, Semester>{};
  final _courses = <String, Course>{};
  final _sessions = <String, ClassSession>{};
  final _exceptions = <String, ClassException>{};
  final _changes = _Changes();

  List<Semester> _semesterList() =>
      _semesters.values.toList()
        ..sort((a, b) => a.week1Monday.compareTo(b.week1Monday));

  Semester? _activeSemester() =>
      _semesters.values.where((s) => s.isActive).firstOrNull;

  List<Course> _courseList() =>
      _courses.values.toList()..sort((a, b) => a.code.compareTo(b.code));

  List<ClassSession> _sessionList([String? semesterId]) =>
      _sessions.values
          .where((s) => semesterId == null || s.semesterId == semesterId)
          .toList()
        ..sort((a, b) {
          final byDay = a.weekday.compareTo(b.weekday);
          return byDay != 0 ? byDay : a.startMinutes.compareTo(b.startMinutes);
        });

  List<ClassException> _exceptionList() =>
      _exceptions.values.toList()..sort((a, b) => a.date.compareTo(b.date));

  @override
  Stream<List<Semester>> watchSemesters() => _changes.watch(_semesterList);

  @override
  Future<List<Semester>> getSemesters() async => _semesterList();

  @override
  Stream<Semester?> watchActiveSemester() => _changes.watch(_activeSemester);

  @override
  Future<Semester?> getActiveSemester() async => _activeSemester();

  @override
  Future<void> saveSemester(Semester semester) async {
    if (semester.isActive) {
      _semesters.updateAll((_, s) => s.copyWith(isActive: false));
    }
    _semesters[semester.id] = semester;
    _changes.notify();
  }

  @override
  Future<void> deleteSemester(String id) async {
    final sessionIds = _sessions.values
        .where((s) => s.semesterId == id)
        .map((s) => s.id)
        .toSet();
    _exceptions.removeWhere((_, e) => sessionIds.contains(e.sessionId));
    _sessions.removeWhere((key, _) => sessionIds.contains(key));
    _semesters.remove(id);
    _changes.notify();
  }

  @override
  Stream<List<Course>> watchCourses() => _changes.watch(_courseList);

  @override
  Future<List<Course>> getCourses() async => _courseList();

  @override
  Future<void> saveCourse(Course course) async {
    _courses[course.id] = course;
    _changes.notify();
  }

  @override
  Future<void> deleteCourse(String id) async {
    _exceptions.removeWhere((_, e) => e.courseId == id);
    _sessions.removeWhere((_, s) => s.courseId == id);
    _courses.remove(id);
    _changes.notify();
  }

  @override
  Stream<List<ClassSession>> watchSessions({String? semesterId}) =>
      _changes.watch(() => _sessionList(semesterId));

  @override
  Future<List<ClassSession>> getSessions({String? semesterId}) async =>
      _sessionList(semesterId);

  @override
  Future<void> saveSession(ClassSession session) async {
    _sessions[session.id] = session;
    _changes.notify();
  }

  @override
  Future<void> deleteSession(String id) async {
    _exceptions.removeWhere((_, e) => e.sessionId == id);
    _sessions.remove(id);
    _changes.notify();
  }

  @override
  Stream<List<ClassException>> watchExceptions() =>
      _changes.watch(_exceptionList);

  @override
  Future<List<ClassException>> getExceptions() async => _exceptionList();

  @override
  Future<void> saveException(ClassException exception) async {
    _exceptions[exception.id] = exception;
    _changes.notify();
  }

  @override
  Future<void> deleteException(String id) async {
    _exceptions.remove(id);
    _changes.notify();
  }

  @override
  Future<ScheduleSnapshot> snapshot() async => ScheduleSnapshot(
    semesters: _semesterList(),
    courses: _courseList(),
    sessions: _sessionList(),
    exceptions: _exceptionList(),
  );

  @override
  Future<void> replaceAll(ScheduleSnapshot snapshot) async {
    _semesters
      ..clear()
      ..addEntries(snapshot.semesters.map((s) => MapEntry(s.id, s)));
    _courses
      ..clear()
      ..addEntries(snapshot.courses.map((c) => MapEntry(c.id, c)));
    _sessions
      ..clear()
      ..addEntries(snapshot.sessions.map((s) => MapEntry(s.id, s)));
    _exceptions
      ..clear()
      ..addEntries(snapshot.exceptions.map((e) => MapEntry(e.id, e)));
    _changes.notify();
  }
}
