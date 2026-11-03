import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/briefing_facts.dart';
import 'package:sela/domain/engines/briefing_texts.dart';
import 'package:sela/domain/entities/time_types.dart';

String _day(LocalDate d) => 'Fri ';

void main() {
  const en = EnBriefingTexts();
  const id = IdBriefingTexts();

  test('of() picks Indonesian for id, English otherwise', () {
    expect(BriefingTexts.of('id'), isA<IdBriefingTexts>());
    expect(BriefingTexts.of('en'), isA<EnBriefingTexts>());
    expect(BriefingTexts.of('ms'), isA<EnBriefingTexts>());
    expect(en.weekdays, hasLength(7));
    expect(id.weekdays.first, 'Sen');
  });

  test('titles and free days', () {
    expect(en.morningTitle(''), 'Morning!');
    expect(en.morningTitle('Gartt'), 'Morning, Gartt!');
    expect(id.morningTitle(''), 'Pagi!');
    expect(id.morningTitle('Gartt'), 'Pagi, Gartt!');
    expect(en.tomorrowTitle(), 'A little peek at tomorrow');
    expect(id.tomorrowTitle(), 'Intip besok');
    expect(en.closeDayTitle(), 'Close the day');
    expect(id.closeDayTitle(), 'Tutup hari');
    expect(en.freeTomorrow(), contains('Nothing scheduled'));
    expect(id.freeTomorrow(), contains('hari bebas'));
  });

  test('class counts', () {
    expect(en.classesToday(0), 'No classes today');
    expect(en.classesToday(1), '1 class today');
    expect(en.classesToday(3), '3 classes today');
    expect(en.classesTomorrow(0), "Tomorrow's looking clear");
    expect(en.classesTomorrow(1), '1 class tomorrow');
    expect(en.classesTomorrow(2), '2 classes tomorrow');
    expect(id.classesToday(0), 'Hari ini nggak ada kelas');
    expect(id.classesToday(2), 'Hari ini 2 kelas');
    expect(id.classesTomorrow(0), 'Besok nggak ada kelas');
    expect(id.classesTomorrow(2), 'Besok: 2 kelas');
  });

  test('every class change kind, with and without a venue', () {
    ClassChange c(ClassChangeKind k, {String? venue}) => ClassChange(
      kind: k,
      code: 'SWE403',
      newDate: const LocalDate(2026, 10, 23),
      startMinutes: 14 * 60,
      venue: venue,
    );
    expect(en.change(c(ClassChangeKind.cancelled), _day), 'SWE403 cancelled');
    expect(
      en.change(c(ClassChangeKind.moved, venue: 'B2'), _day),
      'SWE403 moved to Fri 14:00 · B2',
    );
    expect(
      en.change(c(ClassChangeKind.movedHere), _day),
      'SWE403 moved to 14:00',
    );
    expect(
      en.change(c(ClassChangeKind.roomChanged), _day),
      'SWE403 moved to ?',
    );
    expect(
      en.change(c(ClassChangeKind.replacement, venue: ''), _day),
      'replacement SWE403 at 14:00',
    );
    expect(id.change(c(ClassChangeKind.cancelled), _day), 'SWE403 batal');
    expect(
      id.change(c(ClassChangeKind.moved), _day),
      'SWE403 dipindah ke Fri 14:00',
    );
    expect(
      id.change(c(ClassChangeKind.movedHere, venue: 'B2'), _day),
      'SWE403 pindah ke jam 14:00 · B2',
    );
    expect(
      id.change(c(ClassChangeKind.roomChanged, venue: 'B2'), _day),
      'SWE403 pindah ke B2',
    );
    expect(
      id.change(c(ClassChangeKind.replacement), _day),
      'kelas pengganti SWE403 jam 14:00',
    );
  });

  test('events, deadlines and spending', () {
    expect(en.events(['Club 18:00', 'Gym']), 'Events: Club 18:00, Gym.');
    expect(id.events(['Rapat']), 'Acara: Rapat.');
    expect(en.deadline('Lab', 0), 'Lab due today');
    expect(en.deadline('Lab', 1), 'Lab due tomorrow');
    expect(en.deadline('Lab', 2), 'Lab due in 2 days');
    expect(id.deadline('Lab', 0), 'Lab tenggat hari ini');
    expect(id.deadline('Lab', 1), 'Lab tenggat besok');
    expect(id.deadline('Lab', 2), 'Lab tenggat lusa');
    expect(id.deadline('Lab', 5), 'Lab tenggat 5 hari lagi');
    expect(en.spentToday(null), 'No spending recorded today.');
    expect(en.spentToday('RM8.50'), "Today's spending: RM8.50.");
    expect(id.spentToday(null), 'Belum ada pengeluaran hari ini.');
    expect(id.spentToday('Rp15.000'), 'Pengeluaran hari ini: Rp15.000.');
  });

  test('close-the-day lines', () {
    for (final t in [en, id]) {
      final lines = {
        t.closeDayTasks(0, 0),
        t.closeDayTasks(1, 1),
        t.closeDayTasks(3, 3),
        t.closeDayTasks(1, 3),
      };
      expect(lines, hasLength(4), reason: t.runtimeType.toString());
    }
    expect(en.closeDayTasks(3, 3), 'All tasks done. You did it!');
    expect(id.closeDayTasks(1, 3), contains('1 dari 3'));
  });

  test('reminder texts', () {
    expect(en.classReminderTitle('SWE403', 15), 'SWE403 in 15 min');
    expect(id.classReminderTitle('SWE403', 15), 'SWE403 15 menit lagi');
    expect(en.classStatus(ClassChangeKind.roomChanged), 'room changed');
    expect(en.classStatus(ClassChangeKind.replacement), 'replacement');
    expect(en.classStatus(ClassChangeKind.moved), 'moved');
    expect(id.classStatus(ClassChangeKind.roomChanged), 'ganti ruang');
    expect(id.classStatus(ClassChangeKind.replacement), 'kelas pengganti');
    expect(id.classStatus(ClassChangeKind.movedHere), 'dipindah');
    expect(en.taskReminderTitle('Lab'), "It's time for Lab!");
    expect(id.taskReminderTitle('Lab'), 'Waktunya: Lab');
    expect(en.eventStarts('14:00'), 'Starts at 14:00');
    expect(id.eventStarts('14:00'), 'Mulai jam 14:00');
    expect(en.now(), 'Scheduled for now');
    expect(id.now(), 'Dijadwalkan sekarang');
  });
}
