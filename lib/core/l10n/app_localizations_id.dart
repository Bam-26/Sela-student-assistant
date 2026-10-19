// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Sela';

  @override
  String get tabToday => 'Hari Ini';

  @override
  String get tabCalendar => 'Kalender';

  @override
  String get tabSomeday => 'Nanti';

  @override
  String get tabMoney => 'Uang';

  @override
  String get tabMore => 'Lainnya';

  @override
  String get greetingMorning => 'Pagi!';

  @override
  String get greetingAfternoon => 'Selamat siang!';

  @override
  String get greetingEvening => 'Selamat sore!';

  @override
  String get greetingNight => 'Malam-malam begini masih melek?';

  @override
  String greetingMorningNamed(String name) {
    return 'Pagi, $name!';
  }

  @override
  String greetingAfternoonNamed(String name) {
    return 'Siang, $name!';
  }

  @override
  String greetingEveningNamed(String name) {
    return 'Sore, $name!';
  }

  @override
  String greetingNightNamed(String name) {
    return 'Masih melek, $name?';
  }

  @override
  String get emptyToday => 'Belum ada rencana. Cerita dong, hari ini ada apa?';

  @override
  String get emptyCalendar =>
      'Minggu-minggumu muncul di sini setelah jadwal kuliah diisi.';

  @override
  String get emptySomeday =>
      'Belum ada rencana \"nanti\". Kafe yang mau dicoba? Skill baru?';

  @override
  String get emptyMoney => 'Belum ada pengeluaran. Dompetmu berterima kasih.';

  @override
  String get emptyNotes => 'Belum ada catatan. Tulis ide kapan saja.';

  @override
  String get emptyRules =>
      'Tulis kebiasaanmu di sini supaya aku bisa menghormatinya.';

  @override
  String get emptyTimetable =>
      'Belum ada kelas. Impor atau tambahkan jadwalmu.';

  @override
  String get emptySettings => 'Pengaturan segera hadir.';

  @override
  String get comingSoon => 'Segera hadir';

  @override
  String get moreNotes => 'Catatan';

  @override
  String get moreRules => 'Aturan Saya';

  @override
  String get moreTimetable => 'Jadwal Kuliah';

  @override
  String get moreSettings => 'Pengaturan';

  @override
  String get mascotLabel => 'Sela, asistenmu';
}
