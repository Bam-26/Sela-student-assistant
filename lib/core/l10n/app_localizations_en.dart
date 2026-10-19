// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Sela';

  @override
  String get tabToday => 'Today';

  @override
  String get tabCalendar => 'Calendar';

  @override
  String get tabSomeday => 'Someday';

  @override
  String get tabMoney => 'Money';

  @override
  String get tabMore => 'More';

  @override
  String get greetingMorning => 'Morning!';

  @override
  String get greetingAfternoon => 'Good afternoon!';

  @override
  String get greetingEvening => 'Good evening!';

  @override
  String get greetingNight => 'Hey, night owl.';

  @override
  String greetingMorningNamed(String name) {
    return 'Morning, $name!';
  }

  @override
  String greetingAfternoonNamed(String name) {
    return 'Good afternoon, $name!';
  }

  @override
  String greetingEveningNamed(String name) {
    return 'Good evening, $name!';
  }

  @override
  String greetingNightNamed(String name) {
    return 'Still up, $name?';
  }

  @override
  String get emptyToday => 'Nothing planned yet. Tell me what\'s on today!';

  @override
  String get emptyCalendar =>
      'Your weeks will show up here once classes are in.';

  @override
  String get emptySomeday =>
      'No someday plans yet. Café to try? Skill to learn?';

  @override
  String get emptyMoney => 'No spending logged. Your wallet says thanks.';

  @override
  String get emptyNotes => 'No notes yet. Jot down an idea anytime.';

  @override
  String get emptyRules => 'Write your habits here so I can respect them.';

  @override
  String get emptyTimetable => 'No classes yet. Import or add your timetable.';

  @override
  String get emptySettings => 'Settings are coming soon.';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get moreNotes => 'Notes';

  @override
  String get moreRules => 'My Rules';

  @override
  String get moreTimetable => 'Timetable';

  @override
  String get moreSettings => 'Settings';

  @override
  String get mascotLabel => 'Sela, your assistant';
}
