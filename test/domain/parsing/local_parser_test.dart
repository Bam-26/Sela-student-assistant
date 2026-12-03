import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/course.dart';
import 'package:sela/domain/entities/expense.dart';
import 'package:sela/domain/entities/item.dart' show WishKind;
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/parsing/local_parser.dart';
import 'package:sela/domain/parsing/parse_result.dart';

import '../../helpers/fake_clock.dart';

/// Monday 19 Oct 2026, 10:00 (week 5 of the sample semester).
final clock = FakeClock(DateTime(2026, 10, 19, 10));

const dataMining = Course(id: 'c-dm', code: 'SWE403', title: 'Data Mining');
const testing = Course(id: 'c-st', code: 'SWE404', title: 'Software Testing');
const fyp = Course(id: 'c-fyp', code: 'FYP401', title: 'Final Year Project');
const courses = [dataMining, testing, fyp];

LocalDate d(int month, int day) => LocalDate(2026, month, day);
int hm(int h, [int m = 0]) => h * 60 + m;

/// One table row: the input and the fields that must match.
class Case {
  Case(
    this.input, {
    this.type,
    this.title,
    this.date,
    this.noDate = false,
    this.start,
    this.end,
    this.dueAt,
    this.estimate,
    this.venue,
    this.courseId,
    this.amount,
    this.currency,
    this.category,
    this.minConfidence,
    this.maxConfidence,
    this.currencySetting = 'MYR',
    this.withCourses = true,
  });

  final String input;
  final ParseType? type;
  final String? title;
  final LocalDate? date;
  final bool noDate;
  final int? start;
  final int? end;
  final DateTime? dueAt;
  final int? estimate;
  final String? venue;
  final String? courseId;
  final int? amount;
  final String? currency;
  final ExpenseCategory? category;
  final double? minConfidence;
  final double? maxConfidence;
  final String currencySetting;
  final bool withCourses;
}

