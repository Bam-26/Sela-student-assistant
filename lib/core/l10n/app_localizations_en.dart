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
  String get tabSomeday => 'Wishlist';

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
  String get greetingLateEvening => 'Good evening!';

  @override
  String greetingLateEveningNamed(String name) {
    return 'Good evening, $name!';
  }

  @override
  String greetingNightNamed(String name) {
    return 'Still up, $name?';
  }

  @override
  String get emptyToday => 'Nothing planned yet. Tell me what\'s on today!';

  @override
  String get emptySomeday =>
      'Things you want, places you want to go — park them here.';

  @override
  String get emptyMoney => 'No spending logged. Your wallet says thanks.';

  @override
  String get emptyNotes => 'No notes yet. Jot down an idea anytime.';

  @override
  String get emptyTimetable => 'No classes yet. Import or add your timetable.';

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

  @override
  String get actionNext => 'Next';

  @override
  String get actionBack => 'Back';

  @override
  String get actionSkip => 'Skip';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionEdit => 'Edit';

  @override
  String onboardingProgress(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get onbWelcomeTitle => 'Hi, I\'m Sela!';

  @override
  String get onbWelcomeBody =>
      'I find the gaps in your day and help you use them well.';

  @override
  String get onbStart => 'Let\'s set up (1 min)';

  @override
  String get onbNameTitle => 'What should I call you?';

  @override
  String get onbNameHint => 'Your name';

  @override
  String get labelFrom => 'From';

  @override
  String get labelTo => 'To';

  @override
  String get onbSemesterTitle => 'Your semester';

  @override
  String get semesterName => 'Semester name';

  @override
  String get semesterNameHint => 'e.g. Sept 2026';

  @override
  String get semesterDefaultName => 'This semester';

  @override
  String get semesterWeek1 => 'Monday of week 1';

  @override
  String get semesterWeeks => 'Number of weeks';

  @override
  String get semesterBreaks => 'Break weeks (optional)';

  @override
  String get semesterBreaksHint => 'e.g. 8, 15';

  @override
  String get importXmum => 'Import XMUM timetable (.html)';

  @override
  String get importNoClasses => 'I couldn\'t find any classes in that file.';

  @override
  String get importFailed => 'I couldn\'t open that file.';

  @override
  String importPreviewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Found $count classes',
      one: 'Found 1 class',
    );
    return '$_temp0';
  }

  @override
  String importWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parts could not be read exactly — please check them.',
      one: '1 part could not be read exactly — please check it.',
    );
    return '$_temp0';
  }

  @override
  String get importConfirm => 'Import';

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes imported ✓',
      one: '1 class imported ✓',
    );
    return '$_temp0';
  }

  @override
  String importAddedDays(String days) {
    return '$days classes found — added $days to your study days';
  }

  @override
  String weekRange(int start, int end) {
    return 'Weeks $start–$end';
  }

  @override
  String get venueTbc => 'Venue TBC';

  @override
  String get briefingMorning => 'Morning briefing';

  @override
  String get briefingTomorrow => 'Tomorrow summary';

  @override
  String get currencyOther => 'Other';

  @override
  String get currencyCustomHint => 'Currency code';

  @override
  String get onbFinish => 'Let\'s go!';

  @override
  String get onbRestore => 'Restore from backup';

  @override
  String get onbFeatureTodayTitle => 'Today at a glance';

  @override
  String get onbFeatureTodayBody =>
      'Classes with rooms, free gaps and deadlines on one timeline.';

  @override
  String get onbFeatureChangesTitle => 'Knows class changes';

  @override
  String get onbFeatureChangesBody =>
      'Cancelled, moved, new room or replacement class, just for that week.';

  @override
  String get onbFeatureTypeTitle => 'Just type it';

  @override
  String get onbFeatureTypeBody =>
      '\"submit FYP report Friday\", \"grab 8.5\": Sela files it as a task, event, note or expense.';

  @override
  String get onbFeatureFreeTitle => 'Uses your free time';

  @override
  String get onbFeatureFreeBody =>
      'Suggests what fits a gap, sends a morning briefing and tomorrow\'s summary.';

  @override
  String get onbReassure =>
      'Free, works offline. Your data is stored on this phone.';

  @override
  String get onbAboutTitle => 'A bit about you';

  @override
  String get onbNameLabel => 'Your name (optional)';

  @override
  String get onbStudyDaysLabel => 'Study days';

  @override
  String get onbStudyDaysHelper =>
      'Importing a timetable adds missing days automatically.';

  @override
  String get onbHoursLabel => 'Active hours';

  @override
  String get onbHoursHelper => 'I only look for free time inside these hours.';

  @override
  String get onbMore => 'More';

  @override
  String get onbTimetableLabel => 'Timetable';

  @override
  String get onbAddLater => 'Add classes later';

  @override
  String get onbAddLaterHint => 'I\'ll open your timetable after setup.';

  @override
  String get onbSkipNow => 'Skip for now';

  @override
  String get onbChange => 'Change';

  @override
  String onbCourseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses',
      one: '1 course',
    );
    return '$_temp0';
  }

  @override
  String onbClassCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '1 class',
    );
    return '$_temp0';
  }

  @override
  String onbImportSummary(String courses, String classes) {
    return '$courses, $classes';
  }

  @override
  String get onbLastTitle => 'Last touches';

  @override
  String get onbBriefingLabel => 'Daily briefings';

  @override
  String get onbCurrencyLabel => 'Currency';

  @override
  String get onbNotifWhy =>
      'Next, I\'ll ask to send notifications so reminders and briefings reach you on time. You can say no.';

  @override
  String get suggestLunch => 'Lunch time?';

  @override
  String get suggestDinner => 'Dinner time?';

  @override
  String get emptyExample1 => 'Submit report Friday';

  @override
  String get emptyExample2 => 'Grab 8.5';

  @override
  String get emptyExample3 => 'Class tomorrow at 2 in A3-204';

  @override
  String semesterSummary(String date, int weeks) {
    return 'Starts $date · $weeks weeks';
  }

  @override
  String semesterBreaksSummary(String weeks) {
    return 'Break weeks: $weeks';
  }

  @override
  String get semesterNone => 'No semester yet';

  @override
  String get semesterSetUp => 'Set up semester';

  @override
  String get semesterEditTitle => 'Semester';

  @override
  String get coursesTitle => 'Courses';

  @override
  String courseSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes a week',
      one: '1 class a week',
      zero: 'No weekly classes',
    );
    return '$_temp0';
  }

  @override
  String get addCourse => 'Add course';

  @override
  String get courseEditTitle => 'Course';

  @override
  String get courseCode => 'Code';

  @override
  String get courseTitle => 'Title';

  @override
  String get courseLecturer => 'Lecturer (optional)';

  @override
  String get courseColor => 'Color';

  @override
  String get courseElective => 'Elective';

  @override
  String courseDeleteConfirm(String code) {
    return 'Delete $code and all its classes?';
  }

  @override
  String get courseNotFound => 'This course no longer exists.';

  @override
  String get sessionsTitle => 'Weekly classes';

  @override
  String get addSession => 'Add class';

  @override
  String get sessionEditTitle => 'Weekly class';

  @override
  String get labelWeekday => 'Day';

  @override
  String get labelStart => 'Start';

  @override
  String get labelEnd => 'End';

  @override
  String get labelVenue => 'Venue (optional)';

  @override
  String get labelWeekStart => 'From week';

  @override
  String get labelWeekEnd => 'To week';

  @override
  String get labelDate => 'Date';

  @override
  String get labelNote => 'Note (optional)';

  @override
  String get errorEndBeforeStart => 'End must be after start.';

  @override
  String get errorRequired => 'Required';

  @override
  String get needSemesterFirst => 'Set up your semester first.';

  @override
  String get addReplacement => 'Add replacement class';

  @override
  String get replacementTitle => 'Replacement class';

  @override
  String get changesTitle => 'One-off changes';

  @override
  String exceptionCancelled(String date) {
    return '$date · cancelled';
  }

  @override
  String exceptionMoved(String date, String newDate, String time) {
    return '$date · moved to $newDate $time';
  }

  @override
  String exceptionRoom(String date, String venue) {
    return '$date · room $venue';
  }

  @override
  String exceptionExtra(String date, String time) {
    return '$date $time · replacement';
  }

  @override
  String get occCancel => 'Cancel this week';

  @override
  String get occMove => 'Move this week…';

  @override
  String get occRoom => 'Change room this week…';

  @override
  String get occUndo => 'Undo change';

  @override
  String get occMoveTitle => 'Move this class';

  @override
  String get occRoomTitle => 'Change room';

  @override
  String get occNewVenue => 'New room';

  @override
  String get settingsSectionYou => 'You';

  @override
  String get settingsSectionSchedule => 'Schedule';

  @override
  String get settingsSectionApp => 'App';

  @override
  String get settingsName => 'Name';

  @override
  String get settingsNotSet => 'Not set';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'Device language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsStudyDays => 'Study days';

  @override
  String get settingsActiveHours => 'Active hours';

  @override
  String get settingsSemester => 'Semester & courses';

  @override
  String get settingsCurrency => 'Currency';

  @override
  String weekLabel(int week, String day) {
    return 'Week $week · $day';
  }

  @override
  String freeSlot(String range, String duration) {
    return 'Free $range · $duration';
  }

  @override
  String durationMinutes(int m) {
    return '${m}m';
  }

  @override
  String durationHours(int h) {
    return '${h}h';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '${h}h ${m}m';
  }

  @override
  String get badgeCancelled => 'Cancelled';

  @override
  String get badgeMoved => 'Moved';

  @override
  String get badgeReplacement => 'Replacement';

  @override
  String get badgeRoomChanged => 'Room changed';

  @override
  String movedTo(String when) {
    return 'Moved to $when';
  }

  @override
  String movedFrom(String when) {
    return 'Moved from $when';
  }

  @override
  String roomChangedFrom(String venue) {
    return 'Usually $venue';
  }

  @override
  String get nowLabel => 'Now';

  @override
  String get dueSoonTitle => 'Due soon';

  @override
  String get unscheduledTitle => 'Unscheduled today';

  @override
  String get dueToday => 'Today';

  @override
  String get dueTomorrow => 'Tomorrow';

  @override
  String get dueOverdue => 'Overdue';

  @override
  String get inputHint => 'Tell Sela anything…';

  @override
  String get itemAddTitle => 'Add something';

  @override
  String get itemEditTitle => 'Edit';

  @override
  String get typeTask => 'Task';

  @override
  String get typeEvent => 'Event';

  @override
  String get typeNote => 'Note';

  @override
  String get typeSomeday => 'Wishlist';

  @override
  String get labelTitle => 'Title';

  @override
  String get labelBody => 'Details (optional)';

  @override
  String get labelTags => 'Tags (optional)';

  @override
  String get labelTagsHint => 'e.g. fyp, reading';

  @override
  String get labelEstimate => 'How long will it take?';

  @override
  String get estimateNone => 'Not sure';

  @override
  String get labelNoDate => 'No date';

  @override
  String get labelSetTime => 'At a set time';

  @override
  String get labelClearDate => 'Remove date';

  @override
  String get errorEventNeedsTime => 'Events need a date and start time.';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionMoveTomorrow => 'Move to tomorrow';

  @override
  String get actionMoveSomeday => 'Move to Wishlist';

  @override
  String get actionMarkDone => 'Mark done';

  @override
  String get actionMarkUndone => 'Mark not done';

  @override
  String get msgMovedTomorrow => 'Moved to tomorrow';

  @override
  String get msgMovedSomeday => 'Saved to your wishlist';

  @override
  String get msgDeleted => 'Deleted';

  @override
  String get emptyTodayAction => 'Add something';

  @override
  String get somedayPromoteHelp => 'When do you want to do it?';

  @override
  String somedayPromoted(String date) {
    return 'Now a task for $date';
  }

  @override
  String get notesSearchHint => 'Search notes or #tag';

  @override
  String get notesNoResults => 'No notes match that.';

  @override
  String get noteNew => 'New note';

  @override
  String get notePreview => 'Preview';

  @override
  String get noteWrite => 'Write';

  @override
  String get noteBodyHint => 'Write here — markdown works';

  @override
  String get noteUntitled => 'Untitled';

  @override
  String get noteDeleteConfirm => 'Delete this note?';

  @override
  String get noteEmptyPreview => 'Nothing to preview yet.';

  @override
  String get actionUndo => 'Undo';

  @override
  String get calendarWeekMode => 'Week';

  @override
  String get calendarMonthMode => 'Month';

  @override
  String get calendarToday => 'Today';

  @override
  String get calendarAllDays => 'All days';

  @override
  String calendarWeekNumber(int week) {
    return 'Week $week';
  }

  @override
  String get calendarBreakWeek => 'Break week';

  @override
  String calendarMoreDots(int count) {
    return '+$count';
  }

  @override
  String get calendarDeadline => 'Deadline';

  @override
  String get calendarWeekGutter => 'Wk';

  @override
  String get dayNothingPlanned => 'Nothing planned for this day yet.';

  @override
  String get dayDueTitle => 'Due this day';

  @override
  String get inputUnderstood => 'Sela understood:';

  @override
  String get inputNotUnderstood =>
      'Sela didn\'t quite get that — it\'ll be saved as a task.';

  @override
  String get inputThinking => 'Sela is thinking…';

  @override
  String get inputViaAi => 'AI';

  @override
  String get inputClose => 'Close';

  @override
  String get inputSend => 'Send';

  @override
  String inputSaved(String what) {
    return 'Saved · $what';
  }

  @override
  String get typeExpense => 'Expense';

  @override
  String get typeClassExtra => 'Replacement class';

  @override
  String get typeClassCancel => 'Class cancelled';

  @override
  String get chipNoDate => 'No date';

  @override
  String get chipAddTime => 'Add time';

  @override
  String get chipAddVenue => 'Add place';

  @override
  String get chipPickCourse => 'Pick course';

  @override
  String get chipNoCourse => 'No course';

  @override
  String get chipAddAmount => 'Add amount';

  @override
  String get chipNextClass => 'Next class';

  @override
  String chipEstimate(String duration) {
    return '~$duration';
  }

  @override
  String get labelPlace => 'Place';

  @override
  String get labelAmount => 'Amount';

  @override
  String get labelCategory => 'Category';

  @override
  String get labelType => 'Type';

  @override
  String get categoryFood => 'Food';

  @override
  String get categoryTransport => 'Transport';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String get categoryBills => 'Bills';

  @override
  String get categoryOther => 'Other';

  @override
  String get problemNeedsTitle => 'Give it a name first.';

  @override
  String get problemNeedsTime => 'Add a time first.';

  @override
  String get problemNeedsAmount => 'How much was it?';

  @override
  String get problemNeedsCourse => 'Pick the course first.';

  @override
  String get problemNoClass => 'Sela couldn\'t find that class on that day.';

  @override
  String get settingsSectionAi => 'AI';

  @override
  String get settingsAiToggle => 'Ask AI when Sela isn\'t sure';

  @override
  String get aiStatusNotConfigured => 'AI not configured yet — see README';

  @override
  String get aiStatusReady => 'Ready — Gemini helps with tricky lines';

  @override
  String get aiStatusOff => 'Off — Sela only uses the offline parser';

  @override
  String get rulesIntro =>
      'Write one habit per line. A ✓ shows what Sela understood.';

  @override
  String get rulesPrefill =>
      '- Paper/report writing needs at least 2 hours, otherwise focus breaks.\n- If a gap is only 1 hour, don\'t suggest eating.\n- No study suggestions after 22:00.\n';

  @override
  String get rulesHint => '- Coding needs at least 90 minutes';

  @override
  String get rulesEdit => 'Edit';

  @override
  String get rulesPreview => 'Preview';

  @override
  String get rulesEmptyPreview => 'No rules yet. Tap edit to write some.';

  @override
  String rulesUnderstoodCount(int count, int total) {
    return 'Sela understood $count of $total lines';
  }

  @override
  String ruleMinBlock(String duration, String keywords) {
    return 'Min $duration for: $keywords';
  }

  @override
  String ruleNoMealUnder(String duration) {
    return 'No meal ideas in gaps under $duration';
  }

  @override
  String ruleQuietAfter(String time) {
    return 'No study suggestions after $time';
  }

  @override
  String ruleQuietBefore(String time) {
    return 'No study suggestions before $time';
  }

  @override
  String suggestDoTask(String title) {
    return 'Work on $title?';
  }

  @override
  String suggestSomeday(String title) {
    return 'Try $title?';
  }

  @override
  String get suggestRest => 'Take a short breather.';

  @override
  String suggestNeeds(String duration) {
    return 'needs $duration ✓';
  }

  @override
  String get reasonOverdue => 'Overdue';

  @override
  String get reasonDueToday => 'Due today';

  @override
  String get reasonDueTomorrow => 'Due tomorrow';

  @override
  String reasonDueInDays(int days) {
    return 'Due in $days days';
  }

  @override
  String get reasonNoDueDate => 'No deadline';

  @override
  String get reasonSomeday => 'From your wishlist';

  @override
  String get reasonMealTime => 'Meal time';

  @override
  String get reasonBreather => 'Short gap';

  @override
  String get suggestPutHere => 'Put it here';

  @override
  String get suggestLater => 'Later';

  @override
  String get suggestDismiss => 'Dismiss';

  @override
  String get suggestGotIt => 'Got it';

  @override
  String get suggestNext => 'Next suggestion';

  @override
  String suggestMoved(String title, String time) {
    return '$title is now at $time';
  }

  @override
  String ruleNoMealUpTo(String duration) {
    return 'No meal ideas in gaps of $duration or less';
  }

  @override
  String get closeDayTitle => 'Close the day';

  @override
  String get closeDayTasks => 'Today';

  @override
  String get closeDayNoTasks => 'Nothing on your list today, nice and light.';

  @override
  String get closeDayMoveAll => 'Move unfinished to tomorrow';

  @override
  String closeDayMoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Moved $count tasks to tomorrow',
      one: 'Moved 1 task to tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get closeDaySpendTitle => 'Spending today';

  @override
  String get closeDaySpendField => 'Add spending';

  @override
  String get closeDaySpendHint => 'e.g. coffee 8.5';

  @override
  String closeDaySpendMore(int count) {
    return '+$count more';
  }

  @override
  String closeDayTomorrowOn(String date) {
    return 'Tomorrow · $date';
  }

  @override
  String get closeDayAllDay => 'All day';

  @override
  String get closeDaySeeTomorrow => 'See tomorrow';

  @override
  String get closeDayFreeTomorrow => 'Free day tomorrow. Rest up!';

  @override
  String get closeDayDone => 'Good night';

  @override
  String get settingsSectionNotifications => 'Notifications';

  @override
  String get settingsClassReminder => 'Class reminder';

  @override
  String get reminderOff => 'Off';

  @override
  String reminderMinutesBefore(int minutes) {
    return '$minutes min before';
  }

  @override
  String get notifPermissionOn => 'Notifications are on';

  @override
  String get notifPermissionOff => 'Notifications are off';

  @override
  String get notifPermissionHint =>
      'Allow them so Sela can send briefings and reminders.';

  @override
  String get notifPermissionAllow => 'Allow';

  @override
  String get moneyToday => 'Today';

  @override
  String get moneyWeek => 'This week';

  @override
  String get moneyMonth => 'This month';

  @override
  String get moneyByCategory => 'This month by category';

  @override
  String get moneyNoCategory => 'Nothing spent this month yet.';

  @override
  String get moneyAdd => 'Add expense';

  @override
  String get moneyNewTitle => 'New expense';

  @override
  String get moneyEditTitle => 'Edit expense';

  @override
  String get moneyAmount => 'Amount';

  @override
  String get moneyNote => 'Note (optional)';

  @override
  String get moneyDate => 'Date';

  @override
  String get moneyAmountInvalid => 'Enter an amount above 0.';

  @override
  String get moneyDeleted => 'Expense deleted';

  @override
  String get dayToday => 'Today';

  @override
  String get dayYesterday => 'Yesterday';

  @override
  String get loadError => 'Hmm, I couldn\'t load this. Try again in a moment.';

  @override
  String get actionRetry => 'Try again';

  @override
  String get settingsCourses => 'Courses';

  @override
  String get settingsSectionData => 'Your data';

  @override
  String get backupExport => 'Export backup';

  @override
  String get backupExportHint => 'Save everything as a JSON file';

  @override
  String get backupImport => 'Import backup';

  @override
  String get backupImportHint => 'Replace everything with a backup file';

  @override
  String get backupImportConfirmTitle => 'Replace all data?';

  @override
  String get backupImportConfirmBody =>
      'Everything in Sela will be replaced by this backup. This can\'t be undone.';

  @override
  String get backupImportAction => 'Replace';

  @override
  String get backupImported => 'Backup restored';

  @override
  String get backupInvalid => 'That file isn\'t a Sela backup.';

  @override
  String get backupExported => 'Backup ready';

  @override
  String get backupFailed => 'Something went wrong. Try again.';

  @override
  String get resetData => 'Reset all data';

  @override
  String get resetHint => 'Delete everything and start over';

  @override
  String get resetConfirm1Title => 'Reset all data?';

  @override
  String get resetConfirm1Body =>
      'Your tasks, notes, timetable, spending, rules and settings will be deleted.';

  @override
  String get resetConfirm2Title => 'Are you really sure?';

  @override
  String get resetConfirm2Body =>
      'This can\'t be undone. Export a backup first if you might need it.';

  @override
  String get resetAction => 'Reset';

  @override
  String get resetConfirmAction => 'Yes, delete everything';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutLicenses => 'Open-source licenses';

  @override
  String get aboutTagline => 'Sela finds the gaps in your day.';

  @override
  String get settingsAiHint =>
      'Sela understands most things offline. AI only helps with sentences it isn\'t sure about.';

  @override
  String get semesterWeeksFewer => 'Fewer weeks';

  @override
  String get semesterWeeksMore => 'More weeks';

  @override
  String get a11yToday => 'Today';

  @override
  String get a11yDone => 'Done';

  @override
  String a11yDayItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'Nothing planned',
    );
    return '$_temp0';
  }

  @override
  String get wishAdd => 'Add a wish';

  @override
  String get wishFilterAll => 'All';

  @override
  String get wishFilterThings => 'Things';

  @override
  String get wishFilterActivities => 'Activities';

  @override
  String get wishKindThing => 'Thing';

  @override
  String get wishKindActivity => 'Activity';

  @override
  String wishThingsTotal(String amount) {
    return 'Things total: $amount';
  }

  @override
  String get wishBoughtAction => 'Bought';

  @override
  String get wishPlanAction => 'Plan it';

  @override
  String get wishBoughtSection => 'Bought';

  @override
  String get wishNotBought => 'Not bought';

  @override
  String get wishStar => 'Want this most';

  @override
  String get wishUnstar => 'Remove star';

  @override
  String get wishDeleted => 'Removed from your wishlist';

  @override
  String wishBoughtTitle(String title) {
    return 'Bought $title?';
  }

  @override
  String get wishBoughtBody => 'Want to log it as an expense?';

  @override
  String wishBoughtBodyPrice(String amount) {
    return 'Want to log $amount as an expense?';
  }

  @override
  String get wishLogExpense => 'Log expense';

  @override
  String get wishJustMark => 'Just mark bought';

  @override
  String get wishMarkedBought => 'Marked as bought';

  @override
  String get wishNewTitle => 'New wish';

  @override
  String get wishEditTitle => 'Edit wish';

  @override
  String get wishPrice => 'Price (optional)';

  @override
  String get wishPriceInvalid =>
      'That price looks off. Try something like 350 or 12.50.';

  @override
  String get wishLink => 'Link (optional)';

  @override
  String get wishLinkInvalid => 'That doesn\'t look like a web link.';

  @override
  String get wishLinkOpen => 'Open link';

  @override
  String get wishLinkOpenFailed => 'Couldn\'t open that link.';

  @override
  String get wishNote => 'Note (optional)';

  @override
  String get wishPlace => 'Place (optional)';

  @override
  String get wishDuration => 'How long?';

  @override
  String get wishExample1 => 'Want to buy keyboard RM350';

  @override
  String get wishExample2 => 'Want to try Cafe Y';

  @override
  String get wishPlanTimeHelp => 'What time?';

  @override
  String get wishNoTime => 'No set time';

  @override
  String wishPlanned(String date, String time) {
    return 'Planned for $date at $time';
  }
}
