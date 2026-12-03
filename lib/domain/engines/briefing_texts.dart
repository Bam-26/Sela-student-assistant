import '../entities/time_types.dart';
import 'briefing_facts.dart';

/// Sela's briefing sentences in one language (DESIGN "Voice": short, warm,
/// never guilt-tripping). Pure Dart so notifications can be composed
/// without a BuildContext. [BriefingTexts.of] picks English or Indonesian.
abstract class BriefingTexts {
  const BriefingTexts();

  /// `id` → Indonesian, anything else → English.
  factory BriefingTexts.of(String languageCode) =>
      languageCode == 'id' ? const IdBriefingTexts() : const EnBriefingTexts();

  /// Short weekday names, Monday first.
  List<String> get weekdays;

  String morningTitle(String name);
  String tomorrowTitle();
  String closeDayTitle();

  String freeToday();
  String freeTomorrow();

  /// "3 classes today" / "Tomorrow: 2 classes" (no final period).
  String classesToday(int count);
  String classesTomorrow(int count);

  String change(ClassChange c, String Function(LocalDate) dayLabel);
  String events(List<String> entries);

  /// Planned work on tasks that day ("Work sessions: Report 14:00.").
  String workSessions(List<String> entries);

  /// [daysAway] counted from the day Sela is speaking (0 = today).
  String deadline(String title, int daysAway);
  String spentToday(String? amount);

  String closeDayTasks(int done, int total);

  String classReminderTitle(String code, int minutes);
  String classStatus(ClassChangeKind kind);
  String taskReminderTitle(String title);
  String eventStarts(String time);
  String now();

  /// "SWE403 moved to Fri 14:00 · B2" helper parts.
  String at(int minutes) => MinutesOfDay.format(minutes);
  String withVenue(String text, String? venue) =>
      venue == null || venue.isEmpty ? text : '$text · $venue';
}

class EnBriefingTexts extends BriefingTexts {
  const EnBriefingTexts();

  @override
  List<String> get weekdays => const [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  String morningTitle(String name) =>
      name.isEmpty ? 'Morning!' : 'Morning, $name!';
  @override
  String tomorrowTitle() => 'A little peek at tomorrow';
  @override
  String closeDayTitle() => 'Close the day';

  @override
  String freeToday() => 'Free day — no classes, no deadlines. Enjoy it!';
  @override
  String freeTomorrow() => 'Nothing scheduled tomorrow. Sleep well!';

  @override
  String classesToday(int count) => switch (count) {
    0 => 'No classes today',
    1 => '1 class today',
    _ => '$count classes today',
  };
  @override
  String classesTomorrow(int count) => switch (count) {
    0 => "Tomorrow's looking clear",
    1 => '1 class tomorrow',
    _ => '$count classes tomorrow',
  };

  @override
  String change(ClassChange c, String Function(LocalDate) dayLabel) =>
      switch (c.kind) {
        ClassChangeKind.cancelled => '${c.code} cancelled',
        ClassChangeKind.moved => withVenue(
          '${c.code} moved to ${dayLabel(c.newDate!)}${at(c.startMinutes!)}',
          c.venue,
        ),
        ClassChangeKind.movedHere => withVenue(
          '${c.code} moved to ${at(c.startMinutes!)}',
          c.venue,
        ),
        ClassChangeKind.roomChanged => '${c.code} moved to ${c.venue ?? '?'}',
        ClassChangeKind.replacement => withVenue(
          'replacement ${c.code} at ${at(c.startMinutes!)}',
          c.venue,
        ),
      };

  @override
  String events(List<String> entries) => 'Events: ${entries.join(', ')}.';

  @override
  String workSessions(List<String> entries) =>
      'Work sessions: ${entries.join(', ')}.';

  @override
  String deadline(String title, int daysAway) => switch (daysAway) {
    0 => '$title due today',
    1 => '$title due tomorrow',
    _ => '$title due in $daysAway days',
  };

  @override
  String spentToday(String? amount) => amount == null
      ? 'No spending recorded today.'
      : "Today's spending: $amount.";

  @override
  String closeDayTasks(int done, int total) {
    if (total == 0) return 'No tasks today — nice and light.';
    if (done == total) {
      return total == 1
          ? 'One down! Nice work!'
          : 'All tasks done. You did it!';
    }
    return '$done of $total tasks done — the rest can move to tomorrow.';
  }

  @override
  String classReminderTitle(String code, int minutes) =>
      '$code in $minutes min';
  @override
  String classStatus(ClassChangeKind kind) => switch (kind) {
    ClassChangeKind.roomChanged => 'room changed',
    ClassChangeKind.replacement => 'replacement',
    _ => 'moved',
  };
  @override
  String taskReminderTitle(String title) => "It's time for $title!";
  @override
  String eventStarts(String time) => 'Starts at $time';
  @override
  String now() => 'Scheduled for now';
}

class IdBriefingTexts extends BriefingTexts {
  const IdBriefingTexts();

