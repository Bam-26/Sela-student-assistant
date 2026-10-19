import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// App name, not translated.
  ///
  /// In en, this message translates to:
  /// **'Sela'**
  String get appTitle;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get tabCalendar;

  /// No description provided for @tabSomeday.
  ///
  /// In en, this message translates to:
  /// **'Someday'**
  String get tabSomeday;

  /// No description provided for @tabMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get tabMoney;

  /// No description provided for @tabMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tabMore;

  /// Sela's greeting 05:00–10:59.
  ///
  /// In en, this message translates to:
  /// **'Morning!'**
  String get greetingMorning;

  /// Sela's greeting 11:00–14:59.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon!'**
  String get greetingAfternoon;

  /// Sela's greeting 15:00–18:59.
  ///
  /// In en, this message translates to:
  /// **'Good evening!'**
  String get greetingEvening;

  /// Sela's greeting 19:00–04:59.
  ///
  /// In en, this message translates to:
  /// **'Hey, night owl.'**
  String get greetingNight;

  /// No description provided for @greetingMorningNamed.
  ///
  /// In en, this message translates to:
  /// **'Morning, {name}!'**
  String greetingMorningNamed(String name);

  /// No description provided for @greetingAfternoonNamed.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}!'**
  String greetingAfternoonNamed(String name);

  /// No description provided for @greetingEveningNamed.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}!'**
  String greetingEveningNamed(String name);

  /// No description provided for @greetingNightNamed.
  ///
  /// In en, this message translates to:
  /// **'Still up, {name}?'**
  String greetingNightNamed(String name);

  /// No description provided for @emptyToday.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned yet. Tell me what\'s on today!'**
  String get emptyToday;

  /// No description provided for @emptyCalendar.
  ///
  /// In en, this message translates to:
  /// **'Your weeks will show up here once classes are in.'**
  String get emptyCalendar;

  /// No description provided for @emptySomeday.
  ///
  /// In en, this message translates to:
  /// **'No someday plans yet. Café to try? Skill to learn?'**
  String get emptySomeday;

  /// No description provided for @emptyMoney.
  ///
  /// In en, this message translates to:
  /// **'No spending logged. Your wallet says thanks.'**
  String get emptyMoney;

  /// No description provided for @emptyNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes yet. Jot down an idea anytime.'**
  String get emptyNotes;

  /// No description provided for @emptyRules.
  ///
  /// In en, this message translates to:
  /// **'Write your habits here so I can respect them.'**
  String get emptyRules;

  /// No description provided for @emptyTimetable.
  ///
  /// In en, this message translates to:
  /// **'No classes yet. Import or add your timetable.'**
  String get emptyTimetable;

  /// No description provided for @emptySettings.
  ///
  /// In en, this message translates to:
  /// **'Settings are coming soon.'**
  String get emptySettings;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @moreNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get moreNotes;

  /// No description provided for @moreRules.
  ///
  /// In en, this message translates to:
  /// **'My Rules'**
  String get moreRules;

  /// No description provided for @moreTimetable.
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get moreTimetable;

  /// No description provided for @moreSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get moreSettings;

  /// No description provided for @mascotLabel.
  ///
  /// In en, this message translates to:
  /// **'Sela, your assistant'**
  String get mascotLabel;

  /// No description provided for @actionNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get actionNext;

  /// No description provided for @actionBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// No description provided for @actionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get actionSkip;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @onboardingProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String onboardingProgress(int step, int total);

  /// No description provided for @onbWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Hi, I\'m Sela!'**
  String get onbWelcomeTitle;

  /// No description provided for @onbWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'I find the gaps in your day and help you use them well. Let\'s set things up — it only takes a minute.'**
  String get onbWelcomeBody;

  /// No description provided for @onbStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onbStart;

  /// No description provided for @onbNameTitle.
  ///
  /// In en, this message translates to:
  /// **'What should I call you?'**
  String get onbNameTitle;

  /// No description provided for @onbNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get onbNameHint;

  /// No description provided for @onbStudyDaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Which days do you study?'**
  String get onbStudyDaysTitle;

  /// No description provided for @onbStudyDaysBody.
  ///
  /// In en, this message translates to:
  /// **'Pick every day you might have classes — Saturday too.'**
  String get onbStudyDaysBody;

  /// No description provided for @onbHoursTitle.
  ///
  /// In en, this message translates to:
  /// **'When are you usually up and about?'**
  String get onbHoursTitle;

  /// No description provided for @onbHoursBody.
  ///
  /// In en, this message translates to:
  /// **'I only look for free time inside these hours.'**
  String get onbHoursBody;

  /// No description provided for @labelFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get labelFrom;

  /// No description provided for @labelTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get labelTo;

  /// No description provided for @onbSemesterTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell me about this semester'**
  String get onbSemesterTitle;

  /// No description provided for @semesterName.
  ///
  /// In en, this message translates to:
  /// **'Semester name'**
  String get semesterName;

  /// No description provided for @semesterNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sept 2026'**
  String get semesterNameHint;

  /// No description provided for @semesterDefaultName.
  ///
  /// In en, this message translates to:
  /// **'This semester'**
  String get semesterDefaultName;

  /// No description provided for @semesterWeek1.
  ///
  /// In en, this message translates to:
  /// **'Monday of week 1'**
  String get semesterWeek1;

  /// No description provided for @semesterWeeks.
  ///
  /// In en, this message translates to:
  /// **'Number of weeks'**
  String get semesterWeeks;

  /// No description provided for @semesterBreaks.
  ///
  /// In en, this message translates to:
  /// **'Break weeks (optional)'**
  String get semesterBreaks;

  /// No description provided for @semesterBreaksHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 8, 15'**
  String get semesterBreaksHint;

  /// No description provided for @onbTimetableTitle.
  ///
  /// In en, this message translates to:
  /// **'Now, your classes'**
  String get onbTimetableTitle;

  /// No description provided for @onbTimetableBody.
  ///
  /// In en, this message translates to:
  /// **'Import the timetable from the XMUM portal, or add classes yourself.'**
  String get onbTimetableBody;

  /// No description provided for @importXmum.
  ///
  /// In en, this message translates to:
  /// **'Import XMUM timetable (.html)'**
  String get importXmum;

  /// No description provided for @addManually.
  ///
  /// In en, this message translates to:
  /// **'Add classes manually'**
  String get addManually;

  /// No description provided for @addManuallyNote.
  ///
  /// In en, this message translates to:
  /// **'Got it — I\'ll open your timetable after setup so you can add classes.'**
  String get addManuallyNote;

  /// No description provided for @importNoClasses.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t find any classes in that file.'**
  String get importNoClasses;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t open that file.'**
  String get importFailed;

  /// No description provided for @importPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Found 1 class} other{Found {count} classes}}'**
  String importPreviewTitle(int count);

  /// No description provided for @importWarnings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 part could not be read exactly — please check it.} other{{count} parts could not be read exactly — please check them.}}'**
  String importWarnings(int count);

  /// No description provided for @importConfirm.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importConfirm;

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 class imported ✓} other{{count} classes imported ✓}}'**
  String importDone(int count);

  /// No description provided for @importAddedDays.
  ///
  /// In en, this message translates to:
  /// **'{days} classes found — added {days} to your study days'**
  String importAddedDays(String days);

  /// No description provided for @weekRange.
  ///
  /// In en, this message translates to:
  /// **'Weeks {start}–{end}'**
  String weekRange(int start, int end);

  /// No description provided for @venueTbc.
  ///
  /// In en, this message translates to:
  /// **'Venue TBC'**
  String get venueTbc;

  /// No description provided for @onbBriefingTitle.
  ///
  /// In en, this message translates to:
  /// **'When should I brief you?'**
  String get onbBriefingTitle;

  /// No description provided for @onbBriefingBody.
  ///
  /// In en, this message translates to:
  /// **'A morning look at today, and an evening look at tomorrow.'**
  String get onbBriefingBody;

  /// No description provided for @briefingMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning briefing'**
  String get briefingMorning;

  /// No description provided for @briefingTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow summary'**
  String get briefingTomorrow;

  /// No description provided for @onbCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Last one: your currency'**
  String get onbCurrencyTitle;

  /// No description provided for @currencyOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get currencyOther;

  /// No description provided for @currencyCustomHint.
  ///
  /// In en, this message translates to:
  /// **'Currency code'**
  String get currencyCustomHint;

  /// No description provided for @onbFinish.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go!'**
  String get onbFinish;

  /// No description provided for @semesterSummary.
  ///
  /// In en, this message translates to:
  /// **'Starts {date} · {weeks} weeks'**
  String semesterSummary(String date, int weeks);

  /// No description provided for @semesterBreaksSummary.
  ///
  /// In en, this message translates to:
  /// **'Break weeks: {weeks}'**
  String semesterBreaksSummary(String weeks);

  /// No description provided for @semesterNone.
  ///
  /// In en, this message translates to:
  /// **'No semester yet'**
  String get semesterNone;

  /// No description provided for @semesterSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up semester'**
  String get semesterSetUp;

  /// No description provided for @semesterEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Semester'**
  String get semesterEditTitle;

  /// No description provided for @coursesTitle.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get coursesTitle;

  /// No description provided for @courseSessionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No weekly classes} =1{1 class a week} other{{count} classes a week}}'**
  String courseSessionsCount(int count);

  /// No description provided for @addCourse.
  ///
  /// In en, this message translates to:
  /// **'Add course'**
  String get addCourse;

  /// No description provided for @courseEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get courseEditTitle;

  /// No description provided for @courseCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get courseCode;

  /// No description provided for @courseTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get courseTitle;

  /// No description provided for @courseLecturer.
  ///
  /// In en, this message translates to:
  /// **'Lecturer (optional)'**
  String get courseLecturer;

  /// No description provided for @courseColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get courseColor;

  /// No description provided for @courseElective.
  ///
  /// In en, this message translates to:
  /// **'Elective'**
  String get courseElective;

  /// No description provided for @courseDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {code} and all its classes?'**
  String courseDeleteConfirm(String code);

  /// No description provided for @courseNotFound.
  ///
  /// In en, this message translates to:
  /// **'This course no longer exists.'**
  String get courseNotFound;

  /// No description provided for @sessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly classes'**
  String get sessionsTitle;

  /// No description provided for @addSession.
  ///
  /// In en, this message translates to:
  /// **'Add class'**
  String get addSession;

  /// No description provided for @sessionEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly class'**
  String get sessionEditTitle;

  /// No description provided for @labelWeekday.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get labelWeekday;

  /// No description provided for @labelStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get labelStart;

  /// No description provided for @labelEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get labelEnd;

  /// No description provided for @labelVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue (optional)'**
  String get labelVenue;

  /// No description provided for @labelWeekStart.
  ///
  /// In en, this message translates to:
  /// **'From week'**
  String get labelWeekStart;

  /// No description provided for @labelWeekEnd.
  ///
  /// In en, this message translates to:
  /// **'To week'**
  String get labelWeekEnd;

  /// No description provided for @labelDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get labelDate;

  /// No description provided for @labelNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get labelNote;

  /// No description provided for @errorEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'End must be after start.'**
  String get errorEndBeforeStart;

  /// No description provided for @errorRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get errorRequired;

  /// No description provided for @needSemesterFirst.
  ///
  /// In en, this message translates to:
  /// **'Set up your semester first.'**
  String get needSemesterFirst;

  /// No description provided for @addReplacement.
  ///
  /// In en, this message translates to:
  /// **'Add replacement class'**
  String get addReplacement;

  /// No description provided for @replacementTitle.
  ///
  /// In en, this message translates to:
  /// **'Replacement class'**
  String get replacementTitle;

  /// No description provided for @changesTitle.
  ///
  /// In en, this message translates to:
  /// **'One-off changes'**
  String get changesTitle;

  /// No description provided for @exceptionCancelled.
  ///
  /// In en, this message translates to:
  /// **'{date} · cancelled'**
  String exceptionCancelled(String date);

  /// No description provided for @exceptionMoved.
  ///
  /// In en, this message translates to:
  /// **'{date} · moved to {newDate} {time}'**
  String exceptionMoved(String date, String newDate, String time);

  /// No description provided for @exceptionRoom.
  ///
  /// In en, this message translates to:
  /// **'{date} · room {venue}'**
  String exceptionRoom(String date, String venue);

  /// No description provided for @exceptionExtra.
  ///
  /// In en, this message translates to:
  /// **'{date} {time} · replacement'**
  String exceptionExtra(String date, String time);

  /// No description provided for @occCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel this week'**
  String get occCancel;

  /// No description provided for @occMove.
  ///
  /// In en, this message translates to:
  /// **'Move this week…'**
  String get occMove;

  /// No description provided for @occRoom.
  ///
  /// In en, this message translates to:
  /// **'Change room this week…'**
  String get occRoom;

  /// No description provided for @occUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo change'**
  String get occUndo;

  /// No description provided for @occMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move this class'**
  String get occMoveTitle;

  /// No description provided for @occRoomTitle.
  ///
  /// In en, this message translates to:
  /// **'Change room'**
  String get occRoomTitle;

  /// No description provided for @occNewVenue.
  ///
  /// In en, this message translates to:
  /// **'New room'**
  String get occNewVenue;

  /// No description provided for @settingsSectionYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get settingsSectionYou;

  /// No description provided for @settingsSectionSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get settingsSectionSchedule;

  /// No description provided for @settingsSectionApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get settingsSectionApp;

  /// No description provided for @settingsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get settingsName;

  /// No description provided for @settingsNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get settingsNotSet;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageIndonesian.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Indonesia'**
  String get languageIndonesian;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsStudyDays.
  ///
  /// In en, this message translates to:
  /// **'Study days'**
  String get settingsStudyDays;

  /// No description provided for @settingsActiveHours.
  ///
  /// In en, this message translates to:
  /// **'Active hours'**
  String get settingsActiveHours;

  /// No description provided for @settingsSemester.
  ///
  /// In en, this message translates to:
  /// **'Semester & courses'**
  String get settingsSemester;

  /// No description provided for @settingsCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settingsCurrency;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
