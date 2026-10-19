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