  @override
  List<String> get weekdays => const [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  @override
  String morningTitle(String name) => name.isEmpty ? 'Pagi!' : 'Pagi, $name!';
  @override
  String tomorrowTitle() => 'Intip besok';
  @override
  String closeDayTitle() => 'Tutup hari';

  @override
  String freeToday() =>
      'Hari bebas — nggak ada kelas, nggak ada tenggat. Nikmati ya!';
  @override
  String freeTomorrow() =>
      'Besok hari bebas — nggak ada kelas, nggak ada tenggat. Tidur nyenyak!';

  @override
  String classesToday(int count) =>
      count == 0 ? 'Hari ini nggak ada kelas' : 'Hari ini $count kelas';
  @override
  String classesTomorrow(int count) =>
      count == 0 ? 'Besok nggak ada kelas' : 'Besok: $count kelas';

  @override
  String change(ClassChange c, String Function(LocalDate) dayLabel) =>
      switch (c.kind) {
        ClassChangeKind.cancelled => '${c.code} batal',
        ClassChangeKind.moved => withVenue(
          '${c.code} dipindah ke ${dayLabel(c.newDate!)}${at(c.startMinutes!)}',
          c.venue,
        ),
        ClassChangeKind.movedHere => withVenue(
          '${c.code} pindah ke jam ${at(c.startMinutes!)}',
          c.venue,
        ),
        ClassChangeKind.roomChanged => '${c.code} pindah ke ${c.venue ?? '?'}',
        ClassChangeKind.replacement => withVenue(
          'kelas pengganti ${c.code} jam ${at(c.startMinutes!)}',
          c.venue,
        ),
      };

  @override
  String events(List<String> entries) => 'Acara: ${entries.join(', ')}.';

  @override
  String workSessions(List<String> entries) =>
      'Sesi kerja: ${entries.join(', ')}.';

  @override
  String deadline(String title, int daysAway) => switch (daysAway) {
    0 => '$title tenggat hari ini',
    1 => '$title tenggat besok',
    2 => '$title tenggat lusa',
    _ => '$title tenggat $daysAway hari lagi',
  };

  @override
  String spentToday(String? amount) => amount == null
      ? 'Belum ada pengeluaran hari ini.'
      : 'Pengeluaran hari ini: $amount.';

  @override
  String closeDayTasks(int done, int total) {
    if (total == 0) return 'Hari ini nggak ada tugas — santai.';
    if (done == total) {
      return total == 1
          ? 'Tugasnya beres. Mantap!'
          : 'Semua $total tugas beres. Mantap!';
    }
    return '$done dari $total tugas beres — sisanya bisa pindah ke besok.';
  }

  @override
  String classReminderTitle(String code, int minutes) =>
      '$code $minutes menit lagi';
  @override
  String classStatus(ClassChangeKind kind) => switch (kind) {
    ClassChangeKind.roomChanged => 'ganti ruang',
    ClassChangeKind.replacement => 'kelas pengganti',
    _ => 'dipindah',
  };
  @override
  String taskReminderTitle(String title) => 'Waktunya: $title';
  @override
  String eventStarts(String time) => 'Mulai jam $time';
  @override
  String now() => 'Dijadwalkan sekarang';
}
