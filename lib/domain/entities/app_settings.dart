import 'package:equatable/equatable.dart';

import 'ai_engine.dart';
import 'json_helpers.dart';

/// Theme preference (domain mirror of Flutter's ThemeMode).
enum AppThemeMode { system, light, dark }

/// What Today shows under the date: one per day, or nothing.
enum InspirationMode { quote, verse, mix, none }

/// How Money groups the transaction history when it opens.
enum MoneyPeriod { week, month }

/// All user preferences. Defaults match SPEC F1.
class AppSettings extends Equatable {
  const AppSettings({
    this.name = '',
    this.locale,
    this.studyDays = defaultStudyDays,
    this.activeStartMinutes = 7 * 60,
    this.activeEndMinutes = 23 * 60,
    this.morningBriefingMinutes = 7 * 60,
    this.tomorrowSummaryMinutes = 22 * 60,
    this.classReminderMinutes = 15,
    this.currency = 'MYR',
    this.moneyPeriod = MoneyPeriod.week,
    this.aiEnabled = true,
    this.notificationsEnabled = true,
    this.mealRestSuggestionsEnabled = true,
    this.themeMode = AppThemeMode.system,
    this.onboardingDone = false,
    this.inspiration = InspirationMode.quote,
    this.textAi,
    this.voiceAi,
    this.voiceLocale,
  });

  /// Missing keys fall back to defaults, so older backups/settings still load.
  factory AppSettings.fromJson(Map<String, Object?> json) {
    const d = AppSettings();
    final days = json['studyDays'];
    return AppSettings(
      name: json['name'] as String? ?? d.name,
      locale: json['locale'] as String?,
      studyDays: days == null ? d.studyDays : JsonX.readInts(days).toSet(),
      activeStartMinutes:
          JsonX.readInt(json['activeStartMinutes']) ?? d.activeStartMinutes,
      activeEndMinutes:
          JsonX.readInt(json['activeEndMinutes']) ?? d.activeEndMinutes,
      morningBriefingMinutes:
          JsonX.readInt(json['morningBriefingMinutes']) ??
          d.morningBriefingMinutes,
      tomorrowSummaryMinutes:
          JsonX.readInt(json['tomorrowSummaryMinutes']) ??
          d.tomorrowSummaryMinutes,
      classReminderMinutes:
          JsonX.readInt(json['classReminderMinutes']) ?? d.classReminderMinutes,
      currency: json['currency'] as String? ?? d.currency,
      moneyPeriod: JsonX.readEnum(
        MoneyPeriod.values,
        json['moneyPeriod'],
        d.moneyPeriod,
      ),
      aiEnabled: json['aiEnabled'] as bool? ?? d.aiEnabled,
      notificationsEnabled:
          json['notificationsEnabled'] as bool? ?? d.notificationsEnabled,
      mealRestSuggestionsEnabled:
          json['mealRestSuggestionsEnabled'] as bool? ??
          d.mealRestSuggestionsEnabled,
      themeMode: JsonX.readEnum(
        AppThemeMode.values,
        json['themeMode'],
        d.themeMode,
      ),
      onboardingDone: json['onboardingDone'] as bool? ?? d.onboardingDone,
      inspiration: JsonX.readEnum(
        InspirationMode.values,
        json['inspiration'],
        d.inspiration,
      ),
      textAi: EngineChoice.fromJson(json['textAi'], TextAiProvider.values),
      voiceAi: EngineChoice.fromJson(json['voiceAi'], VoiceAiProvider.values),
      voiceLocale: json['voiceLocale'] as String?,
    );
  }

  /// Monday … Friday (ISO weekdays).
  static const Set<int> defaultStudyDays = {1, 2, 3, 4, 5};

  /// What Sela calls the user; empty = not set.
  final String name;

  /// Language code (`en`, `id`); null = follow the device.
  final String? locale;

  /// ISO weekdays (1 = Monday … 7 = Sunday) the user studies on.
  final Set<int> studyDays;

  /// Active hours window, minutes since midnight.
  final int activeStartMinutes;
  final int activeEndMinutes;

  /// End of the active window to use for free time. Free slots are found
  /// within one day, so an end at or before the start (a night owl's
  /// "07:00 → 01:00") means "until midnight" instead of an empty window.
  int get activeWindowEnd =>
      activeEndMinutes > activeStartMinutes ? activeEndMinutes : 24 * 60;

  /// Morning briefing time, minutes since midnight.
  final int morningBriefingMinutes;

