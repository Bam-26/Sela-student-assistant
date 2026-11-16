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
  /// **'Wishlist'**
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
  /// **'Hey, night owl!'**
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

  /// Greeting from 18:00 to 20:59.
  ///
  /// In en, this message translates to:
  /// **'Good evening!'**
  String get greetingLateEvening;

  /// No description provided for @greetingLateEveningNamed.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}!'**
  String greetingLateEveningNamed(String name);

  /// No description provided for @greetingNightNamed.
  ///
  /// In en, this message translates to:
  /// **'Still up, {name}?'**
  String greetingNightNamed(String name);

  /// No description provided for @emptyToday.
  ///
  /// In en, this message translates to:
  /// **'A fresh start! What\'s on your mind today?'**
  String get emptyToday;

  /// No description provided for @emptySomeday.
  ///
  /// In en, this message translates to:
  /// **'Little wishes, big dreams. Keep them all here.'**
  String get emptySomeday;

  /// No description provided for @emptyMoney.
  ///
  /// In en, this message translates to:
  /// **'No spending logged. Your wallet says thanks!'**
  String get emptyMoney;

  /// No description provided for @emptyNotes.
  ///
  /// In en, this message translates to:
  /// **'Got a thought? Save it here before it slips away.'**
  String get emptyNotes;

  /// No description provided for @emptyTimetable.
  ///
  /// In en, this message translates to:
  /// **'No classes here yet. Let\'s add your timetable!'**
  String get emptyTimetable;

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
  /// **'Hi, I\'m Sela, your personal assistant!'**
  String get onbWelcomeTitle;

  /// No description provided for @onbWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Your time is precious. Let\'s make every little moment count.'**
  String get onbWelcomeBody;

  /// No description provided for @onbStart.
  ///
  /// In en, this message translates to:
  /// **'Let\'s set up (1 min)'**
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
  /// **'Your semester'**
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

  /// No description provided for @importXmum.
  ///
  /// In en, this message translates to:
  /// **'Import XMUM timetable (.html)'**
  String get importXmum;

  /// No description provided for @importNoClasses.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t find any classes in this file.'**
  String get importNoClasses;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t open that file. Could you try another one?'**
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

  /// No description provided for @onbRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get onbRestore;

  /// No description provided for @onbFeatureTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Your day, at a glance'**
  String get onbFeatureTodayTitle;

  /// No description provided for @onbFeatureTodayBody.
  ///
  /// In en, this message translates to:
  /// **'Your classes, plans, and free time, all in one place.'**
  String get onbFeatureTodayBody;

  /// No description provided for @onbFeatureChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Plans change? No worries!'**
  String get onbFeatureChangesTitle;

  /// No description provided for @onbFeatureChangesBody.
  ///
  /// In en, this message translates to:
  /// **'Cancelled class? Different room? I\'ll help you keep up.'**
  String get onbFeatureChangesBody;

  /// No description provided for @onbFeatureTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Just tell me!'**
  String get onbFeatureTypeTitle;

  /// No description provided for @onbFeatureTypeBody.
  ///
  /// In en, this message translates to:
  /// **'Got something to do? Type it your way, and I\'ll help organize it.'**
  String get onbFeatureTypeBody;

  /// No description provided for @onbFeatureFreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Make your free time count'**
  String get onbFeatureFreeTitle;

  /// No description provided for @onbFeatureFreeBody.
  ///
  /// In en, this message translates to:
  /// **'A little free time? I\'ll help you find something worth doing.'**
  String get onbFeatureFreeBody;

  /// No description provided for @onbReassure.
  ///
  /// In en, this message translates to:
  /// **'Free and works offline. Your data is saved on your phone.'**
  String get onbReassure;

  /// No description provided for @onbAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'A bit about you'**
  String get onbAboutTitle;

  /// No description provided for @onbNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name (optional)'**
  String get onbNameLabel;

  /// No description provided for @onbStudyDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Study days'**
  String get onbStudyDaysLabel;

  /// No description provided for @onbStudyDaysHelper.
  ///
  /// In en, this message translates to:
  /// **'Missing a day? I\'ll add it when you import your timetable.'**
  String get onbStudyDaysHelper;

  /// No description provided for @onbHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Active hours'**
  String get onbHoursLabel;

  /// No description provided for @onbHoursHelper.
  ///
  /// In en, this message translates to:
  /// **'I\'ll look for free time within these hours.'**
  String get onbHoursHelper;

  /// No description provided for @onbMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get onbMore;

  /// No description provided for @onbTimetableLabel.
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get onbTimetableLabel;

  /// No description provided for @onbAddLater.
  ///
  /// In en, this message translates to:
  /// **'Add classes later'**
  String get onbAddLater;

  /// No description provided for @onbAddLaterHint.
  ///
  /// In en, this message translates to:
  /// **'No rush! We\'ll open your timetable after setup.'**
  String get onbAddLaterHint;

  /// No description provided for @onbSkipNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onbSkipNow;

  /// No description provided for @onbChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get onbChange;

  /// No description provided for @onbCourseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 course} other{{count} courses}}'**
  String onbCourseCount(int count);

  /// No description provided for @onbClassCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 class} other{{count} classes}}'**
  String onbClassCount(int count);

  /// No description provided for @onbImportSummary.
  ///
  /// In en, this message translates to:
  /// **'{courses}, {classes}'**
  String onbImportSummary(String courses, String classes);

  /// No description provided for @onbLastTitle.
  ///
  /// In en, this message translates to:
  /// **'Last touches'**
  String get onbLastTitle;

  /// No description provided for @onbBriefingLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily briefings'**
  String get onbBriefingLabel;

  /// No description provided for @onbCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get onbCurrencyLabel;

  /// No description provided for @onbNotifWhy.
  ///
  /// In en, this message translates to:
  /// **'One last thing! Can I send you reminders and daily briefings? You can always say no.'**
  String get onbNotifWhy;

  /// No description provided for @suggestLunch.
  ///
  /// In en, this message translates to:
  /// **'Time for a lunch break?'**
  String get suggestLunch;

  /// No description provided for @suggestDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner time?'**
  String get suggestDinner;

  /// No description provided for @emptyExample1.
  ///
  /// In en, this message translates to:
  /// **'Submit report Friday'**
  String get emptyExample1;

  /// No description provided for @emptyExample2.
  ///
  /// In en, this message translates to:
  /// **'Grab 8.5'**
  String get emptyExample2;

  /// No description provided for @emptyExample3.
  ///
  /// In en, this message translates to:
  /// **'Class tomorrow at 2 in A3-204'**
  String get emptyExample3;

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

  /// No description provided for @weekLabel.
  ///
  /// In en, this message translates to:
  /// **'Week {week} · {day}'**
  String weekLabel(int week, String day);

  /// No description provided for @freeSlot.
  ///
  /// In en, this message translates to:
  /// **'Free {range} · {duration}'**
  String freeSlot(String range, String duration);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{m}m'**
  String durationMinutes(int m);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{h}h'**
  String durationHours(int h);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{h}h {m}m'**
  String durationHoursMinutes(int h, int m);

  /// Under the date on Today: how many classes differ from the regular schedule.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change today} other{{count} changes today}}'**
  String todayChanges(int count);

  /// Second line on a class ticket stub, e.g. to 13:00.
  ///
  /// In en, this message translates to:
  /// **'to {time}'**
  String classUntil(String time);

  /// No description provided for @badgeCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get badgeCancelled;

  /// No description provided for @badgeMoved.
  ///
  /// In en, this message translates to:
  /// **'Moved'**
  String get badgeMoved;

  /// No description provided for @badgeReplacement.
  ///
  /// In en, this message translates to:
  /// **'Replacement'**
  String get badgeReplacement;

  /// No description provided for @badgeRoomChanged.
  ///
  /// In en, this message translates to:
  /// **'Room changed'**
  String get badgeRoomChanged;

  /// No description provided for @movedTo.
  ///
  /// In en, this message translates to:
  /// **'Moved to {when}'**
  String movedTo(String when);

  /// No description provided for @movedFrom.
  ///
  /// In en, this message translates to:
  /// **'Moved from {when}'**
  String movedFrom(String when);

  /// No description provided for @roomChangedFrom.
  ///
  /// In en, this message translates to:
  /// **'Usually {venue}'**
  String roomChangedFrom(String venue);

  /// No description provided for @nowLabel.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get nowLabel;

  /// No description provided for @dueSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get dueSoonTitle;

  /// No description provided for @unscheduledTitle.
  ///
  /// In en, this message translates to:
  /// **'Unscheduled today'**
  String get unscheduledTitle;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dueToday;

  /// No description provided for @dueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dueTomorrow;

  /// No description provided for @dueOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get dueOverdue;

  /// No description provided for @inputHint.
  ///
  /// In en, this message translates to:
  /// **'What\'s on your mind?'**
  String get inputHint;

  /// No description provided for @itemAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add something'**
  String get itemAddTitle;

  /// No description provided for @itemEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get itemEditTitle;

  /// No description provided for @typeTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get typeTask;

  /// No description provided for @typeEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get typeEvent;

  /// No description provided for @typeNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get typeNote;

  /// No description provided for @typeSomeday.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get typeSomeday;

  /// No description provided for @labelTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get labelTitle;

  /// No description provided for @labelBody.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get labelBody;

  /// No description provided for @labelTags.
  ///
  /// In en, this message translates to:
  /// **'Tags (optional)'**
  String get labelTags;

  /// No description provided for @labelTagsHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. fyp, reading'**
  String get labelTagsHint;

  /// No description provided for @labelEstimate.
  ///
  /// In en, this message translates to:
  /// **'How long will it take?'**
  String get labelEstimate;

  /// No description provided for @estimateNone.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get estimateNone;

  /// No description provided for @labelNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get labelNoDate;

  /// No description provided for @labelSetTime.
  ///
  /// In en, this message translates to:
  /// **'At a set time'**
  String get labelSetTime;

  /// No description provided for @labelClearDate.
  ///
  /// In en, this message translates to:
  /// **'Remove date'**
  String get labelClearDate;

  /// No description provided for @errorEventNeedsTime.
  ///
  /// In en, this message translates to:
  /// **'Events need a date and start time.'**
  String get errorEventNeedsTime;

  /// No description provided for @actionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// No description provided for @actionMoveTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Move to tomorrow'**
  String get actionMoveTomorrow;

  /// No description provided for @actionMoveSomeday.
  ///
  /// In en, this message translates to:
  /// **'Move to Wishlist'**
  String get actionMoveSomeday;

  /// No description provided for @actionMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get actionMarkDone;

  /// No description provided for @actionMarkUndone.
  ///
  /// In en, this message translates to:
  /// **'Mark not done'**
  String get actionMarkUndone;

  /// No description provided for @msgMovedTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Moved to tomorrow'**
  String get msgMovedTomorrow;

  /// No description provided for @msgMovedSomeday.
  ///
  /// In en, this message translates to:
  /// **'Saved to your wishlist'**
  String get msgMovedSomeday;

  /// No description provided for @msgDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get msgDeleted;

  /// No description provided for @emptyTodayAction.
  ///
  /// In en, this message translates to:
  /// **'Add something'**
  String get emptyTodayAction;

  /// No description provided for @somedayPromoteHelp.
  ///
  /// In en, this message translates to:
  /// **'When do you want to do it?'**
  String get somedayPromoteHelp;

  /// No description provided for @somedayPromoted.
  ///
  /// In en, this message translates to:
  /// **'Now a task for {date}'**
  String somedayPromoted(String date);

  /// No description provided for @notesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes or #tag'**
  String get notesSearchHint;

  /// No description provided for @notesNoResults.
  ///
  /// In en, this message translates to:
  /// **'Hmm, no matching notes. Try another search?'**
  String get notesNoResults;

  /// No description provided for @noteNew.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get noteNew;

  /// No description provided for @notePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get notePreview;

  /// No description provided for @noteWrite.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get noteWrite;

  /// No description provided for @noteBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Write here — markdown works'**
  String get noteBodyHint;

  /// No description provided for @noteUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get noteUntitled;

  /// No description provided for @noteDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this note?'**
  String get noteDeleteConfirm;

  /// No description provided for @noteEmptyPreview.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show just yet.'**
  String get noteEmptyPreview;

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @calendarWeekMode.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get calendarWeekMode;

  /// No description provided for @calendarMonthMode.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get calendarMonthMode;

  /// No description provided for @calendarToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendarToday;

  /// No description provided for @calendarAllDays.
  ///
  /// In en, this message translates to:
  /// **'All days'**
  String get calendarAllDays;

  /// No description provided for @calendarWeekNumber.
  ///
  /// In en, this message translates to:
  /// **'Week {week}'**
  String calendarWeekNumber(int week);

  /// No description provided for @calendarBreakWeek.
  ///
  /// In en, this message translates to:
  /// **'Break week'**
  String get calendarBreakWeek;

  /// No description provided for @calendarMoreDots.
  ///
  /// In en, this message translates to:
  /// **'+{count}'**
  String calendarMoreDots(int count);

  /// No description provided for @calendarDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get calendarDeadline;

  /// No description provided for @calendarWeekGutter.
  ///
  /// In en, this message translates to:
  /// **'Wk'**
  String get calendarWeekGutter;

  /// No description provided for @dayNothingPlanned.
  ///
  /// In en, this message translates to:
  /// **'Nothing on the calendar. Enjoy the breathing room!'**
  String get dayNothingPlanned;

  /// No description provided for @dayDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Due this day'**
  String get dayDueTitle;

  /// No description provided for @inputUnderstood.
  ///
  /// In en, this message translates to:
  /// **'What I understood'**
  String get inputUnderstood;

  /// No description provided for @previewAdd.
  ///
  /// In en, this message translates to:
  /// **'+ Add'**
  String get previewAdd;

  /// No description provided for @previewPastToday.
  ///
  /// In en, this message translates to:
  /// **'{time} today has already passed'**
  String previewPastToday(String time);

  /// No description provided for @previewPastDay.
  ///
  /// In en, this message translates to:
  /// **'That day has already passed'**
  String get previewPastDay;

  /// No description provided for @previewFieldDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get previewFieldDue;

  /// No description provided for @previewFieldTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get previewFieldTime;

  /// No description provided for @previewFieldClass.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get previewFieldClass;

  /// No description provided for @previewFieldEstimate.
  ///
  /// In en, this message translates to:
  /// **'Takes'**
  String get previewFieldEstimate;

  /// No description provided for @previewFieldPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get previewFieldPrice;

  /// No description provided for @previewFieldLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get previewFieldLink;

  /// No description provided for @inputNotUnderstood.
  ///
  /// In en, this message translates to:
  /// **'I\'m not quite sure what you meant, so I\'ll save it as a task for now.'**
  String get inputNotUnderstood;

  /// No description provided for @inputThinking.
  ///
  /// In en, this message translates to:
  /// **'Let me figure that out…'**
  String get inputThinking;

  /// No description provided for @inputViaAi.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get inputViaAi;

  /// No description provided for @inputClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get inputClose;

  /// No description provided for @inputSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get inputSend;

  /// No description provided for @inputSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved · {what}'**
  String inputSaved(String what);

  /// No description provided for @typeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get typeExpense;

  /// No description provided for @typeClassExtra.
  ///
  /// In en, this message translates to:
  /// **'Replacement class'**
  String get typeClassExtra;

  /// No description provided for @typeClassCancel.
  ///
  /// In en, this message translates to:
  /// **'Class cancelled'**
  String get typeClassCancel;

  /// No description provided for @chipNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get chipNoDate;

  /// No description provided for @chipAddTime.
  ///
  /// In en, this message translates to:
  /// **'Add time'**
  String get chipAddTime;

  /// No description provided for @chipAddVenue.
  ///
  /// In en, this message translates to:
  /// **'Add place'**
  String get chipAddVenue;

  /// No description provided for @chipPickCourse.
  ///
  /// In en, this message translates to:
  /// **'Pick course'**
  String get chipPickCourse;

  /// No description provided for @chipNoCourse.
  ///
  /// In en, this message translates to:
  /// **'No course'**
  String get chipNoCourse;

  /// No description provided for @chipAddAmount.
  ///
  /// In en, this message translates to:
  /// **'Add amount'**
  String get chipAddAmount;

  /// No description provided for @chipNextClass.
  ///
  /// In en, this message translates to:
  /// **'Next class'**
  String get chipNextClass;

  /// No description provided for @chipEstimate.
  ///
  /// In en, this message translates to:
  /// **'~{duration}'**
  String chipEstimate(String duration);

  /// No description provided for @labelPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get labelPlace;

  /// No description provided for @labelAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get labelAmount;

  /// No description provided for @labelCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get labelCategory;

  /// No description provided for @labelType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get labelType;

  /// No description provided for @categoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get categoryFood;

  /// No description provided for @categoryTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get categoryTransport;

  /// No description provided for @categoryShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get categoryShopping;

  /// No description provided for @categoryBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get categoryBills;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @problemNeedsTitle.
  ///
  /// In en, this message translates to:
  /// **'What should we call it?'**
  String get problemNeedsTitle;

  /// No description provided for @problemNeedsTime.
  ///
  /// In en, this message translates to:
  /// **'When should it happen?'**
  String get problemNeedsTime;

  /// No description provided for @problemNeedsAmount.
  ///
  /// In en, this message translates to:
  /// **'How much did you spend?'**
  String get problemNeedsAmount;

  /// No description provided for @problemNeedsCourse.
  ///
  /// In en, this message translates to:
  /// **'Which course is this for?'**
  String get problemNeedsCourse;

  /// No description provided for @problemNoClass.
  ///
  /// In en, this message translates to:
  /// **'Hmm, I couldn\'t find that class on this day.'**
  String get problemNoClass;

  /// No description provided for @settingsSectionAi.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get settingsSectionAi;

  /// No description provided for @settingsAiToggle.
  ///
  /// In en, this message translates to:
  /// **'Ask AI when Sela isn\'t sure'**
  String get settingsAiToggle;

  /// No description provided for @aiStatusNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'No AI yet — add a key in AI & Voice'**
  String get aiStatusNotConfigured;

  /// No description provided for @aiStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready — AI helps with tricky lines'**
  String get aiStatusReady;

  /// No description provided for @aiStatusOff.
  ///
  /// In en, this message translates to:
  /// **'Off — Sela only uses the offline parser'**
  String get aiStatusOff;

  /// No description provided for @rulesIntro.
  ///
  /// In en, this message translates to:
  /// **'Write one habit per line. A ✓ shows what Sela understood.'**
  String get rulesIntro;

  /// No description provided for @rulesPrefill.
  ///
  /// In en, this message translates to:
  /// **'- Paper/report writing needs at least 2 hours, otherwise focus breaks.\n- If a gap is only 1 hour, don\'t suggest eating.\n- No study suggestions after 22:00.\n'**
  String get rulesPrefill;

  /// No description provided for @rulesHint.
  ///
  /// In en, this message translates to:
  /// **'- Coding needs at least 90 minutes'**
  String get rulesHint;

  /// No description provided for @rulesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get rulesEdit;

  /// No description provided for @rulesPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get rulesPreview;

  /// No description provided for @rulesEmptyPreview.
  ///
  /// In en, this message translates to:
  /// **'No rules yet. Add a few to help me know your routine.'**
  String get rulesEmptyPreview;

  /// No description provided for @rulesUnderstoodCount.
  ///
  /// In en, this message translates to:
  /// **'Sela understood {count} of {total} lines'**
  String rulesUnderstoodCount(int count, int total);

  /// No description provided for @ruleMinBlock.
  ///
  /// In en, this message translates to:
  /// **'Min {duration} for: {keywords}'**
  String ruleMinBlock(String duration, String keywords);

  /// No description provided for @ruleNoMealUnder.
  ///
  /// In en, this message translates to:
  /// **'No meal ideas in gaps under {duration}'**
  String ruleNoMealUnder(String duration);

  /// No description provided for @ruleQuietAfter.
  ///
  /// In en, this message translates to:
  /// **'No study suggestions after {time}'**
  String ruleQuietAfter(String time);

  /// No description provided for @ruleQuietBefore.
  ///
  /// In en, this message translates to:
  /// **'No study suggestions before {time}'**
  String ruleQuietBefore(String time);

  /// No description provided for @suggestDoTaskLead.
  ///
  /// In en, this message translates to:
  /// **'How about working on'**
  String get suggestDoTaskLead;

  /// No description provided for @suggestSomedayLead.
  ///
  /// In en, this message translates to:
  /// **'Feel like trying'**
  String get suggestSomedayLead;

  /// No description provided for @suggestDoTask.
  ///
  /// In en, this message translates to:
  /// **'How about working on {title}?'**
  String suggestDoTask(String title);

  /// No description provided for @suggestSomeday.
  ///
  /// In en, this message translates to:
  /// **'Feel like trying {title}?'**
  String suggestSomeday(String title);

  /// No description provided for @suggestRest.
  ///
  /// In en, this message translates to:
  /// **'Take a short breather.'**
  String get suggestRest;

  /// No description provided for @reasonOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get reasonOverdue;

  /// No description provided for @reasonDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get reasonDueToday;

  /// No description provided for @reasonDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow'**
  String get reasonDueTomorrow;

  /// No description provided for @reasonDueInDays.
  ///
  /// In en, this message translates to:
  /// **'Due in {days} days'**
  String reasonDueInDays(int days);

  /// No description provided for @reasonNoDueDate.
  ///
  /// In en, this message translates to:
  /// **'No deadline'**
  String get reasonNoDueDate;

  /// No description provided for @reasonSomeday.
  ///
  /// In en, this message translates to:
  /// **'From your wishlist'**
  String get reasonSomeday;

  /// No description provided for @reasonMealTime.
  ///
  /// In en, this message translates to:
  /// **'Meal time'**
  String get reasonMealTime;

  /// No description provided for @reasonBreather.
  ///
  /// In en, this message translates to:
  /// **'Short gap'**
  String get reasonBreather;

  /// No description provided for @suggestPutHere.
  ///
  /// In en, this message translates to:
  /// **'Put it here'**
  String get suggestPutHere;

  /// No description provided for @suggestLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get suggestLater;

  /// No description provided for @suggestDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get suggestDismiss;

  /// No description provided for @suggestGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get suggestGotIt;

  /// No description provided for @suggestNext.
  ///
  /// In en, this message translates to:
  /// **'Next suggestion'**
  String get suggestNext;

  /// No description provided for @suggestMoved.
  ///
  /// In en, this message translates to:
  /// **'{title} is now at {time}'**
  String suggestMoved(String title, String time);

  /// No description provided for @ruleNoMealUpTo.
  ///
  /// In en, this message translates to:
  /// **'No meal ideas in gaps of {duration} or less'**
  String ruleNoMealUpTo(String duration);

  /// No description provided for @closeDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Close the day'**
  String get closeDayTitle;

  /// No description provided for @closeDayTasks.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get closeDayTasks;

  /// No description provided for @closeDayNoTasks.
  ///
  /// In en, this message translates to:
  /// **'Nothing on your list today. Enjoy the quiet!'**
  String get closeDayNoTasks;

  /// No description provided for @closeDayMoveAll.
  ///
  /// In en, this message translates to:
  /// **'Move unfinished to tomorrow'**
  String get closeDayMoveAll;

  /// No description provided for @closeDayMoved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Moved 1 task to tomorrow} other{Moved {count} tasks to tomorrow}}'**
  String closeDayMoved(int count);

  /// No description provided for @closeDaySpendTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending today'**
  String get closeDaySpendTitle;

  /// No description provided for @closeDaySpendField.
  ///
  /// In en, this message translates to:
  /// **'Add spending'**
  String get closeDaySpendField;

  /// No description provided for @closeDaySpendHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. coffee 8.5'**
  String get closeDaySpendHint;

  /// No description provided for @closeDaySpendMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String closeDaySpendMore(int count);

  /// No description provided for @closeDayTomorrowOn.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow · {date}'**
  String closeDayTomorrowOn(String date);

  /// No description provided for @closeDayAllDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get closeDayAllDay;

  /// No description provided for @closeDaySeeTomorrow.
  ///
  /// In en, this message translates to:
  /// **'See tomorrow'**
  String get closeDaySeeTomorrow;

  /// No description provided for @closeDayFreeTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Free day tomorrow. Rest up!'**
  String get closeDayFreeTomorrow;

  /// No description provided for @closeDayDone.
  ///
  /// In en, this message translates to:
  /// **'Good night. Rest well!'**
  String get closeDayDone;

  /// No description provided for @settingsSectionNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsSectionNotifications;

  /// No description provided for @settingsClassReminder.
  ///
  /// In en, this message translates to:
  /// **'Class reminder'**
  String get settingsClassReminder;

  /// No description provided for @reminderOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get reminderOff;

  /// No description provided for @reminderMinutesBefore.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min before'**
  String reminderMinutesBefore(int minutes);

  /// No description provided for @notifPermissionOn.
  ///
  /// In en, this message translates to:
  /// **'Notifications are on'**
  String get notifPermissionOn;

  /// No description provided for @notifPermissionOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get notifPermissionOff;

  /// No description provided for @notifPermissionHint.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications so I can send you reminders and briefings.'**
  String get notifPermissionHint;

  /// No description provided for @notifPermissionAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get notifPermissionAllow;

  /// No description provided for @moneyToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get moneyToday;

  /// No description provided for @moneyWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get moneyWeek;

  /// No description provided for @moneyMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get moneyMonth;

  /// No description provided for @moneyByCategory.
  ///
  /// In en, this message translates to:
  /// **'This month by category'**
  String get moneyByCategory;

  /// No description provided for @moneyNoCategory.
  ///
  /// In en, this message translates to:
  /// **'No spending recorded this month.'**
  String get moneyNoCategory;

  /// No description provided for @moneyAdd.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get moneyAdd;

  /// No description provided for @moneyNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New expense'**
  String get moneyNewTitle;

  /// No description provided for @moneyEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get moneyEditTitle;

  /// No description provided for @moneyAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get moneyAmount;

  /// No description provided for @moneyNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get moneyNote;

  /// No description provided for @moneyDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get moneyDate;

  /// No description provided for @moneyAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above 0.'**
  String get moneyAmountInvalid;

  /// No description provided for @moneyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted'**
  String get moneyDeleted;

  /// No description provided for @dayToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dayToday;

  /// No description provided for @dayYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dayYesterday;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Hmm, I couldn\'t load this. Try again in a moment.'**
  String get loadError;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @settingsCourses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get settingsCourses;

  /// No description provided for @settingsSectionData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get settingsSectionData;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get backupExport;

  /// No description provided for @backupExportHint.
  ///
  /// In en, this message translates to:
  /// **'Save everything as a JSON file'**
  String get backupExportHint;

  /// No description provided for @backupImport.
  ///
  /// In en, this message translates to:
  /// **'Import backup'**
  String get backupImport;

  /// No description provided for @backupImportHint.
  ///
  /// In en, this message translates to:
  /// **'Replace everything with a backup file'**
  String get backupImportHint;

  /// No description provided for @backupImportConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace all data?'**
  String get backupImportConfirmTitle;

  /// No description provided for @backupImportConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Restoring this backup will replace everything currently in Sela. This can\'t be undone.'**
  String get backupImportConfirmBody;

  /// No description provided for @backupImportAction.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get backupImportAction;

  /// No description provided for @backupImported.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get backupImported;

  /// No description provided for @backupInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file doesn\'t look like a Sela backup.'**
  String get backupInvalid;

  /// No description provided for @backupExported.
  ///
  /// In en, this message translates to:
  /// **'Backup ready'**
  String get backupExported;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get backupFailed;

  /// No description provided for @resetData.
  ///
  /// In en, this message translates to:
  /// **'Reset all data'**
  String get resetData;

  /// No description provided for @resetHint.
  ///
  /// In en, this message translates to:
  /// **'Delete everything and start over'**
  String get resetHint;

  /// No description provided for @resetConfirm1Title.
  ///
  /// In en, this message translates to:
  /// **'Reset all data?'**
  String get resetConfirm1Title;

  /// No description provided for @resetConfirm1Body.
  ///
  /// In en, this message translates to:
  /// **'Your tasks, notes, timetable, spending, rules and settings will be deleted.'**
  String get resetConfirm1Body;

  /// No description provided for @resetConfirm2Title.
  ///
  /// In en, this message translates to:
  /// **'Are you really sure?'**
  String get resetConfirm2Title;

  /// No description provided for @resetConfirm2Body.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone. Export a backup first if you might need it.'**
  String get resetConfirm2Body;

  /// No description provided for @resetAction.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetAction;

  /// No description provided for @resetConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Yes, delete everything'**
  String get resetConfirmAction;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSectionAbout;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get aboutLicenses;

  /// No description provided for @aboutTagline.
  ///
  /// In en, this message translates to:
  /// **'Making the most of your little moments.'**
  String get aboutTagline;

  /// No description provided for @settingsAiHint.
  ///
  /// In en, this message translates to:
  /// **'I can understand most things offline. AI helps when I\'m not quite sure what you mean.'**
  String get settingsAiHint;

  /// No description provided for @semesterWeeksFewer.
  ///
  /// In en, this message translates to:
  /// **'Fewer weeks'**
  String get semesterWeeksFewer;

  /// No description provided for @semesterWeeksMore.
  ///
  /// In en, this message translates to:
  /// **'More weeks'**
  String get semesterWeeksMore;

  /// No description provided for @a11yToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get a11yToday;

  /// No description provided for @a11yDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get a11yDone;

  /// No description provided for @a11yDayItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing planned} =1{1 item} other{{count} items}}'**
  String a11yDayItems(int count);

  /// No description provided for @wishAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a wish'**
  String get wishAdd;

  /// No description provided for @wishFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get wishFilterAll;

  /// No description provided for @wishFilterThings.
  ///
  /// In en, this message translates to:
  /// **'Things'**
  String get wishFilterThings;

  /// No description provided for @wishFilterActivities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get wishFilterActivities;

  /// No description provided for @wishKindThing.
  ///
  /// In en, this message translates to:
  /// **'Thing'**
  String get wishKindThing;

  /// No description provided for @wishKindActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get wishKindActivity;

  /// No description provided for @wishThingsTotal.
  ///
  /// In en, this message translates to:
  /// **'Things total: {amount}'**
  String wishThingsTotal(String amount);

  /// No description provided for @wishBoughtAction.
  ///
  /// In en, this message translates to:
  /// **'Bought'**
  String get wishBoughtAction;

  /// No description provided for @wishPlanAction.
  ///
  /// In en, this message translates to:
  /// **'Plan it'**
  String get wishPlanAction;

  /// No description provided for @wishBoughtSection.
  ///
  /// In en, this message translates to:
  /// **'Bought'**
  String get wishBoughtSection;

  /// No description provided for @wishNotBought.
  ///
  /// In en, this message translates to:
  /// **'Not bought'**
  String get wishNotBought;

  /// No description provided for @wishStar.
  ///
  /// In en, this message translates to:
  /// **'Want this most'**
  String get wishStar;

  /// No description provided for @wishUnstar.
  ///
  /// In en, this message translates to:
  /// **'Remove star'**
  String get wishUnstar;

  /// No description provided for @wishDeleted.
  ///
  /// In en, this message translates to:
  /// **'Removed from your wishlist'**
  String get wishDeleted;

  /// No description provided for @wishBoughtTitle.
  ///
  /// In en, this message translates to:
  /// **'Bought {title}?'**
  String wishBoughtTitle(String title);

  /// No description provided for @wishBoughtBody.
  ///
  /// In en, this message translates to:
  /// **'Want me to log this as an expense?'**
  String get wishBoughtBody;

  /// No description provided for @wishBoughtBodyPrice.
  ///
  /// In en, this message translates to:
  /// **'Want to log {amount} as an expense?'**
  String wishBoughtBodyPrice(String amount);

  /// No description provided for @wishLogExpense.
  ///
  /// In en, this message translates to:
  /// **'Log expense'**
  String get wishLogExpense;

  /// No description provided for @wishJustMark.
  ///
  /// In en, this message translates to:
  /// **'Just mark bought'**
  String get wishJustMark;

  /// No description provided for @wishMarkedBought.
  ///
  /// In en, this message translates to:
  /// **'Marked as bought'**
  String get wishMarkedBought;

  /// No description provided for @wishNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New wish'**
  String get wishNewTitle;

  /// No description provided for @wishEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit wish'**
  String get wishEditTitle;

  /// No description provided for @wishPrice.
  ///
  /// In en, this message translates to:
  /// **'Price (optional)'**
  String get wishPrice;

  /// No description provided for @wishPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'That amount doesn\'t look right. Try 350 or 12.50.'**
  String get wishPriceInvalid;

  /// No description provided for @wishLink.
  ///
  /// In en, this message translates to:
  /// **'Link (optional)'**
  String get wishLink;

  /// No description provided for @wishLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look like a web link.'**
  String get wishLinkInvalid;

  /// No description provided for @wishLinkOpen.
  ///
  /// In en, this message translates to:
  /// **'Open link'**
  String get wishLinkOpen;

  /// No description provided for @wishLinkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open that link.'**
  String get wishLinkOpenFailed;

  /// No description provided for @wishNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get wishNote;

  /// No description provided for @wishPlace.
  ///
  /// In en, this message translates to:
  /// **'Place (optional)'**
  String get wishPlace;

  /// No description provided for @wishDuration.
  ///
  /// In en, this message translates to:
  /// **'How long?'**
  String get wishDuration;

  /// No description provided for @wishExample1.
  ///
  /// In en, this message translates to:
  /// **'Want to buy keyboard RM350'**
  String get wishExample1;

  /// No description provided for @wishExample2.
  ///
  /// In en, this message translates to:
  /// **'Want to try Cafe Y'**
  String get wishExample2;

  /// No description provided for @wishPlanTimeHelp.
  ///
  /// In en, this message translates to:
  /// **'What time?'**
  String get wishPlanTimeHelp;

  /// No description provided for @wishNoTime.
  ///
  /// In en, this message translates to:
  /// **'No set time'**
  String get wishNoTime;

  /// No description provided for @wishPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned for {date} at {time}'**
  String wishPlanned(String date, String time);

  /// No description provided for @onbPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy matters, too.'**
  String get onbPrivacyTitle;

  /// No description provided for @onbMorningHelp.
  ///
  /// In en, this message translates to:
  /// **'Morning briefing: your classes, changes, and deadlines for the day.'**
  String get onbMorningHelp;

  /// No description provided for @onbTomorrowHelp.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow summary: a quick look at tomorrow, sent the night before.'**
  String get onbTomorrowHelp;

  /// No description provided for @onbInspirationLabel.
  ///
  /// In en, this message translates to:
  /// **'A little something each day'**
  String get onbInspirationLabel;

  /// No description provided for @inspirationHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown on your Today page. One a day, and it stays until midnight.'**
  String get inspirationHelp;

  /// No description provided for @inspirationQuote.
  ///
  /// In en, this message translates to:
  /// **'Quote'**
  String get inspirationQuote;

  /// No description provided for @inspirationVerse.
  ///
  /// In en, this message translates to:
  /// **'Bible verse'**
  String get inspirationVerse;

  /// No description provided for @inspirationMix.
  ///
  /// In en, this message translates to:
  /// **'Mix'**
  String get inspirationMix;

  /// No description provided for @inspirationNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get inspirationNone;

  /// No description provided for @inspirationZenCredit.
  ///
  /// In en, this message translates to:
  /// **'via ZenQuotes'**
  String get inspirationZenCredit;

  /// No description provided for @settingsInspiration.
  ///
  /// In en, this message translates to:
  /// **'Daily inspiration'**
  String get settingsInspiration;

  /// No description provided for @typeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get typeIncome;

  /// No description provided for @moneyNewIncomeTitle.
  ///
  /// In en, this message translates to:
  /// **'New income'**
  String get moneyNewIncomeTitle;

  /// No description provided for @moneyEditIncomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit income'**
  String get moneyEditIncomeTitle;

  /// No description provided for @moneyIncomeDeleted.
  ///
  /// In en, this message translates to:
  /// **'Income deleted'**
  String get moneyIncomeDeleted;

  /// No description provided for @problemNeedsIncomeAmount.
  ///
  /// In en, this message translates to:
  /// **'How much did you get?'**
  String get problemNeedsIncomeAmount;

  /// No description provided for @moneyIncomeMonth.
  ///
  /// In en, this message translates to:
  /// **'Income this month: {amount}'**
  String moneyIncomeMonth(String amount);

  /// No description provided for @settingsAiVoice.
  ///
  /// In en, this message translates to:
  /// **'AI & Voice'**
  String get settingsAiVoice;

  /// No description provided for @settingsAiVoiceSub.
  ///
  /// In en, this message translates to:
  /// **'Use your own Gemini, OpenAI or ElevenLabs keys'**
  String get settingsAiVoiceSub;

  /// No description provided for @aiVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'AI & Voice'**
  String get aiVoiceTitle;

  /// No description provided for @aiVoiceIntro.
  ///
  /// In en, this message translates to:
  /// **'Sela works without these. Add your own keys to make her smarter. Keys stay on this phone.'**
  String get aiVoiceIntro;

  /// No description provided for @aiVoiceRightNow.
  ///
  /// In en, this message translates to:
  /// **'Right now'**
  String get aiVoiceRightNow;

  /// No description provided for @aiVoiceTyping.
  ///
  /// In en, this message translates to:
  /// **'Typing'**
  String get aiVoiceTyping;

  /// No description provided for @aiVoiceTypingWith.
  ///
  /// In en, this message translates to:
  /// **'Sela + {name} when unsure'**
  String aiVoiceTypingWith(String name);

  /// No description provided for @aiVoiceTypingLocal.
  ///
  /// In en, this message translates to:
  /// **'Sela reads it herself'**
  String get aiVoiceTypingLocal;

  /// No description provided for @aiVoiceOfflineSelaAlone.
  ///
  /// In en, this message translates to:
  /// **'Offline: Sela alone'**
  String get aiVoiceOfflineSelaAlone;

  /// No description provided for @aiVoiceWorksOffline.
  ///
  /// In en, this message translates to:
  /// **'Works offline'**
  String get aiVoiceWorksOffline;

  /// No description provided for @aiVoiceVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get aiVoiceVoice;

  /// No description provided for @aiVoicePhone.
  ///
  /// In en, this message translates to:
  /// **'Your phone\'s speech'**
  String get aiVoicePhone;

  /// No description provided for @aiVoicePhoneBackup.
  ///
  /// In en, this message translates to:
  /// **'Phone speech as backup'**
  String get aiVoicePhoneBackup;

  /// No description provided for @aiVoicePhoneOffline.
  ///
  /// In en, this message translates to:
  /// **'Works offline with a language pack'**
  String get aiVoicePhoneOffline;

  /// No description provided for @aiVoiceSmarter.
  ///
  /// In en, this message translates to:
  /// **'Make her smarter'**
  String get aiVoiceSmarter;

  /// No description provided for @aiVoiceTextAi.
  ///
  /// In en, this message translates to:
  /// **'Text AI'**
  String get aiVoiceTextAi;

  /// No description provided for @aiVoiceVoiceAi.
  ///
  /// In en, this message translates to:
  /// **'Voice AI'**
  String get aiVoiceVoiceAi;

  /// No description provided for @aiVoiceNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get aiVoiceNotSet;

  /// No description provided for @aiVoiceTextHint.
  ///
  /// In en, this message translates to:
  /// **'Gemini, OpenAI, Claude or your own'**
  String get aiVoiceTextHint;

  /// No description provided for @aiVoiceVoiceHint.
  ///
  /// In en, this message translates to:
  /// **'ElevenLabs, OpenAI, Groq or your own'**
  String get aiVoiceVoiceHint;

  /// No description provided for @aiVoiceAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get aiVoiceAdd;

  /// No description provided for @aiVoiceFix.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get aiVoiceFix;

  /// No description provided for @aiVoiceChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get aiVoiceChange;

  /// No description provided for @aiStampNeedsKey.
  ///
  /// In en, this message translates to:
  /// **'Needs a key'**
  String get aiStampNeedsKey;

  /// No description provided for @aiStampActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get aiStampActive;

  /// No description provided for @aiVoiceFooter.
  ///
  /// In en, this message translates to:
  /// **'Verses and quotes come from Sela, no key needed.'**
  String get aiVoiceFooter;

  /// No description provided for @aiPickTextSub.
  ///
  /// In en, this message translates to:
  /// **'One at a time. If it fails, Sela reads it herself.'**
  String get aiPickTextSub;

  /// No description provided for @aiPickSelaOnly.
  ///
  /// In en, this message translates to:
  /// **'Sela only'**
  String get aiPickSelaOnly;

  /// No description provided for @aiPickVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice engine'**
  String get aiPickVoiceTitle;

  /// No description provided for @aiPickVoiceSub.
  ///
  /// In en, this message translates to:
  /// **'One at a time. If it fails, Sela uses your phone.'**
  String get aiPickVoiceSub;

  /// No description provided for @aiGroupNoKey.
  ///
  /// In en, this message translates to:
  /// **'No key needed'**
  String get aiGroupNoKey;

  /// No description provided for @aiGroupYourKey.
  ///
  /// In en, this message translates to:
  /// **'Your key'**
  String get aiGroupYourKey;

  /// No description provided for @aiTagKeySet.
  ///
  /// In en, this message translates to:
  /// **'Key set'**
  String get aiTagKeySet;

  /// No description provided for @aiTagNoKey.
  ///
  /// In en, this message translates to:
  /// **'No key'**
  String get aiTagNoKey;

  /// No description provided for @aiProvGemini.
  ///
  /// In en, this message translates to:
  /// **'Free key from Google AI Studio'**
  String get aiProvGemini;

  /// No description provided for @aiProvOpenAi.
  ///
  /// In en, this message translates to:
  /// **'GPT models'**
  String get aiProvOpenAi;

  /// No description provided for @aiProvClaude.
  ///
  /// In en, this message translates to:
  /// **'Anthropic Claude'**
  String get aiProvClaude;

  /// No description provided for @aiProvOpenRouter.
  ///
  /// In en, this message translates to:
  /// **'One key, many models'**
  String get aiProvOpenRouter;

  /// No description provided for @aiProvCustom.
  ///
  /// In en, this message translates to:
  /// **'Any OpenAI-compatible address'**
  String get aiProvCustom;

  /// No description provided for @aiProvElevenLabs.
  ///
  /// In en, this message translates to:
  /// **'Best for mixed Indonesian and English'**
  String get aiProvElevenLabs;

  /// No description provided for @aiProvOpenAiVoice.
  ///
  /// In en, this message translates to:
  /// **'Whisper and GPT transcription'**
  String get aiProvOpenAiVoice;

  /// No description provided for @aiProvGroq.
  ///
  /// In en, this message translates to:
  /// **'Very fast Whisper'**
  String get aiProvGroq;

  /// No description provided for @aiProvGeminiAudio.
  ///
  /// In en, this message translates to:
  /// **'Uses your Gemini key'**
  String get aiProvGeminiAudio;

  /// No description provided for @aiKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} key'**
  String aiKeyTitle(String name);

  /// No description provided for @aiKeyCustomTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom engine'**
  String get aiKeyCustomTitle;

  /// No description provided for @aiKeyGet.
  ///
  /// In en, this message translates to:
  /// **'Get a {name} key'**
  String aiKeyGet(String name);

  /// No description provided for @aiKeyStartFrom.
  ///
  /// In en, this message translates to:
  /// **'Start from'**
  String get aiKeyStartFrom;

  /// No description provided for @aiKeyBaseUrl.
  ///
  /// In en, this message translates to:
  /// **'Base URL'**
  String get aiKeyBaseUrl;

  /// No description provided for @aiKeyModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get aiKeyModel;

  /// No description provided for @aiKeyField.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get aiKeyField;

  /// No description provided for @aiKeyFieldOptional.
  ///
  /// In en, this message translates to:
  /// **'API key (optional)'**
  String get aiKeyFieldOptional;

  /// No description provided for @aiKeySavedHint.
  ///
  /// In en, this message translates to:
  /// **'A key is saved. Paste a new one to replace it.'**
  String get aiKeySavedHint;

  /// No description provided for @aiKeyShow.
  ///
  /// In en, this message translates to:
  /// **'Show key'**
  String get aiKeyShow;

  /// No description provided for @aiKeyHide.
  ///
  /// In en, this message translates to:
  /// **'Hide key'**
  String get aiKeyHide;

  /// No description provided for @aiKeyPrivacyText.
  ///
  /// In en, this message translates to:
  /// **'Lines Sela can\'t read go to {name} under your account. The key is saved encrypted on this phone, never in backups.'**
  String aiKeyPrivacyText(String name);

  /// No description provided for @aiKeyPrivacyVoice.
  ///
  /// In en, this message translates to:
  /// **'Your voice goes to {name} under your account. The key is saved encrypted on this phone, never in backups.'**
  String aiKeyPrivacyVoice(String name);

  /// No description provided for @aiKeyRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove key'**
  String get aiKeyRemove;

  /// No description provided for @aiKeyNeedsKey.
  ///
  /// In en, this message translates to:
  /// **'Paste your key first.'**
  String get aiKeyNeedsKey;

  /// No description provided for @aiKeyNeedsUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter an address that starts with http:// or https://.'**
  String get aiKeyNeedsUrl;

  /// No description provided for @aiKeyNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The key couldn\'t be saved on this phone.'**
  String get aiKeyNotSaved;

  /// No description provided for @aiKeyTest.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get aiKeyTest;

  /// No description provided for @aiKeyTesting.
  ///
  /// In en, this message translates to:
  /// **'Testing…'**
  String get aiKeyTesting;

  /// No description provided for @aiKeyTestOk.
  ///
  /// In en, this message translates to:
  /// **'Key works'**
  String get aiKeyTestOk;

  /// No description provided for @aiKeyTestInvalid.
  ///
  /// In en, this message translates to:
  /// **'Key was rejected'**
  String get aiKeyTestInvalid;

  /// No description provided for @aiKeyTestUsedUp.
  ///
  /// In en, this message translates to:
  /// **'Quota used up'**
  String get aiKeyTestUsedUp;

  /// No description provided for @aiKeyTestFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach {name}'**
  String aiKeyTestFailed(String name);

  /// No description provided for @aiStampKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Key invalid'**
  String get aiStampKeyInvalid;

  /// No description provided for @aiStampUsedUp.
  ///
  /// In en, this message translates to:
  /// **'Used up'**
  String get aiStampUsedUp;

  /// No description provided for @aiUsageToday.
  ///
  /// In en, this message translates to:
  /// **'Today · {count} requests'**
  String aiUsageToday(int count);

  /// No description provided for @aiNowKeyRejected.
  ///
  /// In en, this message translates to:
  /// **'{name} key was rejected'**
  String aiNowKeyRejected(String name);

  /// No description provided for @aiNowUsedUp.
  ///
  /// In en, this message translates to:
  /// **'{name} is used up for now'**
  String aiNowUsedUp(String name);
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