final cases = <Case>[
  // ---- Required examples (increment 06) ----
  Case(
    'besok jam 2 kelas pengganti Software Testing di A3-204',
    type: ParseType.classExtra,
    date: d(10, 20),
    start: hm(14),
    venue: 'A3-204',
    courseId: 'c-st',
    title: 'Software Testing',
  ),
  Case(
    'besok jam 2 kelas pengganti Software Testing di A3-204',
    withCourses: false,
    type: ParseType.event,
    date: d(10, 20),
    start: hm(14),
    venue: 'A3-204',
    title: 'kelas pengganti Software Testing',
  ),
  Case(
    'kumpul laporan FYP jumat',
    type: ParseType.task,
    title: 'kumpul laporan FYP',
    date: d(10, 23),
    dueAt: DateTime(2026, 10, 23, 23, 59),
  ),
  Case(
    'ide: fitur filter wifi buat CafeGo',
    type: ParseType.note,
    title: 'fitur filter wifi buat CafeGo',
    minConfidence: 0.8,
  ),
  Case(
    'makan 15rb',
    currencySetting: 'IDR',
    type: ParseType.expense,
    amount: 15000,
    currency: 'IDR',
    category: ExpenseCategory.food,
    title: 'makan',
  ),
  Case(
    'grab 8.5',
    type: ParseType.expense,
    amount: 850,
    currency: 'MYR',
    category: ExpenseCategory.transport,
  ),
  Case(
    'RM12 lunch',
    type: ParseType.expense,
    amount: 1200,
    currency: 'MYR',
    category: ExpenseCategory.food,
    title: 'lunch',
  ),
  Case(
    'kopi 4,50',
    type: ParseType.expense,
    amount: 450,
    category: ExpenseCategory.drink,
  ),
  Case('mau coba cafe Y nanti', type: ParseType.someday, title: 'cafe Y'),
  Case(
    'Data Mining batal rabu',
    type: ParseType.classCancel,
    courseId: 'c-dm',
    date: d(10, 21),
    minConfidence: 0.8,
  ),
  Case(
    'meeting 10-12 sabtu @library',
    type: ParseType.event,
    title: 'meeting',
    date: d(10, 24),
    start: hm(10),
    end: hm(12),
    venue: 'library',
  ),
  Case(
    'tomorrow 9am gym',
    type: ParseType.event,
    title: 'gym',
    date: d(10, 20),
    start: hm(9),
  ),
  Case(
    'esok pukul 8 malam',
    type: ParseType.event,
    date: d(10, 20),
    start: hm(20),
  ),
  Case('jam 14.30', type: ParseType.event, start: 870),
  Case('2pm-4pm', start: 840, end: 960),
  Case(
    'submit report next friday 2 jam',
    type: ParseType.task,
    title: 'submit report',
    date: d(10, 30),
    dueAt: DateTime(2026, 10, 30, 23, 59),
  ),
  Case('25/10 presentation', date: d(10, 25), title: 'presentation'),
  Case(
    'Oct 31 deadline essay',
    type: ParseType.task,
    date: d(10, 31),
    dueAt: DateTime(2026, 10, 31, 23, 59),
  ),
  Case(
    'asdkj qwpoe zzxv',
    type: ParseType.task,
    title: 'asdkj qwpoe zzxv',
    maxConfidence: 0.59,
  ),

  // ---- Relative days ----
  Case('today 3pm call mum', date: d(10, 19), start: hm(15)),
  Case('hari ini jam 4 rapat', date: d(10, 19), start: hm(16)),
  Case('hari ni pukul 5 futsal', date: d(10, 19), start: hm(17)),
  Case('besok kumpul tugas', type: ParseType.task, date: d(10, 20)),
  Case('lusa jam 10 dentist', date: d(10, 21), start: hm(10)),
  Case('day after tomorrow 11am interview', date: d(10, 21), start: hm(11)),
  Case('submit essay in 3 days', type: ParseType.task, date: d(10, 22)),
  Case('kumpul tugas 2 hari lagi', type: ParseType.task, date: d(10, 21)),

  // ---- Weekdays (EN / ID / MS) ----
  Case('due thursday lab sheet', type: ParseType.task, date: d(10, 22)),
  Case('kumpul tugas kamis', type: ParseType.task, date: d(10, 22)),
  Case('hantar assignment khamis', type: ParseType.task, date: d(10, 22)),
  Case('submit quiz selasa', type: ParseType.task, date: d(10, 20)),
  Case('deadline tugas isnin', type: ParseType.task, date: d(10, 19)),
  Case('kumpul poster ahad', type: ParseType.task, date: d(10, 25)),
  Case('kumpul poster minggu', type: ParseType.task, date: d(10, 25)),
  Case('submit draft jumaat', type: ParseType.task, date: d(10, 23)),
  Case('submit draft next monday', type: ParseType.task, date: d(10, 26)),
  Case('kumpul makalah jumat depan', type: ParseType.task, date: d(10, 30)),
  Case(
    'kumpul makalah rabu minggu depan',
    type: ParseType.task,
    date: d(10, 28),
  ),
  Case('kumpul proposal minggu depan', type: ParseType.task, date: d(10, 26)),
  Case('submit proposal next week', type: ParseType.task, date: d(10, 26)),
  Case('on saturday 9am hike', date: d(10, 24), start: hm(9)),

  // ---- Explicit dates ----
  Case('25 Okt kumpul laporan', type: ParseType.task, date: d(10, 25)),
  Case('submit on 3 November', type: ParseType.task, date: d(11, 3)),
  Case('Nov 5 deadline poster', type: ParseType.task, date: d(11, 5)),
  Case(
    'tenggat 2/1 skripsi',
    type: ParseType.task,
    date: const LocalDate(2027, 1, 2),
  ),
  Case(
    'due 15/10/2027 thesis',
    type: ParseType.task,
    date: const LocalDate(2027, 10, 15),
  ),
  Case('kumpul tanggal 28', type: ParseType.task, date: d(10, 28)),
  Case('12 Disember final exam', date: d(12, 12)),

  // ---- Times ----
  Case('jam 2 rapat himpunan', start: hm(14), date: d(10, 19)),
  Case('pukul 9 seminar', start: hm(9), date: d(10, 20)),
  Case('call dosen 14:00', start: hm(14)),
  Case('jam 2-4 belajar bareng', start: hm(14), end: hm(16)),
  Case('workshop 2-4pm', start: hm(14), end: hm(16)),
  Case('dinner 7.30pm', type: ParseType.event, start: hm(19, 30)),
  Case('jam 8 pagi lari', start: hm(8)),
  Case('jam 2 siang makan bareng', start: hm(14)),
  Case('sore jam 5 main', start: hm(17)),
  Case('jam 12 lunch meeting', start: hm(12)),
  Case('11am-1pm workshop', start: hm(11), end: hm(13)),
  Case('study group 3pm for 90 min', start: hm(15), end: hm(16, 30)),

  // ---- Durations ----
  Case('kerjakan tugas DM 90 menit', type: ParseType.task),
  Case('finish slides 1.5h', type: ParseType.task),
  Case('selesaikan laporan 2 jam 30 menit'),

  // ---- Venue ----
  Case('rapat jam 3 di perpustakaan', venue: 'perpustakaan', start: hm(15)),
  Case('meet at Starbucks Sunway 4pm', venue: 'Starbucks Sunway'),
  Case('consultation 2pm A1#102', venue: 'A1#102'),
  Case('jam 10 B2-101 tutorial', venue: 'B2-101'),

  // ---- Class changes ----
  Case(
    'SWE403 cancelled friday',
    type: ParseType.classCancel,
    courseId: 'c-dm',
    date: d(10, 23),
  ),
  Case(
    'kelas data mining libur',
    type: ParseType.classCancel,
    courseId: 'c-dm',
    noDate: true,
  ),
  // Everyday Indonesian "dicancel" (2026-12-03).
  Case(
    'kelas data mining dicancel besok',
    type: ParseType.classCancel,
    courseId: 'c-dm',
    date: d(10, 20),
  ),
  Case(
    'SWE403 dicancelkan friday',
    type: ParseType.classCancel,
    courseId: 'c-dm',
    date: d(10, 23),
  ),
  Case(
    'replacement class SWE404 thursday 3-5pm at B2-101',
    type: ParseType.classExtra,
    courseId: 'c-st',
    date: d(10, 22),
    start: hm(15),
    end: hm(17),
    venue: 'B2-101',
  ),
  Case(
    'kelas ganti Mining sabtu jam 9',
    type: ParseType.classExtra,
    courseId: 'c-dm',
    date: d(10, 24),
    start: hm(9),
  ),

  // ---- Money ----
  Case(
    'Rp15.000 parkir',
    amount: 15000,
    currency: 'IDR',
    category: ExpenseCategory.transport,
  ),
  Case(
    'makan 15 ribu',
    currencySetting: 'IDR',
    amount: 15000,
    category: ExpenseCategory.food,
  ),
  Case(
    'beli buku 25k',
    currencySetting: 'IDR',
    amount: 25000,
    category: ExpenseCategory.shopping,
  ),
  Case('RM15 nasi lemak', amount: 1500, category: ExpenseCategory.food),
  Case(
    'bayar wifi 30',
    type: ParseType.expense,
    amount: 3000,
    category: ExpenseCategory.bills,
  ),
  Case('coffee 12.90', amount: 1290, category: ExpenseCategory.drink),
  Case(
    '12 ringgit taxi',
    amount: 1200,
    currency: 'MYR',
    category: ExpenseCategory.transport,
  ),
  Case('spent 20 on stuff', amount: 2000, category: ExpenseCategory.other),
  Case(
    '7.50 laundry',
    type: ParseType.expense,
    amount: 750,
    category: ExpenseCategory.bills,
  ),

  // ---- Notes / someday ----
  Case(
    'note: ask Dr Lim about the dataset',
    type: ParseType.note,
    title: 'ask Dr Lim about the dataset',
  ),
  Case(
    'catat password wifi lab',
    type: ParseType.note,
    title: 'password wifi lab',
  ),
  Case('someday learn guitar', type: ParseType.someday, title: 'learn guitar'),
  Case('kapan-kapan ke Penang', type: ParseType.someday),
  Case('nanti jam 3 rapat', type: ParseType.event, start: hm(15)),

  // ---- More student sentences (polish-2) ----
  Case(
    'quiz SWE404 next tuesday 10am',
    courseId: 'c-st',
    date: d(10, 27),
    start: hm(10),
  ),
  Case(
    'assignment Data Mining due sunday',
    type: ParseType.task,
    courseId: 'c-dm',
    date: d(10, 25),
  ),
  Case(
    'besok jam 7 malam belajar kelompok di kos',
    type: ParseType.event,
    date: d(10, 20),
    start: hm(19),
    venue: 'kos',
  ),
  Case(
    'presentasi FYP kamis jam 10.30',
    courseId: 'c-fyp',
    date: d(10, 22),
    start: hm(10, 30),
  ),
  Case(
    'lab report due wed 11:59pm',
    type: ParseType.task,
    date: d(10, 21),
    dueAt: DateTime(2026, 10, 21, 23, 59),
  ),
  Case('gym 6-7am tomorrow', date: d(10, 20), start: hm(6), end: hm(7)),
  Case(
    'esok kelas Software Testing dibatalkan',
    type: ParseType.classCancel,
    courseId: 'c-st',
    date: d(10, 20),
  ),
  Case(
    'no class SWE403 tomorrow',
    type: ParseType.classCancel,
    courseId: 'c-dm',
    date: d(10, 20),
  ),
  Case(
    'jumpa supervisor khamis pukul 3 petang',
    type: ParseType.event,
    date: d(10, 22),
    start: hm(15),
  ),
  Case(
    'kumpul tugas statistik 3 hari lagi',
    type: ParseType.task,
    date: d(10, 22),
  ),
  Case(
    'ojek 12rb',
    currencySetting: 'IDR',
    amount: 12000,
    category: ExpenseCategory.transport,
  ),
  Case('beli pulsa 50rb', currencySetting: 'IDR', amount: 50000),
  Case('teh tarik RM2.50', amount: 250, category: ExpenseCategory.drink),
  // Food is checked first, so a meal with a drink stays food.
  Case('nasi lemak teh tarik 8', amount: 800, category: ExpenseCategory.food),
  Case('boba 12', amount: 1200, category: ExpenseCategory.drink),
  Case(
    'nonton bioskop 35rb',
    currencySetting: 'IDR',
    amount: 35000,
    category: ExpenseCategory.entertainment,
  ),
  // Entertainment is checked before bills.
  Case(
    'langganan netflix 54.90',
    amount: 5490,
    category: ExpenseCategory.entertainment,
  ),
  Case('kuota 30', amount: 3000, category: ExpenseCategory.bills),
  Case('bus fare 3.20', amount: 320, category: ExpenseCategory.transport),
  Case('paid rent RM450', amount: 45000, category: ExpenseCategory.bills),
  Case(
    'idea: app to split bills with housemates',
    type: ParseType.note,
    title: 'app to split bills with housemates',
  ),
  Case('one day visit Langkawi', type: ParseType.someday),
  Case('study for midterm 3 hours', type: ParseType.task),
  Case(
    'meeting with group 8pm at library',
    type: ParseType.event,
    start: hm(20),
    venue: 'library',
  ),
  Case('deadline proposal 1 Nov', type: ParseType.task, date: d(11, 1)),
  Case('sarapan jam 7 pagi besok', date: d(10, 20), start: hm(7)),
  Case(
    'ulangkaji SWE403 malam ni jam 9',
    courseId: 'c-dm',
    date: d(10, 19),
    start: hm(21),
  ),
];

