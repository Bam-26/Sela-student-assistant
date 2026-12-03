import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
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

import '../../helpers/sample_data.dart';

/// Encodes to a JSON string and back, like a real backup file.
Map<String, Object?> viaString(Map<String, Object?> json) =>
    jsonDecode(jsonEncode(json)) as Map<String, Object?>;

void main() {
  group('JSON round-trip', () {
    test('Item (full and minimal)', () {
      final full = Sample.task();
      expect(Item.fromJson(viaString(full.toJson())), full);
      final minimal = Sample.note();
      expect(Item.fromJson(viaString(minimal.toJson())), minimal);
    });

    test('Expense', () {
      final e = Sample.expense();
      expect(Expense.fromJson(viaString(e.toJson())), e);
      final noNote = e.copyWith(note: null);
      expect(Expense.fromJson(viaString(noNote.toJson())), noNote);
    });

    test('Semester', () {
      final s = Sample.semester();
      expect(Semester.fromJson(viaString(s.toJson())), s);
    });

    test('Course', () {
      final c = Sample.course();
      expect(Course.fromJson(viaString(c.toJson())), c);
    });

    test('ClassSession (with and without venue)', () {
      final s = Sample.session();
      expect(ClassSession.fromJson(viaString(s.toJson())), s);
      final tbc = s.copyWith(venue: null);
      expect(ClassSession.fromJson(viaString(tbc.toJson())), tbc);
    });

    test('ClassException (every kind)', () {
      for (final kind in ClassExceptionKind.values) {
        final e = Sample.exception().copyWith(kind: kind);
        expect(ClassException.fromJson(viaString(e.toJson())), e);
      }
      final extra = Sample.exception().copyWith(
        kind: ClassExceptionKind.extra,
        sessionId: null,
        newDate: null,
      );
      expect(ClassException.fromJson(viaString(extra.toJson())), extra);
    });

    test('RulesDoc', () {
      final r = Sample.rules();
      expect(RulesDoc.fromJson(viaString(r.toJson())), r);
    });

    test('AppSettings (custom and defaults)', () {
      final s = Sample.settings();
      expect(AppSettings.fromJson(viaString(s.toJson())), s);
      final monthly = s.copyWith(moneyPeriod: MoneyPeriod.month);
      expect(AppSettings.fromJson(viaString(monthly.toJson())), monthly);
      final oldMoney = viaString(monthly.toJson())..remove('moneyPeriod');
      expect(AppSettings.fromJson(oldMoney).moneyPeriod, MoneyPeriod.week);
      const d = AppSettings();
      expect(AppSettings.fromJson(viaString(d.toJson())), d);
      final quiet = d.copyWith(mealRestSuggestionsEnabled: false);
      expect(AppSettings.fromJson(viaString(quiet.toJson())), quiet);
      final legacy = viaString(quiet.toJson())
        ..remove('mealRestSuggestionsEnabled');
      expect(AppSettings.fromJson(legacy).mealRestSuggestionsEnabled, isTrue);
      final noNotifications = d.copyWith(notificationsEnabled: false);
      expect(
        AppSettings.fromJson(viaString(noNotifications.toJson())),
        noNotifications,
      );
      final oldNotifications = viaString(noNotifications.toJson())
        ..remove('notificationsEnabled');
      expect(
        AppSettings.fromJson(oldNotifications).notificationsEnabled,
        isTrue,
      );
    });

    test('SuggestionFeedback', () {
      final f = Sample.feedback();
      expect(SuggestionFeedback.fromJson(viaString(f.toJson())), f);
    });

    test('unknown enum names fall back instead of throwing', () {
      final json = viaString(Sample.task().toJson())
        ..['type'] = 'mystery'
        ..['source'] = 'alien';
      final item = Item.fromJson(json);
      expect(item.type, ItemType.task);
      expect(item.source, ItemSource.manual);
    });
  });

  group('copyWith', () {
    test('Item: changes fields, keeps others, clears nullables with null', () {
      final item = Sample.task();
      expect(item.copyWith(), item);
      final moved = item.copyWith(
        startAt: DateTime(2026, 10, 21, 9),
        title: 'FYP report v2',
      );
      expect(moved.startAt, DateTime(2026, 10, 21, 9));
      expect(moved.title, 'FYP report v2');
      expect(moved.dueAt, item.dueAt);
      final cleared = item.copyWith(startAt: null, endAt: null, location: null);
      expect(cleared.startAt, isNull);
      expect(cleared.endAt, isNull);
      expect(cleared.location, isNull);
      expect(cleared.isScheduled, isFalse);
      expect(cleared.estimateMinutes, 120);
    });

    test('Expense / Course / Semester / Session / Exception / Feedback', () {
      expect(Sample.expense().copyWith(amountMinor: 1).amountMinor, 1);
      expect(Sample.course().copyWith(lecturer: null).lecturer, isNull);
      expect(Sample.course().copyWith(colorIndex: 5).code, 'SWE403');
      expect(Sample.semester().copyWith(breakWeeks: [9]).breakWeeks, [9]);
      expect(Sample.session().copyWith(weekday: 6).venue, 'A4#111');
      final exc = Sample.exception().copyWith(newVenue: null);
      expect(exc.newVenue, isNull);
      expect(exc.newDate, const LocalDate(2026, 10, 23));
      expect(Sample.feedback().copyWith(itemId: null).itemId, isNull);
      expect(Sample.rules().copyWith(markdown: 'x').updatedAt, Sample.created);
    });

    test('AppSettings', () {
      final s = const AppSettings().copyWith(
        name: 'Bea',
        studyDays: {1, 2, 3, 4, 5, 6},
        locale: 'id',
      );
      expect(s.name, 'Bea');
      expect(s.studyDays, {1, 2, 3, 4, 5, 6});
      expect(s.copyWith(locale: null).locale, isNull);
      expect(s.copyWith().locale, 'id');
    });
  });

  group('equality', () {
    test('value equality incl. lists and sets', () {
      expect(Sample.task(), Sample.task());
      expect(Sample.task().hashCode, Sample.task().hashCode);
      expect(Sample.task(), isNot(Sample.task(title: 'Other')));
      expect(
        const AppSettings(studyDays: {5, 1}),
        const AppSettings(studyDays: {1, 5}),
      );
    });
  });

  group('AppSettings defaults (SPEC F1)', () {
    test('match the spec', () {
      const s = AppSettings();
      expect(s.studyDays, {1, 2, 3, 4, 5});
      expect(MinutesOfDay.format(s.activeStartMinutes), '07:00');
      expect(MinutesOfDay.format(s.activeEndMinutes), '23:00');
      expect(s.currency, 'MYR');
      expect(MinutesOfDay.format(s.morningBriefingMinutes), '07:00');
      expect(MinutesOfDay.format(s.tomorrowSummaryMinutes), '22:00');
      expect(s.classReminderMinutes, 15);
      expect(s.themeMode, AppThemeMode.system);
      expect(s.locale, isNull);
      expect(s.onboardingDone, isFalse);
      expect(s.name, isEmpty);
    });

    test('missing keys in JSON fall back to defaults', () {
      expect(AppSettings.fromJson(const {}), const AppSettings());
      expect(
        AppSettings.fromJson(const {'currency': 'SGD'}),
        const AppSettings(currency: 'SGD'),
      );
    });

    test('an active end at or before the start means until midnight', () {
      expect(const AppSettings().activeWindowEnd, 23 * 60);
      const nightOwl = AppSettings(activeEndMinutes: 60); // 07:00 → 01:00
      expect(nightOwl.activeWindowEnd, 24 * 60);
      const same = AppSettings(activeStartMinutes: 540, activeEndMinutes: 540);
      expect(same.activeWindowEnd, 24 * 60);
    });
  });
}
