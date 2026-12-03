import 'package:drift/drift.dart';

// Drift tables (ARCHITECTURE.md "Data model"). Instants are epoch
// milliseconds (UTC-based) in INTEGER columns; local dates are `YYYY-MM-DD`
// TEXT; enums are stored by name. Row classes end in `Row` so they never
// clash with domain entities.

@DataClassName('ItemRow')
class Items extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()();
  TextColumn get title => text()();
  TextColumn get body => text().withDefault(const Constant(''))();
  IntColumn get startAt => integer().nullable()();
  IntColumn get endAt => integer().nullable()();
  IntColumn get dueAt => integer().nullable()();
  IntColumn get estimateMinutes => integer().nullable()();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  IntColumn get doneAt => integer().nullable()();

  /// Comma-separated list.
  TextColumn get tags => text().withDefault(const Constant(''))();
  TextColumn get courseId => text().nullable()();
  TextColumn get location => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  TextColumn get source => text()();

  // Wishlist fields (type = someday), added in schema version 2.
  TextColumn get wishKind => text().nullable()();
  IntColumn get priceMinor => integer().nullable()();
  TextColumn get priceCurrency => text().nullable()();
  TextColumn get link => text().nullable()();
  BoolColumn get starred => boolean().withDefault(const Constant(false))();
  IntColumn get boughtAt => integer().nullable()();
  TextColumn get repeatJson => text().nullable()();
  TextColumn get workSessionsJson => text().withDefault(const Constant('[]'))();
  TextColumn get seriesId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ExpenseRow')
class Expenses extends Table {
  TextColumn get id => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get currency => text()();
  TextColumn get category => text()();
  TextColumn get note => text().nullable()();
  IntColumn get spentAt => integer()();
  IntColumn get createdAt => integer()();

  /// `expense` or `income`, added in schema version 3.
  TextColumn get kind => text().withDefault(const Constant('expense'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SemesterRow')
class Semesters extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get week1Monday => text()();
  IntColumn get weekCount => integer()();

  /// Comma-separated academic-calendar week indexes.
  TextColumn get breakWeeks => text().withDefault(const Constant(''))();
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('CourseRow')
class Courses extends Table {
  TextColumn get id => text()();
  TextColumn get code => text()();
  TextColumn get title => text()();
  TextColumn get lecturer => text().nullable()();
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();
  BoolColumn get isElective => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ClassSessionRow')
class ClassSessions extends Table {
  TextColumn get id => text()();
  TextColumn get courseId => text()();
  TextColumn get semesterId => text()();
  IntColumn get weekday => integer()();
  IntColumn get startMinutes => integer()();
  IntColumn get endMinutes => integer()();
  TextColumn get venue => text().nullable()();
  IntColumn get weekStart => integer()();
  IntColumn get weekEnd => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ClassExceptionRow')
class ClassExceptions extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text().nullable()();
  TextColumn get courseId => text()();
  TextColumn get date => text()();
  TextColumn get kind => text()();
  TextColumn get newDate => text().nullable()();
  IntColumn get newStartMinutes => integer().nullable()();
  IntColumn get newEndMinutes => integer().nullable()();
  TextColumn get newVenue => text().nullable()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Single row (id = 1).
@DataClassName('RulesDocRow')
class RulesDocTable extends Table {
  @override
  String get tableName => 'rules_doc';

  IntColumn get id => integer()();
  TextColumn get markdown => text()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Key/value; values are JSON-encoded.
@DataClassName('SettingRow')
class SettingsTable extends Table {
  @override
  String get tableName => 'settings';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DataClassName('SuggestionFeedbackRow')
class SuggestionFeedbackTable extends Table {
  @override
  String get tableName => 'suggestion_feedback';

  TextColumn get id => text()();
  TextColumn get date => text()();
  IntColumn get slotStart => integer()();
  TextColumn get itemId => text().nullable()();
  TextColumn get action => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