ParseResult parse(Case c) => LocalParser(
  clock: clock,
  courses: c.withCourses ? courses : const [],
  settings: AppSettings(currency: c.currencySetting),
).parse(c.input);

void main() {
  test('the table has at least 60 cases', () {
    expect(cases.length, greaterThanOrEqualTo(60));
  });

  for (final (i, c) in cases.indexed) {
    test('#$i "${c.input}"', () {
      final r = parse(c);
      final why = r.toString();
      if (c.type != null) expect(r.type, c.type, reason: why);
      if (c.title != null) expect(r.title, c.title, reason: why);
      if (c.date != null) expect(r.date, c.date, reason: why);
      if (c.noDate) expect(r.date, isNull, reason: why);
      if (c.start != null) expect(r.start, c.start, reason: why);
      if (c.end != null) expect(r.end, c.end, reason: why);
      if (c.dueAt != null) expect(r.dueAt, c.dueAt, reason: why);
      if (c.estimate != null) {
        expect(r.estimateMinutes, c.estimate, reason: why);
      }
      if (c.venue != null) expect(r.venue, c.venue, reason: why);
      if (c.courseId != null) expect(r.courseId, c.courseId, reason: why);
      if (c.amount != null) {
        expect(r.type, ParseType.expense, reason: why);
        expect(r.amountMinor, c.amount, reason: why);
      }
      if (c.currency != null) expect(r.currency, c.currency, reason: why);
      if (c.category != null) expect(r.category, c.category, reason: why);
      if (c.minConfidence != null) {
        expect(
          r.confidence,
          greaterThanOrEqualTo(c.minConfidence!),
          reason: why,
        );
      }
      if (c.maxConfidence != null) {
        expect(r.confidence, lessThanOrEqualTo(c.maxConfidence!), reason: why);
      }
    });
  }

  group('spans and confidence', () {
    test('matched spans cover the recognised words', () {
      const text = 'meeting 10-12 sabtu @library';
      final r = LocalParser(clock: clock).parse(text);
      String part(SpanKind k) {
        final s = r.matchedSpans.firstWhere((s) => s.kind == k);
        return text.substring(s.start, s.end);
      }

      expect(part(SpanKind.time), '10-12');
      expect(part(SpanKind.date), 'sabtu');
      expect(part(SpanKind.venue), 'library');
    });

    test('clear inputs reach the auto-save threshold', () {
      final p = LocalParser(clock: clock, courses: courses);
      for (final text in ['RM12 lunch', 'tomorrow 9am gym', 'ide: x y']) {
        expect(
          p.parse(text).confidence,
          greaterThanOrEqualTo(LocalParser.autoSaveThreshold),
          reason: text,
        );
      }
    });

    test('a passed time without a date means tomorrow', () {
      final r = LocalParser(clock: clock).parse('jam 9 gym');
      expect(r.date, d(10, 20));
      expect(r.start, hm(9));
    });

    test('tags are collected and removed from the title', () {
      final r = LocalParser(clock: clock).parse('kumpul laporan #fyp besok');
      expect(r.tags, ['fyp']);
      expect(r.title, 'kumpul laporan');
    });

    test('a short name matches only when one course owns it', () {
      final p = LocalParser(clock: clock, courses: courses);
      // "fyp": FYP401's code letters and Final Year Project's initials.
      expect(p.parse('fyp meeting jumat').courseId, 'c-fyp');
      // "SWE" is the prefix of both SWE403 and SWE404: no guess.
      expect(p.parse('swe quiz jumat').courseId, isNull);
      // Initials shorter than 3 letters ("dm", "st") are ignored.
      expect(p.parse('st quiz jumat').courseId, isNull);
    });

    test('one shared word is a course only when the text is about a class', () {
      final p = LocalParser(clock: clock, courses: courses);
      // "data" is only in Data Mining, but a task about big data is not it.
      expect(p.parse('tugas big data besok').courseId, isNull);
      expect(p.parse('meeting testing team jumat jam 3').courseId, isNull);
      // The full title still matches anywhere.
      expect(p.parse('tugas data mining besok').courseId, 'c-dm');
      // With a class cue, one distinctive word is enough.
      expect(p.parse('kelas ganti Mining sabtu jam 9').courseId, 'c-dm');
    });

    group('end times', () {
      final parser = LocalParser(clock: clock, courses: courses);

      void expectNowUntil(String input, String title, int end) {
        final r = parser.parse(input);
        expect(r.type, ParseType.event, reason: input);
        expect(r.title, title, reason: input);
        expect(r.date, d(10, 19), reason: input);
        expect(r.start, hm(10), reason: input);
        expect(r.end, end, reason: input);
      }

      test('an end alone runs from now until then', () {
        expectNowUntil('ada kelas malem sampe 9', 'kelas', hm(21));
        expectNowUntil('rapat sampai jam 4', 'rapat', hm(16));
        expectNowUntil('meeting until 5pm', 'meeting', hm(17));
        expectNowUntil('belajar hingga 3', 'belajar', hm(15));
        expectNowUntil('belajar s/d jam 3', 'belajar', hm(15));
        expectNowUntil('study till 5pm', 'study', hm(17));
        expectNowUntil('meeting to 5pm', 'meeting', hm(17));
      });

      test('an end alone is confident enough to skip the AI', () {
        expect(
          parser.parse('ada kelas malem sampe 9').confidence,
          greaterThanOrEqualTo(LocalParser.aiThreshold),
        );
      });

      test('a start and an end stay a range', () {
        final r = parser.parse('belajar jam 7 hingga 9 malam');
        expect(r.type, ParseType.event);
        expect(r.title, 'belajar');
        expect(r.start, hm(19));
        expect(r.end, hm(21));
        final split = parser.parse('belajar jam 7 malam sampai 9');
        expect(split.title, 'belajar');
        expect(split.start, hm(19));
        expect(split.end, hm(21));
      });

      test('a bare morning hour that passed means the evening', () {
        expectNowUntil('nonton sampe 9', 'nonton', hm(21));
      });

      test('an end that has passed asks for a start', () {
        final late = LocalParser(clock: FakeClock(DateTime(2026, 10, 19, 20)));
        final r = late.parse('rapat sampai jam 4');
        expect(r.type, ParseType.event);
        expect(r.date, d(10, 20));
        expect(r.start, isNull);
        expect(r.end, hm(16));
      });

      test('an end on another day asks for a start', () {
        final r = parser.parse('rapat besok sampai jam 4');
        expect(r.type, ParseType.event);
        expect(r.date, d(10, 20));
        expect(r.start, isNull);
        expect(r.end, hm(16));
      });

      test('a deadline is due at that time', () {
        final r = parser.parse('kumpul tugas sampai jam 4');
        expect(r.type, ParseType.task);
        expect(r.dueAt, DateTime(2026, 10, 19, 16));
      });

      test('a course-less "kelas" is an event, never a replacement class', () {
        expect(parser.parse('kelas sampe 9').type, ParseType.event);
      });

      test('a meal keeps its period word', () {
        expectNowUntil('makan malam sampai 9', 'makan malam', hm(21));
      });

      test('counts and dates are not end times', () {
        expect(parser.parse('undang sampai 5 orang').start, isNull);
        expect(parser.parse('reply to 3 emails').start, isNull);
        final date = parser.parse('liburan sampai 12 desember');
        expect(date.start, isNull);
        expect(date.date, d(12, 12));
      });

      test('"to" before more words stays a start', () {
        expect(parser.parse('go to 5pm class').start, hm(17));
      });
    });

    group('wishlist cues', () {
      final idr = LocalParser(
        clock: clock,
        settings: const AppSettings(currency: 'IDR'),
      );
      final myr = LocalParser(clock: clock);

      test('a buy-wish cue makes a Thing and the amount its price', () {
        final r = idr.parse('pengen beli keyboard 350rb');
        expect(r.type, ParseType.someday);
        expect(r.wishKind, WishKind.thing);
        expect(r.title, 'keyboard');
        expect(r.priceMinor, 350000);
        expect(r.priceCurrency, 'IDR');
        expect(r.amountMinor, isNull);
      });

      test('every buy-wish cue works, an explicit currency wins', () {
        for (final cue in [
          'pengen beli',
          'mau beli',
          'wishlist',
          'want to buy',
          'nak beli',
        ]) {
          final r = myr.parse('$cue sepatu lari Rp500.000');
          expect(r.wishKind, WishKind.thing, reason: cue);
          expect(r.title, 'sepatu lari', reason: cue);
          expect(r.priceCurrency, 'IDR', reason: cue);
          expect(r.priceMinor, 500000, reason: cue);
        }
      });

      test('without a buy-wish cue it stays an expense', () {
        final r = idr.parse('beli keyboard 350rb');
        expect(r.type, ParseType.expense);
        expect(r.amountMinor, 350000);
        expect(r.wishKind, isNull);
      });

      test('a plain number is not a price', () {
        final r = myr.parse('mau beli iphone 15');
        expect(r.title, 'iphone 15');
        expect(r.priceMinor, isNull);
      });

      test('try cues and someday cues make an Activity with a place', () {
        for (final cue in [
          'pengen coba',
          'mau coba',
          'want to try',
          'nak cuba',
          'someday',
          'kapan-kapan',
        ]) {
          final r = myr.parse('$cue ramen di Cafe Y');
          expect(r.type, ParseType.someday, reason: cue);
          expect(r.wishKind, WishKind.activity, reason: cue);
          expect(r.title, 'ramen', reason: cue);
          expect(r.venue, 'Cafe Y', reason: cue);
        }
      });

      test('a try cue keeps a price in the title, not as an expense', () {
        final r = idr.parse('pengen coba buffet 50rb');
        expect(r.type, ParseType.someday);
        expect(r.title, 'buffet 50rb');
        expect(r.amountMinor, isNull);
      });

      test('a link is taken out of the title; its digits are not money', () {
        final thing = myr.parse(
          'pengen beli keyboard RM35 https://shop.example/item/2026.',
        );
        expect(thing.link, 'https://shop.example/item/2026');
        expect(thing.title, 'keyboard');
        expect(thing.priceMinor, 3500);

        final activity = myr.parse('nanti coba cafe www.cafe.example/menu');
        expect(activity.link, 'https://www.cafe.example/menu');
        expect(activity.title, 'coba cafe');
      });

      test('a link in a non-wish keeps today\'s behaviour', () {
        final r = myr.parse('nanti jam 3 buka https://a.example');
        expect(r.type, ParseType.event);
        expect(r.link, isNull);
        expect(r.title, contains('https://a.example'));
      });
    });

    test('empty input', () {
      final r = LocalParser(clock: clock).parse('   ');
      expect(r.type, ParseType.task);
      expect(r.confidence, 0);
    });
  });
}