  /// "Tomorrow summary" time, minutes since midnight.
  final int tomorrowSummaryMinutes;

  /// Minutes before a class to remind.
  final int classReminderMinutes;
  final String currency;
  final MoneyPeriod moneyPeriod;
  final bool aiEnabled;
  final bool notificationsEnabled;

  /// Show optional meal/rest suggestions with the Got it action.
  final bool mealRestSuggestionsEnabled;
  final AppThemeMode themeMode;
  final bool onboardingDone;
  final InspirationMode inspiration;

  /// The user's text AI (null = Sela's own parser only). Keys are not here.
  final EngineChoice<TextAiProvider>? textAi;

  /// The user's voice AI (null = the phone's speech recognizer).
  final EngineChoice<VoiceAiProvider>? voiceAi;

  /// Language Sela listens for (`id_ID`, `en_US`); null = the phone's.
  final String? voiceLocale;

  AppSettings copyWith({
    String? name,
    Object? locale = unset,
    Set<int>? studyDays,
    int? activeStartMinutes,
    int? activeEndMinutes,
    int? morningBriefingMinutes,
    int? tomorrowSummaryMinutes,
    int? classReminderMinutes,
    String? currency,
    MoneyPeriod? moneyPeriod,
    bool? aiEnabled,
    bool? notificationsEnabled,
    bool? mealRestSuggestionsEnabled,
    AppThemeMode? themeMode,
    bool? onboardingDone,
    InspirationMode? inspiration,
    Object? textAi = unset,
    Object? voiceAi = unset,
    Object? voiceLocale = unset,
  }) {
    return AppSettings(
      name: name ?? this.name,
      locale: locale == unset ? this.locale : locale as String?,
      studyDays: studyDays ?? this.studyDays,
      activeStartMinutes: activeStartMinutes ?? this.activeStartMinutes,
      activeEndMinutes: activeEndMinutes ?? this.activeEndMinutes,
      morningBriefingMinutes:
          morningBriefingMinutes ?? this.morningBriefingMinutes,
      tomorrowSummaryMinutes:
          tomorrowSummaryMinutes ?? this.tomorrowSummaryMinutes,
      classReminderMinutes: classReminderMinutes ?? this.classReminderMinutes,
      currency: currency ?? this.currency,
      moneyPeriod: moneyPeriod ?? this.moneyPeriod,
      aiEnabled: aiEnabled ?? this.aiEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      mealRestSuggestionsEnabled:
          mealRestSuggestionsEnabled ?? this.mealRestSuggestionsEnabled,
      themeMode: themeMode ?? this.themeMode,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      inspiration: inspiration ?? this.inspiration,
      textAi: textAi == unset
          ? this.textAi
          : textAi as EngineChoice<TextAiProvider>?,
      voiceAi: voiceAi == unset
          ? this.voiceAi
          : voiceAi as EngineChoice<VoiceAiProvider>?,
      voiceLocale: voiceLocale == unset
          ? this.voiceLocale
          : voiceLocale as String?,
    );
  }

  Map<String, Object?> toJson() => {
    'name': name,
    'locale': locale,
    'studyDays': (studyDays.toList()..sort()),
    'activeStartMinutes': activeStartMinutes,
    'activeEndMinutes': activeEndMinutes,
    'morningBriefingMinutes': morningBriefingMinutes,
    'tomorrowSummaryMinutes': tomorrowSummaryMinutes,
    'classReminderMinutes': classReminderMinutes,
    'currency': currency,
    'moneyPeriod': moneyPeriod.name,
    'aiEnabled': aiEnabled,
    'notificationsEnabled': notificationsEnabled,
    'mealRestSuggestionsEnabled': mealRestSuggestionsEnabled,
    'themeMode': themeMode.name,
    'onboardingDone': onboardingDone,
    'inspiration': inspiration.name,
    'textAi': textAi?.toJson(),
    'voiceAi': voiceAi?.toJson(),
    'voiceLocale': voiceLocale,
  };

  @override
  List<Object?> get props => [
    name,
    locale,
    studyDays,
    activeStartMinutes,
    activeEndMinutes,
    morningBriefingMinutes,
    tomorrowSummaryMinutes,
    classReminderMinutes,
    currency,
    moneyPeriod,
    aiEnabled,
    notificationsEnabled,
    mealRestSuggestionsEnabled,
    themeMode,
    onboardingDone,
    inspiration,
    textAi,
    voiceAi,
    voiceLocale,
  ];
}
