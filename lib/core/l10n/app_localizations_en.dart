// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tabTasks => 'Tasks';

  @override
  String dueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Due in $count days',
      one: 'Due in 1 day',
    );
    return '$_temp0';
  }

  @override
  String dueLateDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Overdue · $count days',
      one: 'Overdue · 1 day',
    );
    return '$_temp0';
  }

  @override
  String get dateUse => 'Use date';

  @override
  String get inboxTitle => 'Inbox';

  @override
  String get markdownImageHidden => 'Image hidden for privacy';

  @override
  String get aiKeyNotRemoved =>
      'The key couldn\'t be removed. Please try again.';

  @override
  String get inboxAllTasks => 'All tasks';

  @override
  String get inboxOpen => 'Open';

  @override
  String get inboxNoDate => 'No date';

  @override
  String get inboxUpcoming => 'Upcoming';

  @override
  String get inboxOverdue => 'Overdue';

  @override
  String get inboxDone => 'Done';

  @override
  String get inboxToday => 'Today';

  @override
  String get inboxCompleted => 'Completed';

  @override
  String inboxCounts(int open, int undated) {
    return '$open open · $undated without a date';
  }

  @override
  String get inboxEmpty => 'No tasks here yet.';

  @override
  String get inboxEmptyUndated => 'No undated tasks.';

  @override
  String get inboxCaughtUp => 'You\'re all caught up.';

  @override
  String get inboxEmptyDone => 'Completed tasks will appear here.';

  @override
  String get inboxUndatedSummary => 'Your undated to-dos are kept in Inbox.';

  @override
  String inboxView(int count) {
    return 'View $count';
  }

  @override
  String get inboxMoreDetail => 'All tasks, including those without a date';

  @override
  String get taskCompleted => 'Task completed';

  @override
  String get taskReopened => 'Task reopened';

  @override
  String taskNext(String date) {
    return 'Done · next $date';
  }

  @override
  String get itemChanged => 'This item changed. Open it again to try.';

  @override
  String get itemSaveFailed => 'Couldn\'t save the item. Please try again.';

  @override
  String get itemUndoFailed =>
      'Couldn\'t undo: this item has changed since then.';

  @override
  String get repeatLabel => 'Repeat';

  @override
  String get repeatScheduleDate => 'Scheduled date';

  @override
  String get repeatTitle => 'Repeat task';

  @override
  String get repeatNone => 'Doesn\'t repeat';

  @override
  String get repeatDaily => 'Daily';

  @override
  String get repeatWeekdays => 'Weekdays · Mon–Fri';

  @override
  String get repeatWeekly => 'Weekly';

  @override
  String get repeatMonthly => 'Monthly';

  @override
  String get repeatEvery => 'Every';

  @override
  String get repeatDaysUnit => 'day(s)';

  @override
  String get repeatWeeksUnit => 'week(s)';

  @override
  String get repeatMonthsUnit => 'month(s)';

  @override
  String get repeatOn => 'On';

  @override
  String get repeatEnds => 'Ends';

  @override
  String get repeatNever => 'Never';

  @override
  String get repeatOnDate => 'On a date';

  @override
  String get repeatLastDate => 'Last date';

  @override
  String repeatDailySummary(int count) {
    return 'Every $count day(s)';
  }

  @override
  String repeatWeeklySummary(int count, String days) {
    return 'Every $count week(s) · $days';
  }

  @override
  String repeatMonthlySummary(int count, int day) {
    return 'Every $count month(s) · day $day';
  }

  @override
  String get repeatMonthlyHint => 'Shorter months use their last day.';

  @override
  String get repeatNeedsDate =>
      'Choose the first due date for this repeating task.';

  @override
  String get repeatInvalid => 'Check the repeat days and end date.';

  @override
  String get repeatScope => 'Changes apply to this and following occurrences.';

  @override
  String get repeatDeleteTitle => 'Delete repeating task?';

  @override
  String get repeatDeleteEventTitle => 'Delete repeating event?';

  @override
  String get repeatThis => 'This occurrence';

  @override
  String get repeatThisHint => 'Keep the next ones';

  @override
  String get repeatFollowing => 'This and following';

  @override
  String get repeatFollowingHint => 'Stop the remaining occurrences';

  @override
  String get wishSearchHint => 'Search wishlist';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search tasks, events, notes…';

  @override
  String get searchAll => 'All';

  @override
  String get searchTasks => 'Tasks';

  @override
  String get searchEvents => 'Events';

  @override
  String get searchNotes => 'Notes';

  @override
  String get searchIntro => 'Find a task, event or note.';

  @override
  String get searchNoResults => 'No matches. Try another word.';

  @override
  String searchResults(int count) {
    return '$count results';
  }

  @override
  String get searchMoreDetail => 'Tasks, events and notes';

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
  String get greetingNight => 'Hey, night owl!';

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
  String get emptyToday => 'A fresh start! What\'s on your mind today?';

  @override
  String get emptySomeday => 'Little wishes, big dreams. Keep them all here.';

  @override
  String get emptyMoney => 'No spending logged. Your wallet says thanks!';

  @override
  String get emptyNotes => 'Got a thought? Save it here before it slips away.';

  @override
  String get emptyTimetable =>
      'No classes here yet. Let\'s add your timetable!';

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
  String get onbWelcomeTitle => 'Hi, I\'m Sela, your personal assistant!';

  @override
  String get onbWelcomeBody =>
      'Your time is precious. Let\'s make every little moment count.';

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
  String get importNoClasses => 'I couldn\'t find any classes in this file.';

  @override
  String get importFailed =>
      'I couldn\'t open that file. Could you try another one?';

  @override
  String get importSaveFailed =>
      'Couldn\'t save the timetable. Please try again.';

  @override
  String get labelEndDate => 'End date';

  @override
  String get navigationMenu => 'Menu';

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
  String get onbFeatureTodayTitle => 'Your day, at a glance';

  @override
  String get onbFeatureTodayBody =>
      'Your classes, plans, and free time, all in one place.';

  @override
  String get onbFeatureChangesTitle => 'Plans change? No worries!';

  @override
  String get onbFeatureChangesBody =>
      'Cancelled class? Different room? I\'ll help you keep up.';

  @override
  String get onbFeatureTypeTitle => 'Just tell me!';

  @override
  String get onbFeatureTypeBody =>
      'Got something to do? Type it your way, and I\'ll help organize it.';

  @override
  String get onbFeatureFreeTitle => 'Make your free time count';

  @override
  String get onbFeatureFreeBody =>
      'A little free time? I\'ll help you find something worth doing.';

  @override
  String get onbReassure =>
      'Free and works offline. Your data is saved on your phone.';

  @override
  String get onbAboutTitle => 'A bit about you';

  @override
  String get onbNameLabel => 'Your name (optional)';

  @override
  String get onbStudyDaysLabel => 'Study days';

  @override
  String get onbStudyDaysHelper =>
      'Missing a day? I\'ll add it when you import your timetable.';

  @override
  String get onbHoursLabel => 'Active hours';

  @override
  String get onbHoursHelper => 'I\'ll look for free time within these hours.';

  @override
  String get onbMore => 'More';

  @override
  String get onbTimetableLabel => 'Timetable';

  @override
  String get onbAddLater => 'Add classes later';

  @override
  String get onbAddLaterHint =>
      'No rush! We\'ll open your timetable after setup.';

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
  String get onbDailyTitle => 'Daily setup';

  @override
  String get onbBriefingLabel => 'Daily briefings';

  @override
  String get onbCurrencyLabel => 'Currency';

  @override
  String get onbNotifLabel => 'Notifications';

  @override
  String get onbNotifWhy => 'Turn on to allow reminders and daily briefings.';

  @override
  String get suggestLunch => 'Time for a lunch break?';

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
  String get timetableFreshSemester => 'A fresh semester';

  @override
  String get timetableWeek1Starts => 'Week 1 starts';

  @override
  String get timetableDuration => 'Duration';

  @override
  String timetableWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String timetableCourseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses',
      one: '1 course',
    );
    return '$_temp0';
  }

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
  String get problemChangeTarget =>
      'Choose one existing task, event or class to change. Use its exact title or course code.';

  @override
  String get timeStart => 'Start time';

  @override
  String get timeEnd => 'End time';

  @override
  String get timeSelect => 'Select time';

  @override
  String get timeHour => 'Hour';

  @override
  String get timeMinute => 'Minute';

  @override
  String get time24Hour => '24 HOUR';

  @override
  String get timeErase => 'Erase digit';

  @override
  String get timeUse => 'Use time';

  @override
  String get timeNextEnd => 'Next: end';

  @override
  String get timeNoEnd => 'No end time';

  @override
  String get timeCompleteDigits => 'Complete both digits first.';

  @override
  String get timeInvalid => 'Use hours 00–23 and minutes 00–59.';

  @override
  String get timeEndDifferent => 'Choose an end time different from the start.';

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
  String occThisWeekOnly(String date) {
    return '$date · This week only';
  }

  @override
  String occCancelHint(String date) {
    return 'No class on $date';
  }

  @override
  String get occMoveHint => 'Pick another day or time';

  @override
  String get occRoomHint => 'Only this class. Your timetable stays the same.';

  @override
  String get occUndoHint => 'Back to the usual timetable';

  @override
  String get settingsSectionYou => 'Your space';

  @override
  String get settingsSectionSchedule => 'Your day';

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
  String todayChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes today',
      one: '1 change today',
    );
    return '$_temp0';
  }

  @override
  String classUntil(String time) {
    return 'to $time';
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
  String get inputHint => 'What\'s on your mind?';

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
  String get notesNoResults => 'Hmm, no matching notes. Try another search?';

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
  String noteMoreLines(int count) {
    return '+$count more';
  }

  @override
  String get noteDeleteConfirm => 'Delete this note?';

  @override
  String get noteEmptyPreview => 'Nothing to show just yet.';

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
  String get dayNothingPlanned =>
      'Nothing on the calendar. Enjoy the breathing room!';

  @override
  String get dayDueTitle => 'Due this day';

  @override
  String get inputUnderstood => 'What I understood';

  @override
  String get previewAdd => '+ Add';

  @override
  String previewPastToday(String time) {
    return '$time today has already passed';
  }

  @override
  String get previewPastDay => 'That day has already passed';

  @override
  String get previewFieldDue => 'Due';

  @override
  String get previewFieldTime => 'Time';

  @override
  String get previewFieldClass => 'Class';

  @override
  String get previewFieldEstimate => 'Takes';

  @override
  String get previewFieldPrice => 'Price';

  @override
  String get previewFieldLink => 'Link';

  @override
  String get inputNotUnderstood =>
      'I\'m not quite sure what you meant, so I\'ll save it as a task for now.';

  @override
  String get inputThinking => 'Let me figure that out…';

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
  String get coursePickerHint => 'Which class is it for?';

  @override
  String get chipPicked => 'Picked';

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
  String get typePickerHint => 'What is it?';

  @override
  String get categoryFood => 'Food';

  @override
  String get categoryDrink => 'Drink';

  @override
  String get categoryTransport => 'Transport';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String get categoryBills => 'Bills';

  @override
  String get categoryEntertainment => 'Entertainment';

  @override
  String get categoryOther => 'Others';

  @override
  String get problemNeedsTitle => 'What should we call it?';

  @override
  String get problemNeedsTime => 'When should it happen?';

  @override
  String get problemNeedsAmount => 'How much did you spend?';

  @override
  String get problemNeedsCourse => 'Which course is this for?';

  @override
  String get problemNoClass => 'Hmm, I couldn\'t find that class on this day.';

  @override
  String get settingsSectionAi => 'AI';

  @override
  String get settingsAiToggle => 'Ask AI when Sela isn\'t sure';

  @override
  String get aiStatusNotConfigured => 'No AI yet — add a key in AI & Voice';

  @override
  String get aiStatusReady => 'Ready — AI helps with tricky lines';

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
  String get rulesEmptyPreview =>
      'No rules yet. Add a few to help me know your routine.';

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
  String get suggestDoTaskLead => 'How about working on';

  @override
  String get suggestSomedayLead => 'Feel like trying';

  @override
  String suggestDoTask(String title) {
    return 'How about working on $title?';
  }

  @override
  String suggestSomeday(String title) {
    return 'Feel like trying $title?';
  }

  @override
  String get suggestRest => 'Take a short breather.';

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
  String get closeDayNoTasks => 'Nothing on your list today. Enjoy the quiet!';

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
  String get closeDayDone => 'Good night. Rest well!';

  @override
  String get settingsSectionNotifications => 'Reminders';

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
      'Turn on notifications so I can send you reminders and briefings.';

  @override
  String get notifPermissionAllow => 'Allow';

  @override
  String get moneyToday => 'Today';

  @override
  String get moneyWeek => 'This week';

  @override
  String get moneyMonth => 'This month';

  @override
  String get moneyByCategory => 'By category';

  @override
  String get moneyTodayDamage => 'Today\'s damage';

  @override
  String get moneyAllTransactions => 'All transactions';

  @override
  String get moneyAllTransactionsHint => 'Week and month history';

  @override
  String get moneyTodaySpending => 'Today\'s spending';

  @override
  String get moneyTodayNone => 'Nothing spent yet today.';

  @override
  String get moneyRemaining => 'Remaining this month';

  @override
  String get moneyOverBudget => 'Over budget this month';

  @override
  String get moneyRemainingLow => 'Getting low.';

  @override
  String get moneyRemainingCritical => 'Almost gone. Go easy this week.';

  @override
  String moneyRemainingOver(String amount) {
    return 'You spent $amount more than you earned.';
  }

  @override
  String get moneyRemainingNoIncome =>
      'Log your income to see what\'s left this month.';

  @override
  String get moneyNoCategory => 'No spending recorded this month.';

  @override
  String get moneyAdd => 'Add';

  @override
  String get moneyDefaultView => 'Default transaction view';

  @override
  String get moneyDefaultViewHelp =>
      'Choose the transaction view Money opens with.';

  @override
  String get moneyWeekHelp => 'Monday–Sunday';

  @override
  String get moneyMonthHelp => 'Calendar month';

  @override
  String get moneySampleTransactions => 'Sample transactions';

  @override
  String get moneyTransactions => 'Transactions';

  @override
  String get moneySpent => 'Spent';

  @override
  String get moneyHistoryCategory => 'By category';

  @override
  String get categoryDetailEmpty => 'Nothing in this category this month.';

  @override
  String get moneyPreviousPeriod => 'Previous period';

  @override
  String get moneyNextPeriod => 'Next period';

  @override
  String get moneyPeriodEmpty => 'No transactions in this period.';

  @override
  String get moneyMonthlyIncome => 'Monthly income';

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
  String get moneyEntryChanged =>
      'This transaction has changed. Reopen it before trying again.';

  @override
  String get moneyDeleteFailed =>
      'Couldn\'t delete the transaction. Please try again.';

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
  String get settingsSectionData => 'Tools & data';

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
      'Restoring this backup will replace your planning data and general settings. Your AI providers and keys stay on this device; enable AI yourself if needed. This can\'t be undone.';

  @override
  String get backupImportAction => 'Replace';

  @override
  String get backupImported => 'Backup restored';

  @override
  String get backupInvalid => 'This file doesn\'t look like a Sela backup.';

  @override
  String get backupExported => 'Backup ready';

  @override
  String get backupFailed => 'Something went wrong. Please try again.';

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
  String get aboutTagline => 'Making the most of your little moments.';

  @override
  String get settingsAiHint =>
      'I can understand most things offline. AI helps when I\'m not quite sure what you mean.';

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
  String get wishBoughtBody => 'Want me to log this as an expense?';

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
      'That amount doesn\'t look right. Try 350 or 12.50.';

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
  String get wishPlanTitle => 'Plan It';

  @override
  String get wishPlanOptional => 'Optional';

  @override
  String get wishPlanSave => 'Save Plan';

  @override
  String wishPlanned(String date, String time) {
    return 'Planned for $date at $time';
  }

  @override
  String get onbPrivacyTitle => 'Privacy matters, too.';

  @override
  String get onbMorningHelp =>
      'Morning briefing: your classes, changes, and deadlines for the day.';

  @override
  String get onbTomorrowHelp =>
      'Tomorrow summary: a quick look at tomorrow, sent the night before.';

  @override
  String get onbInspirationLabel => 'A little something each day';

  @override
  String get inspirationHelp =>
      'Shown on your Today page. One a day, and it stays until midnight.';

  @override
  String get inspirationQuote => 'Quote';

  @override
  String get inspirationVerse => 'Bible verse';

  @override
  String get inspirationMix => 'Mix';

  @override
  String get inspirationNone => 'None';

  @override
  String get inspirationZenCredit => 'via ZenQuotes';

  @override
  String get settingsInspiration => 'Daily inspiration';

  @override
  String get typeIncome => 'Income';

  @override
  String get moneyNewIncomeTitle => 'New income';

  @override
  String get moneyEditIncomeTitle => 'Edit income';

  @override
  String get moneyIncomeDeleted => 'Income deleted';

  @override
  String get problemNeedsIncomeAmount => 'How much did you get?';

  @override
  String moneyIncomeMonth(String amount) {
    return 'Income this month: $amount';
  }

  @override
  String get settingsAiVoice => 'AI & Voice';

  @override
  String get settingsAiVoiceSub =>
      'Use your own Gemini, OpenAI or ElevenLabs keys';

  @override
  String get aiVoiceTitle => 'AI & Voice';

  @override
  String get aiVoiceIntro =>
      'Sela works without these. Add your own keys to make her smarter. Keys stay on this phone.';

  @override
  String get aiVoiceRightNow => 'Right now';

  @override
  String get aiVoiceTyping => 'Typing';

  @override
  String aiVoiceTypingWith(String name) {
    return 'Sela + $name when unsure';
  }

  @override
  String get aiVoiceTypingLocal => 'Sela reads it herself';

  @override
  String get aiVoiceOfflineSelaAlone => 'Offline: Sela alone';

  @override
  String get aiVoiceWorksOffline => 'Works offline';

  @override
  String get aiVoiceVoice => 'Voice';

  @override
  String get aiVoicePhone => 'Your phone\'s speech';

  @override
  String get aiVoicePhoneBackup => 'Phone speech as backup';

  @override
  String get aiVoicePhoneOffline => 'Works offline with a language pack';

  @override
  String get aiVoiceSmarter => 'Make her smarter';

  @override
  String get aiVoiceTextAi => 'Text AI';

  @override
  String get aiVoiceVoiceAi => 'Voice AI';

  @override
  String get aiVoiceNotSet => 'Not set';

  @override
  String get aiVoiceTextHint => 'Gemini, OpenAI, Claude or your own';

  @override
  String get aiVoiceVoiceHint => 'ElevenLabs, OpenAI, Groq or your own';

  @override
  String get aiVoiceAdd => 'Add';

  @override
  String get aiVoiceFix => 'Fix';

  @override
  String get aiVoiceChange => 'Change';

  @override
  String get aiStampNeedsKey => 'Needs a key';

  @override
  String get aiStampActive => 'Active';

  @override
  String get aiVoiceFooter =>
      'Verses and quotes come from Sela, no key needed.';

  @override
  String get aiPickTextSub =>
      'One at a time. If it fails, Sela reads it herself.';

  @override
  String get aiPickSelaOnly => 'Sela only';

  @override
  String get aiPickVoiceTitle => 'Voice engine';

  @override
  String get aiPickVoiceSub =>
      'One at a time. If it fails, Sela uses your phone.';

  @override
  String get aiGroupNoKey => 'No key needed';

  @override
  String get aiGroupYourKey => 'Your key';

  @override
  String get aiTagKeySet => 'Key set';

  @override
  String get aiTagNoKey => 'No key';

  @override
  String get aiProvGemini => 'Free key from Google AI Studio';

  @override
  String get aiProvOpenAi => 'GPT models';

  @override
  String get aiProvClaude => 'Anthropic Claude';

  @override
  String get aiProvOpenRouter => 'One key, many models';

  @override
  String get aiProvCustom => 'Any OpenAI-compatible address';

  @override
  String get aiProvElevenLabs => 'Best for mixed Indonesian and English';

  @override
  String get aiProvOpenAiVoice => 'Whisper and GPT transcription';

  @override
  String get aiProvGroq => 'Very fast Whisper';

  @override
  String get aiProvGeminiAudio => 'Uses your Gemini key';

  @override
  String aiKeyTitle(String name) {
    return '$name key';
  }

  @override
  String get aiKeyCustomTitle => 'Custom engine';

  @override
  String aiKeyGet(String name) {
    return 'Get a $name key';
  }

  @override
  String get aiKeyStartFrom => 'Start from';

  @override
  String get aiKeyBaseUrl => 'Base URL';

  @override
  String get aiKeyModel => 'Model';

  @override
  String get aiKeyField => 'API key';

  @override
  String get aiKeyFieldOptional => 'API key (optional)';

  @override
  String get aiKeySavedHint => 'A key is saved. Paste a new one to replace it.';

  @override
  String get aiKeyShow => 'Show key';

  @override
  String get aiKeyHide => 'Hide key';

  @override
  String aiKeyPrivacyText(String name) {
    return 'Lines Sela can\'t read go to $name under your account. The key is saved encrypted on this phone, never in backups.';
  }

  @override
  String aiKeyPrivacyVoice(String name) {
    return 'Your voice goes to $name under your account. The key is saved encrypted on this phone, never in backups.';
  }

  @override
  String get aiKeyRemove => 'Remove key';

  @override
  String get aiKeyNeedsKey => 'Paste your key first.';

  @override
  String get aiKeyNeedsUrl =>
      'Use HTTPS. Local HTTP is available only in debug builds; keys sent to another device require HTTPS. Leave credentials, query parameters and fragments out of the address.';

  @override
  String get aiKeyNotSaved => 'The key couldn\'t be saved on this phone.';

  @override
  String get aiKeyTest => 'Test';

  @override
  String get aiKeyTesting => 'Testing…';

  @override
  String get aiKeyTestOk => 'Key works';

  @override
  String get aiKeyTestInvalid => 'Key was rejected';

  @override
  String get aiKeyTestUsedUp => 'Quota used up';

  @override
  String aiKeyTestFailed(String name) {
    return 'Couldn\'t reach $name';
  }

  @override
  String get aiStampKeyInvalid => 'Key invalid';

  @override
  String get aiStampUsedUp => 'Used up';

  @override
  String aiUsageToday(int count) {
    return 'Today · $count requests';
  }

  @override
  String aiNowKeyRejected(String name) {
    return '$name key was rejected';
  }

  @override
  String aiNowUsedUp(String name) {
    return '$name is used up for now';
  }

  @override
  String get inputMic => 'Speak';

  @override
  String get inputMicStop => 'Stop listening';

  @override
  String get inputListening => 'Listening…';

  @override
  String get inputMicUnavailable =>
      'Sela can\'t hear you. Allow the microphone for Sela in your phone settings.';

  @override
  String get aiVoiceLanguage => 'I listen for';

  @override
  String get aiVoiceLangPhone => 'Auto';

  @override
  String get aiVoiceLangId => 'Indonesian';

  @override
  String get aiVoiceLangEn => 'English';

  @override
  String get inputListeningTapStop => 'Listening… tap stop when done';

  @override
  String get inputVoiceRetry => 'Didn\'t catch that. Say it again?';

  @override
  String aiQuotaCredits(String count) {
    return '$count credits left';
  }

  @override
  String aiQuotaMinutes(int minutes) {
    return '≈ $minutes min left';
  }

  @override
  String aiQuotaResets(String date) {
    return 'resets $date';
  }

  @override
  String get aiQuotaEstimate =>
      'An estimate from your remaining credits and what your last clip cost. Actual use can differ.';

  @override
  String get aiKeyNeedsModel =>
      'Enter the transcription model for this address.';

  @override
  String get aiVoiceTestHint =>
      'Say a short line, then tap stop. Test records up to 5 seconds and sends it to this engine using your quota. It does not save an item.';

  @override
  String get aiVoiceTestFailed =>
      'Couldn\'t transcribe the clip. Check the engine, model and connection, then try again.';

  @override
  String get termsTitle => 'Terms & privacy';

  @override
  String get termsLocalTitle => 'Your plans stay on this phone';

  @override
  String get termsLocalBody =>
      'Tasks, notes, timetable and money entries are stored on this device. Sela has no account or automatic sync. Exported backups contain unencrypted planning data, so keep them somewhere private. AI keys are stored separately in encrypted phone storage and are excluded from Sela backups. Restore keeps this device\'s AI providers and cannot switch AI on. Markdown previews hide images to prevent tracking and file access.';

  @override
  String get termsTextTitle => 'When you ask AI';

  @override
  String get termsTextBody =>
      'The local parser reads your input first. If it is unsure and Ask AI is on, your line and context such as the date, currency, course names and unrecognized My Rules lines can be sent to the configured text AI. Your whole database is not sent. Test also sends a small request to the selected provider. Released versions require HTTPS. Local HTTP is available only during development and sends text and audio without encryption. Check the preview before saving.';

  @override
  String get termsVoiceTitle => 'When you use the microphone';

  @override
  String get termsVoiceBody =>
      'The phone\'s speech service follows your phone\'s speech and language settings; it may use the internet. Offline recognition depends on your device and installed language packs. If you select a cloud voice engine, Sela records up to 30 seconds and sends the clip to that provider under your account. Voice Test sends a clip of up to 5 seconds. Temporary recordings are deleted after reading or cancellation. Closing a recorder or putting Sela in the background discards an unsent clip; a request already sent cannot be recalled. Voice fills the input and preview, without saving an item automatically. If cloud transcription fails, the next attempt uses phone speech and you need to say the line again.';

  @override
  String get termsUsageTitle => 'Your provider and usage';

  @override
  String get termsUsageBody =>
      'Optional AI requests follow your provider\'s data practices, limits and pricing. Check those before adding a key or using a custom address. Sela\'s request and token counts reset when the app restarts. ElevenLabs credits come from your account; estimated minutes use the measured cost of a clip and can differ from actual use.';

  @override
  String get aiVoiceAutoHint => 'Auto follows your phone’s language.';

  @override
  String get aiVoiceIdHint => 'Sela listens for Indonesian.';

  @override
  String get aiVoiceEnHint => 'Sela listens for English.';

  @override
  String get wishStubBuy => 'BUY';

  @override
  String get wishStubTry => 'TRY';

  @override
  String get noteTicketHeading => 'A note to keep';

  @override
  String get noteTicketPersonal => 'Personal';

  @override
  String get settingsGotIt => 'Got it suggestions';

  @override
  String get settingsGotItHint => 'Show meal and rest suggestions on Today.';

  @override
  String get notifPermissionDenied =>
      'Permission was not granted. Enable Sela notifications in your phone’s settings.';

  @override
  String get inputCancelHint =>
      'Cancel only this occurrence. Other dates stay unchanged.';

  @override
  String get actionConfirm => 'Confirm';
}
