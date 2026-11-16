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
  String get tabSomeday => 'Wishlist';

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
  String get greetingLateEvening => 'Selamat malam!';

  @override
  String greetingLateEveningNamed(String name) {
    return 'Malam, $name!';
  }

  @override
  String greetingNightNamed(String name) {
    return 'Masih melek, $name?';
  }

  @override
  String get emptyToday => 'Belum ada rencana. Cerita dong, hari ini ada apa?';

  @override
  String get emptySomeday =>
      'Barang yang kamu mau, tempat yang ingin kamu datangi — parkir di sini.';

  @override
  String get emptyMoney => 'Belum ada pengeluaran. Dompetmu berterima kasih.';

  @override
  String get emptyNotes => 'Belum ada catatan. Tulis ide kapan saja.';

  @override
  String get emptyTimetable =>
      'Belum ada kelas. Impor atau tambahkan jadwalmu.';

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

  @override
  String get actionNext => 'Lanjut';

  @override
  String get actionBack => 'Kembali';

  @override
  String get actionSkip => 'Lewati';

  @override
  String get actionSave => 'Simpan';

  @override
  String get actionCancel => 'Batal';

  @override
  String get actionDelete => 'Hapus';

  @override
  String get actionEdit => 'Ubah';

  @override
  String onboardingProgress(int step, int total) {
    return 'Langkah $step dari $total';
  }

  @override
  String get onbWelcomeTitle => 'Hai, aku Sela!';

  @override
  String get onbWelcomeBody =>
      'Aku mencari sela waktu di harimu dan membantumu memakainya.';

  @override
  String get onbStart => 'Yuk, siapkan (1 menit)';

  @override
  String get onbNameTitle => 'Aku panggil kamu apa?';

  @override
  String get onbNameHint => 'Namamu';

  @override
  String get labelFrom => 'Dari';

  @override
  String get labelTo => 'Sampai';

  @override
  String get onbSemesterTitle => 'Semestermu';

  @override
  String get semesterName => 'Nama semester';

  @override
  String get semesterNameHint => 'mis. Sept 2026';

  @override
  String get semesterDefaultName => 'Semester ini';

  @override
  String get semesterWeek1 => 'Senin minggu ke-1';

  @override
  String get semesterWeeks => 'Jumlah minggu';

  @override
  String get semesterBreaks => 'Minggu libur (opsional)';

  @override
  String get semesterBreaksHint => 'mis. 8, 15';

  @override
  String get importXmum => 'Impor jadwal XMUM (.html)';

  @override
  String get importNoClasses => 'Aku tidak menemukan kelas di file itu.';

  @override
  String get importFailed => 'File itu tidak bisa dibuka.';

  @override
  String importPreviewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ketemu $count kelas',
    );
    return '$_temp0';
  }

  @override
  String importWarnings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bagian tidak terbaca persis — tolong dicek.',
    );
    return '$_temp0';
  }

  @override
  String get importConfirm => 'Impor';

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kelas diimpor ✓',
    );
    return '$_temp0';
  }

  @override
  String importAddedDays(String days) {
    return 'Ada kelas hari $days — $days ditambahkan ke hari kuliahmu';
  }

  @override
  String weekRange(int start, int end) {
    return 'Minggu $start–$end';
  }

  @override
  String get venueTbc => 'Ruang belum ditentukan';

  @override
  String get briefingMorning => 'Ringkasan pagi';

  @override
  String get briefingTomorrow => 'Ringkasan besok';

  @override
  String get currencyOther => 'Lainnya';

  @override
  String get currencyCustomHint => 'Kode mata uang';

  @override
  String get onbFinish => 'Ayo mulai!';

  @override
  String get onbRestore => 'Pulihkan dari cadangan';

  @override
  String get onbFeatureTodayTitle => 'Hari ini sekilas';

  @override
  String get onbFeatureTodayBody =>
      'Kelas lengkap dengan ruangan, waktu kosong, dan deadline dalam satu timeline.';

  @override
  String get onbFeatureChangesTitle => 'Paham perubahan kelas';

  @override
  String get onbFeatureChangesBody =>
      'Batal, pindah, ganti ruang, atau kelas pengganti, cukup untuk minggu itu.';

  @override
  String get onbFeatureTypeTitle => 'Ketik aja';

  @override
  String get onbFeatureTypeBody =>
      '\"kumpul laporan FYP jumat\", \"grab 8.5\": Sela yang memilah jadi tugas, acara, catatan, atau pengeluaran.';

  @override
  String get onbFeatureFreeTitle => 'Pakai waktu kosongmu';

  @override
  String get onbFeatureFreeBody =>
      'Sela menyarankan apa yang muat di celah waktu, kirim briefing pagi dan ringkasan besok.';

  @override
  String get onbReassure => 'Gratis, bisa offline. Datamu disimpan di HP ini.';

  @override
  String get onbAboutTitle => 'Sedikit tentang kamu';

  @override
  String get onbNameLabel => 'Namamu (opsional)';

  @override
  String get onbStudyDaysLabel => 'Hari kuliah';

  @override
  String get onbStudyDaysHelper =>
      'Impor jadwal akan menambahkan hari yang kurang secara otomatis.';

  @override
  String get onbHoursLabel => 'Jam aktif';

  @override
  String get onbHoursHelper =>
      'Aku hanya mencari waktu kosong di antara jam ini.';

  @override
  String get onbMore => 'Lainnya';

  @override
  String get onbTimetableLabel => 'Jadwal kuliah';

  @override
  String get onbAddLater => 'Tambah kelas nanti';

  @override
  String get onbAddLaterHint => 'Nanti setelah ini aku buka jadwalmu.';

  @override
  String get onbSkipNow => 'Lewati dulu';

  @override
  String get onbChange => 'Ganti';

  @override
  String onbCourseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mata kuliah',
    );
    return '$_temp0';
  }

  @override
  String onbClassCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kelas',
    );
    return '$_temp0';
  }

  @override
  String onbImportSummary(String courses, String classes) {
    return '$courses, $classes';
  }

  @override
  String get onbLastTitle => 'Sentuhan terakhir';

  @override
  String get onbBriefingLabel => 'Ringkasan harian';

  @override
  String get onbCurrencyLabel => 'Mata uang';

  @override
  String get onbNotifWhy =>
      'Setelah ini aku minta izin notifikasi supaya pengingat dan ringkasan sampai tepat waktu. Boleh ditolak kok.';

  @override
  String get suggestLunch => 'Waktunya makan siang?';

  @override
  String get suggestDinner => 'Waktunya makan malam?';

  @override
  String get emptyExample1 => 'Kumpul laporan jumat';

  @override
  String get emptyExample2 => 'Makan 15rb';

  @override
  String get emptyExample3 => 'Kelas besok jam 2 di A3-204';

  @override
  String semesterSummary(String date, int weeks) {
    return 'Mulai $date · $weeks minggu';
  }

  @override
  String semesterBreaksSummary(String weeks) {
    return 'Minggu libur: $weeks';
  }

  @override
  String get semesterNone => 'Belum ada semester';

  @override
  String get semesterSetUp => 'Atur semester';

  @override
  String get semesterEditTitle => 'Semester';

  @override
  String get coursesTitle => 'Mata kuliah';

  @override
  String courseSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kelas seminggu',
      zero: 'Belum ada kelas mingguan',
    );
    return '$_temp0';
  }

  @override
  String get addCourse => 'Tambah mata kuliah';

  @override
  String get courseEditTitle => 'Mata kuliah';

  @override
  String get courseCode => 'Kode';

  @override
  String get courseTitle => 'Nama';

  @override
  String get courseLecturer => 'Dosen (opsional)';

  @override
  String get courseColor => 'Warna';

  @override
  String get courseElective => 'Pilihan';

  @override
  String courseDeleteConfirm(String code) {
    return 'Hapus $code beserta semua kelasnya?';
  }

  @override
  String get courseNotFound => 'Mata kuliah ini sudah tidak ada.';

  @override
  String get sessionsTitle => 'Kelas mingguan';

  @override
  String get addSession => 'Tambah kelas';

  @override
  String get sessionEditTitle => 'Kelas mingguan';

  @override
  String get labelWeekday => 'Hari';

  @override
  String get labelStart => 'Mulai';

  @override
  String get labelEnd => 'Selesai';

  @override
  String get labelVenue => 'Ruang (opsional)';

  @override
  String get labelWeekStart => 'Dari minggu';

  @override
  String get labelWeekEnd => 'Sampai minggu';

  @override
  String get labelDate => 'Tanggal';

  @override
  String get labelNote => 'Catatan (opsional)';

  @override
  String get errorEndBeforeStart => 'Selesai harus setelah mulai.';

  @override
  String get errorRequired => 'Wajib diisi';

  @override
  String get needSemesterFirst => 'Atur semestermu dulu.';

  @override
  String get addReplacement => 'Tambah kelas pengganti';

  @override
  String get replacementTitle => 'Kelas pengganti';

  @override
  String get changesTitle => 'Perubahan sekali';

  @override
  String exceptionCancelled(String date) {
    return '$date · batal';
  }

  @override
  String exceptionMoved(String date, String newDate, String time) {
    return '$date · pindah ke $newDate $time';
  }

  @override
  String exceptionRoom(String date, String venue) {
    return '$date · ruang $venue';
  }

  @override
  String exceptionExtra(String date, String time) {
    return '$date $time · pengganti';
  }

  @override
  String get occCancel => 'Batal minggu ini';

  @override
  String get occMove => 'Pindah minggu ini…';

  @override
  String get occRoom => 'Ganti ruang minggu ini…';

  @override
  String get occUndo => 'Batalkan perubahan';

  @override
  String get occMoveTitle => 'Pindahkan kelas ini';

  @override
  String get occRoomTitle => 'Ganti ruang';

  @override
  String get occNewVenue => 'Ruang baru';

  @override
  String get settingsSectionYou => 'Kamu';

  @override
  String get settingsSectionSchedule => 'Jadwal';

  @override
  String get settingsSectionApp => 'Aplikasi';

  @override
  String get settingsName => 'Nama';

  @override
  String get settingsNotSet => 'Belum diatur';

  @override
  String get settingsLanguage => 'Bahasa';

  @override
  String get languageSystem => 'Bahasa perangkat';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get settingsStudyDays => 'Hari kuliah';

  @override
  String get settingsActiveHours => 'Jam aktif';

  @override
  String get settingsSemester => 'Semester & mata kuliah';

  @override
  String get settingsCurrency => 'Mata uang';

  @override
  String weekLabel(int week, String day) {
    return 'Minggu $week · $day';
  }

  @override
  String freeSlot(String range, String duration) {
    return 'Kosong $range · $duration';
  }

  @override
  String durationMinutes(int m) {
    return '$m mnt';
  }

  @override
  String durationHours(int h) {
    return '$h jam';
  }

  @override
  String durationHoursMinutes(int h, int m) {
    return '$h jam $m mnt';
  }

  @override
  String todayChanges(int count) {
    return '$count perubahan hari ini';
  }

  @override
  String classUntil(String time) {
    return 's/d $time';
  }

  @override
  String get badgeCancelled => 'Batal';

  @override
  String get badgeMoved => 'Pindah';

  @override
  String get badgeReplacement => 'Pengganti';

  @override
  String get badgeRoomChanged => 'Ganti ruang';

  @override
  String movedTo(String when) {
    return 'Pindah ke $when';
  }

  @override
  String movedFrom(String when) {
    return 'Pindahan dari $when';
  }

  @override
  String roomChangedFrom(String venue) {
    return 'Biasanya $venue';
  }

  @override
  String get nowLabel => 'Sekarang';

  @override
  String get dueSoonTitle => 'Segera tenggat';

  @override
  String get unscheduledTitle => 'Hari ini, belum dijadwalkan';

  @override
  String get dueToday => 'Hari ini';

  @override
  String get dueTomorrow => 'Besok';

  @override
  String get dueOverdue => 'Lewat tenggat';

  @override
  String get inputHint => 'Cerita apa saja ke Sela…';

  @override
  String get itemAddTitle => 'Tambah sesuatu';

  @override
  String get itemEditTitle => 'Ubah';

  @override
  String get typeTask => 'Tugas';

  @override
  String get typeEvent => 'Acara';

  @override
  String get typeNote => 'Catatan';

  @override
  String get typeSomeday => 'Wishlist';

  @override
  String get labelTitle => 'Judul';

  @override
  String get labelBody => 'Detail (opsional)';

  @override
  String get labelTags => 'Tag (opsional)';

  @override
  String get labelTagsHint => 'mis. fyp, bacaan';

  @override
  String get labelEstimate => 'Kira-kira butuh berapa lama?';

  @override
  String get estimateNone => 'Belum tahu';

  @override
  String get labelNoDate => 'Tanpa tanggal';

  @override
  String get labelSetTime => 'Di jam tertentu';

  @override
  String get labelClearDate => 'Hapus tanggal';

  @override
  String get errorEventNeedsTime => 'Acara perlu tanggal dan jam mulai.';

  @override
  String get actionAdd => 'Tambah';

  @override
  String get actionMoveTomorrow => 'Pindah ke besok';

  @override
  String get actionMoveSomeday => 'Pindah ke Wishlist';

  @override
  String get actionMarkDone => 'Tandai selesai';

  @override
  String get actionMarkUndone => 'Tandai belum selesai';

  @override
  String get msgMovedTomorrow => 'Dipindah ke besok';

  @override
  String get msgMovedSomeday => 'Disimpan ke wishlist';

  @override
  String get msgDeleted => 'Dihapus';

  @override
  String get emptyTodayAction => 'Tambah sesuatu';

  @override
  String get somedayPromoteHelp => 'Mau dikerjakan kapan?';

  @override
  String somedayPromoted(String date) {
    return 'Sekarang jadi tugas untuk $date';
  }

  @override
  String get notesSearchHint => 'Cari catatan atau #tag';

  @override
  String get notesNoResults => 'Tidak ada catatan yang cocok.';

  @override
  String get noteNew => 'Catatan baru';

  @override
  String get notePreview => 'Pratinjau';

  @override
  String get noteWrite => 'Tulis';

  @override
  String get noteBodyHint => 'Tulis di sini — bisa pakai markdown';

  @override
  String get noteUntitled => 'Tanpa judul';

  @override
  String get noteDeleteConfirm => 'Hapus catatan ini?';

  @override
  String get noteEmptyPreview => 'Belum ada yang bisa dipratinjau.';

  @override
  String get actionUndo => 'Urungkan';

  @override
  String get calendarWeekMode => 'Minggu';

  @override
  String get calendarMonthMode => 'Bulan';

  @override
  String get calendarToday => 'Hari ini';

  @override
  String get calendarAllDays => 'Semua hari';

  @override
  String calendarWeekNumber(int week) {
    return 'Minggu $week';
  }

  @override
  String get calendarBreakWeek => 'Minggu libur';

  @override
  String calendarMoreDots(int count) {
    return '+$count';
  }

  @override
  String get calendarDeadline => 'Tenggat';

  @override
  String get calendarWeekGutter => 'Mg';

  @override
  String get dayNothingPlanned => 'Belum ada rencana untuk hari ini.';

  @override
  String get dayDueTitle => 'Tenggat hari ini';

  @override
  String get inputUnderstood => 'Yang Sela tangkap';

  @override
  String get previewAdd => '+ Tambah';

  @override
  String previewPastToday(String time) {
    return '$time hari ini sudah lewat';
  }

  @override
  String get previewPastDay => 'Hari itu sudah lewat';

  @override
  String get previewFieldDue => 'Tenggat';

  @override
  String get previewFieldTime => 'Jam';

  @override
  String get previewFieldClass => 'Kelas';

  @override
  String get previewFieldEstimate => 'Butuh';

  @override
  String get previewFieldPrice => 'Harga';

  @override
  String get previewFieldLink => 'Tautan';

  @override
  String get inputNotUnderstood =>
      'Sela kurang paham — disimpan sebagai tugas ya.';

  @override
  String get inputThinking => 'Sela lagi mikir…';

  @override
  String get inputViaAi => 'AI';

  @override
  String get inputClose => 'Tutup';

  @override
  String get inputSend => 'Kirim';

  @override
  String inputSaved(String what) {
    return 'Tersimpan · $what';
  }

  @override
  String get typeExpense => 'Pengeluaran';

  @override
  String get typeClassExtra => 'Kelas pengganti';

  @override
  String get typeClassCancel => 'Kelas batal';

  @override
  String get chipNoDate => 'Tanpa tanggal';

  @override
  String get chipAddTime => 'Tambah jam';

  @override
  String get chipAddVenue => 'Tambah tempat';

  @override
  String get chipPickCourse => 'Pilih matkul';

  @override
  String get chipNoCourse => 'Tanpa matkul';

  @override
  String get chipAddAmount => 'Tambah jumlah';

  @override
  String get chipNextClass => 'Kelas berikutnya';

  @override
  String chipEstimate(String duration) {
    return '~$duration';
  }

  @override
  String get labelPlace => 'Tempat';

  @override
  String get labelAmount => 'Jumlah';

  @override
  String get labelCategory => 'Kategori';

  @override
  String get labelType => 'Jenis';

  @override
  String get categoryFood => 'Makanan';

  @override
  String get categoryTransport => 'Transportasi';

  @override
  String get categoryShopping => 'Belanja';

  @override
  String get categoryBills => 'Tagihan';

  @override
  String get categoryOther => 'Lainnya';

  @override
  String get problemNeedsTitle => 'Kasih nama dulu ya.';

  @override
  String get problemNeedsTime => 'Tambahkan jamnya dulu.';

  @override
  String get problemNeedsAmount => 'Berapa jumlahnya?';

  @override
  String get problemNeedsCourse => 'Pilih matkulnya dulu.';

  @override
  String get problemNoClass => 'Sela nggak nemu kelas itu di hari tersebut.';

  @override
  String get settingsSectionAi => 'AI';

  @override
  String get settingsAiToggle => 'Tanya AI kalau Sela ragu';

  @override
  String get aiStatusNotConfigured =>
      'Belum ada AI — tambahkan key di AI & Suara';

  @override
  String get aiStatusReady => 'Siap — AI bantu kalimat yang rumit';

  @override
  String get aiStatusOff => 'Mati — Sela hanya pakai parser offline';

  @override
  String get rulesIntro =>
      'Tulis satu kebiasaan per baris. Tanda ✓ menunjukkan yang Sela pahami.';

  @override
  String get rulesPrefill =>
      '- Nulis paper/laporan butuh minimal 2 jam, kalau nggak fokusnya buyar.\n- Kalau jedanya cuma 1 jam, jangan suggest makan.\n- Jangan suggest belajar setelah jam 22:00.\n';

  @override
  String get rulesHint => '- Ngoding minimal 90 menit';

  @override
  String get rulesEdit => 'Ubah';

  @override
  String get rulesPreview => 'Pratinjau';

  @override
  String get rulesEmptyPreview => 'Belum ada aturan. Ketuk ubah untuk menulis.';

  @override
  String rulesUnderstoodCount(int count, int total) {
    return 'Sela paham $count dari $total baris';
  }

  @override
  String ruleMinBlock(String duration, String keywords) {
    return 'Min $duration untuk: $keywords';
  }

  @override
  String ruleNoMealUnder(String duration) {
    return 'Tanpa saran makan di jeda < $duration';
  }

  @override
  String ruleQuietAfter(String time) {
    return 'Tanpa saran belajar setelah $time';
  }

  @override
  String ruleQuietBefore(String time) {
    return 'Tanpa saran belajar sebelum $time';
  }

  @override
  String get suggestDoTaskLead => 'Gimana kalau cicil';

  @override
  String get suggestSomedayLead => 'Mau coba';

  @override
  String suggestDoTask(String title) {
    return 'Cicil $title?';
  }

  @override
  String suggestSomeday(String title) {
    return 'Coba $title?';
  }

  @override
  String get suggestRest => 'Tarik napas sebentar.';

  @override
  String get reasonOverdue => 'Lewat tenggat';

  @override
  String get reasonDueToday => 'Tenggat hari ini';

  @override
  String get reasonDueTomorrow => 'Tenggat besok';

  @override
  String reasonDueInDays(int days) {
    return 'Tenggat $days hari lagi';
  }

  @override
  String get reasonNoDueDate => 'Tanpa tenggat';

  @override
  String get reasonSomeday => 'Dari wishlist';

  @override
  String get reasonMealTime => 'Jam makan';

  @override
  String get reasonBreather => 'Jeda singkat';

  @override
  String get suggestPutHere => 'Taruh di sini';

  @override
  String get suggestLater => 'Nanti';

  @override
  String get suggestDismiss => 'Lewati';

  @override
  String get suggestGotIt => 'Oke';

  @override
  String get suggestNext => 'Saran berikutnya';

  @override
  String suggestMoved(String title, String time) {
    return '$title sekarang jam $time';
  }

  @override
  String ruleNoMealUpTo(String duration) {
    return 'Tanpa saran makan di jeda ≤ $duration';
  }

  @override
  String get closeDayTitle => 'Tutup hari';

  @override
  String get closeDayTasks => 'Hari ini';

  @override
  String get closeDayNoTasks => 'Hari ini nggak ada tugas, santai dulu.';

  @override
  String get closeDayMoveAll => 'Pindahkan yang belum ke besok';

  @override
  String closeDayMoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tugas dipindah ke besok',
      one: '1 tugas dipindah ke besok',
    );
    return '$_temp0';
  }

  @override
  String get closeDaySpendTitle => 'Pengeluaran hari ini';

  @override
  String get closeDaySpendField => 'Tambah pengeluaran';

  @override
  String get closeDaySpendHint => 'mis. kopi 8.5';

  @override
  String closeDaySpendMore(int count) {
    return '+$count lainnya';
  }

  @override
  String closeDayTomorrowOn(String date) {
    return 'Besok · $date';
  }

  @override
  String get closeDayAllDay => 'Seharian';

  @override
  String get closeDaySeeTomorrow => 'Lihat besok';

  @override
  String get closeDayFreeTomorrow => 'Besok kosong. Istirahat dulu ya!';

  @override
  String get closeDayDone => 'Selamat tidur';

  @override
  String get settingsSectionNotifications => 'Notifikasi';

  @override
  String get settingsClassReminder => 'Pengingat kelas';

  @override
  String get reminderOff => 'Mati';

  @override
  String reminderMinutesBefore(int minutes) {
    return '$minutes menit sebelum';
  }

  @override
  String get notifPermissionOn => 'Notifikasi aktif';

  @override
  String get notifPermissionOff => 'Notifikasi nonaktif';

  @override
  String get notifPermissionHint =>
      'Izinkan supaya Sela bisa kirim briefing dan pengingat.';

  @override
  String get notifPermissionAllow => 'Izinkan';

  @override
  String get moneyToday => 'Hari ini';

  @override
  String get moneyWeek => 'Minggu ini';

  @override
  String get moneyMonth => 'Bulan ini';

  @override
  String get moneyByCategory => 'Bulan ini per kategori';

  @override
  String get moneyNoCategory => 'Belum ada pengeluaran bulan ini.';

  @override
  String get moneyAdd => 'Catat pengeluaran';

  @override
  String get moneyNewTitle => 'Pengeluaran baru';

  @override
  String get moneyEditTitle => 'Ubah pengeluaran';

  @override
  String get moneyAmount => 'Jumlah';

  @override
  String get moneyNote => 'Catatan (opsional)';

  @override
  String get moneyDate => 'Tanggal';

  @override
  String get moneyAmountInvalid => 'Isi jumlah lebih dari 0.';

  @override
  String get moneyDeleted => 'Pengeluaran dihapus';

  @override
  String get dayToday => 'Hari ini';

  @override
  String get dayYesterday => 'Kemarin';

  @override
  String get loadError => 'Hmm, ini gagal dimuat. Coba lagi sebentar lagi.';

  @override
  String get actionRetry => 'Coba lagi';

  @override
  String get settingsCourses => 'Mata kuliah';

  @override
  String get settingsSectionData => 'Data kamu';

  @override
  String get backupExport => 'Ekspor cadangan';

  @override
  String get backupExportHint => 'Simpan semuanya sebagai file JSON';

  @override
  String get backupImport => 'Impor cadangan';

  @override
  String get backupImportHint => 'Ganti semuanya dengan file cadangan';

  @override
  String get backupImportConfirmTitle => 'Ganti semua data?';

  @override
  String get backupImportConfirmBody =>
      'Semua isi Sela akan diganti dengan cadangan ini. Tidak bisa dibatalkan.';

  @override
  String get backupImportAction => 'Ganti';

  @override
  String get backupImported => 'Cadangan dipulihkan';

  @override
  String get backupInvalid => 'File itu bukan cadangan Sela.';

  @override
  String get backupExported => 'Cadangan siap';

  @override
  String get backupFailed => 'Ada yang salah. Coba lagi.';

  @override
  String get resetData => 'Hapus semua data';

  @override
  String get resetHint => 'Hapus semuanya dan mulai dari awal';

  @override
  String get resetConfirm1Title => 'Hapus semua data?';

  @override
  String get resetConfirm1Body =>
      'Tugas, catatan, jadwal, pengeluaran, aturan, dan pengaturanmu akan dihapus.';

  @override
  String get resetConfirm2Title => 'Yakin banget?';

  @override
  String get resetConfirm2Body =>
      'Ini tidak bisa dibatalkan. Ekspor cadangan dulu kalau mungkin masih perlu.';

  @override
  String get resetAction => 'Hapus';

  @override
  String get resetConfirmAction => 'Ya, hapus semuanya';

  @override
  String get settingsSectionAbout => 'Tentang';

  @override
  String aboutVersion(String version) {
    return 'Versi $version';
  }

  @override
  String get aboutLicenses => 'Lisensi open-source';

  @override
  String get aboutTagline => 'Sela mencari sela waktu di harimu.';

  @override
  String get settingsAiHint =>
      'Sela memahami hampir semuanya secara offline. AI hanya membantu kalimat yang Sela kurang yakin.';

  @override
  String get semesterWeeksFewer => 'Kurangi minggu';

  @override
  String get semesterWeeksMore => 'Tambah minggu';

  @override
  String get a11yToday => 'Hari ini';

  @override
  String get a11yDone => 'Selesai';

  @override
  String a11yDayItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count agenda',
      zero: 'Tidak ada rencana',
    );
    return '$_temp0';
  }

  @override
  String get wishAdd => 'Tambah wish';

  @override
  String get wishFilterAll => 'Semua';

  @override
  String get wishFilterThings => 'Barang';

  @override
  String get wishFilterActivities => 'Kegiatan';

  @override
  String get wishKindThing => 'Barang';

  @override
  String get wishKindActivity => 'Kegiatan';

  @override
  String wishThingsTotal(String amount) {
    return 'Total barang: $amount';
  }

  @override
  String get wishBoughtAction => 'Dibeli';

  @override
  String get wishPlanAction => 'Rencanakan';

  @override
  String get wishBoughtSection => 'Sudah dibeli';

  @override
  String get wishNotBought => 'Belum dibeli';

  @override
  String get wishStar => 'Paling diinginkan';

  @override
  String get wishUnstar => 'Hapus bintang';

  @override
  String get wishDeleted => 'Dihapus dari wishlist';

  @override
  String wishBoughtTitle(String title) {
    return 'Sudah beli $title?';
  }

  @override
  String get wishBoughtBody => 'Mau dicatat sebagai pengeluaran?';

  @override
  String wishBoughtBodyPrice(String amount) {
    return 'Mau catat $amount sebagai pengeluaran?';
  }

  @override
  String get wishLogExpense => 'Catat pengeluaran';

  @override
  String get wishJustMark => 'Tandai saja';

  @override
  String get wishMarkedBought => 'Ditandai sudah dibeli';

  @override
  String get wishNewTitle => 'Wish baru';

  @override
  String get wishEditTitle => 'Ubah wish';

  @override
  String get wishPrice => 'Harga (opsional)';

  @override
  String get wishPriceInvalid =>
      'Harganya kurang pas. Coba tulis seperti 350 atau 12.50.';

  @override
  String get wishLink => 'Tautan (opsional)';

  @override
  String get wishLinkInvalid => 'Sepertinya ini bukan tautan web.';

  @override
  String get wishLinkOpen => 'Buka tautan';

  @override
  String get wishLinkOpenFailed => 'Tautan tidak bisa dibuka.';

  @override
  String get wishNote => 'Catatan (opsional)';

  @override
  String get wishPlace => 'Tempat (opsional)';

  @override
  String get wishDuration => 'Berapa lama?';

  @override
  String get wishExample1 => 'Pengen beli keyboard Rp350rb';

  @override
  String get wishExample2 => 'Pengen coba Cafe Y';

  @override
  String get wishPlanTimeHelp => 'Jam berapa?';

  @override
  String get wishNoTime => 'Tanpa jam';

  @override
  String wishPlanned(String date, String time) {
    return 'Direncanakan $date jam $time';
  }

  @override
  String get onbPrivacyTitle => 'Privasi juga penting.';

  @override
  String get onbMorningHelp =>
      'Morning briefing: kelas, perubahan, dan tenggat hari itu.';

  @override
  String get onbTomorrowHelp =>
      'Tomorrow summary: intip singkat hari esok, dikirim malam sebelumnya.';

  @override
  String get onbInspirationLabel => 'Sedikit penyemangat tiap hari';

  @override
  String get inspirationHelp =>
      'Tampil di halaman Hari Ini. Satu per hari, tidak berganti sampai tengah malam.';

  @override
  String get inspirationQuote => 'Kutipan';

  @override
  String get inspirationVerse => 'Ayat Alkitab';

  @override
  String get inspirationMix => 'Campur';

  @override
  String get inspirationNone => 'Tidak usah';

  @override
  String get inspirationZenCredit => 'via ZenQuotes';

  @override
  String get settingsInspiration => 'Penyemangat harian';

  @override
  String get typeIncome => 'Pemasukan';

  @override
  String get moneyNewIncomeTitle => 'Pemasukan baru';

  @override
  String get moneyEditIncomeTitle => 'Ubah pemasukan';

  @override
  String get moneyIncomeDeleted => 'Pemasukan dihapus';

  @override
  String get problemNeedsIncomeAmount => 'Berapa yang kamu terima?';

  @override
  String moneyIncomeMonth(String amount) {
    return 'Pemasukan bulan ini: $amount';
  }

  @override
  String get settingsAiVoice => 'AI & Suara';

  @override
  String get settingsAiVoiceSub =>
      'Pakai key Gemini, OpenAI, atau ElevenLabs milikmu';

  @override
  String get aiVoiceTitle => 'AI & Suara';

  @override
  String get aiVoiceIntro =>
      'Sela tetap jalan tanpa ini. Tambahkan key milikmu sendiri biar Sela makin pintar. Key tetap di HP ini.';

  @override
  String get aiVoiceRightNow => 'Saat ini';

  @override
  String get aiVoiceTyping => 'Ketik';

  @override
  String aiVoiceTypingWith(String name) {
    return 'Sela + $name kalau ragu';
  }

  @override
  String get aiVoiceTypingLocal => 'Sela baca sendiri';

  @override
  String get aiVoiceOfflineSelaAlone => 'Offline: Sela sendiri';

  @override
  String get aiVoiceWorksOffline => 'Bisa offline';

  @override
  String get aiVoiceVoice => 'Suara';

  @override
  String get aiVoicePhone => 'Suara bawaan HP';

  @override
  String get aiVoicePhoneBackup => 'Suara HP sebagai cadangan';

  @override
  String get aiVoicePhoneOffline => 'Bisa offline dengan paket bahasa';

  @override
  String get aiVoiceSmarter => 'Bikin Sela makin pintar';

  @override
  String get aiVoiceTextAi => 'AI teks';

  @override
  String get aiVoiceVoiceAi => 'AI suara';

  @override
  String get aiVoiceNotSet => 'Belum diatur';

  @override
  String get aiVoiceTextHint => 'Gemini, OpenAI, Claude, atau punyamu sendiri';

  @override
  String get aiVoiceVoiceHint =>
      'ElevenLabs, OpenAI, Groq, atau punyamu sendiri';

  @override
  String get aiVoiceAdd => 'Tambah';

  @override
  String get aiVoiceFix => 'Perbaiki';

  @override
  String get aiVoiceChange => 'Ganti';

  @override
  String get aiStampNeedsKey => 'Butuh key';

  @override
  String get aiStampActive => 'Aktif';

  @override
  String get aiVoiceFooter => 'Ayat dan quote dari Sela, tanpa key.';

  @override
  String get aiPickTextSub => 'Satu saja. Kalau gagal, Sela baca sendiri.';

  @override
  String get aiPickSelaOnly => 'Sela saja';

  @override
  String get aiPickVoiceTitle => 'Mesin suara';

  @override
  String get aiPickVoiceSub => 'Satu saja. Kalau gagal, Sela pakai suara HP.';

  @override
  String get aiGroupNoKey => 'Tanpa key';

  @override
  String get aiGroupYourKey => 'Key milikmu';

  @override
  String get aiTagKeySet => 'Ada key';

  @override
  String get aiTagNoKey => 'Belum ada';

  @override
  String get aiProvGemini => 'Key gratis dari Google AI Studio';

  @override
  String get aiProvOpenAi => 'Model GPT';

  @override
  String get aiProvClaude => 'Anthropic Claude';

  @override
  String get aiProvOpenRouter => 'Satu key, banyak model';

  @override
  String get aiProvCustom => 'Alamat apa pun yang kompatibel dengan OpenAI';

  @override
  String get aiProvElevenLabs =>
      'Paling pas untuk campuran Indonesia dan Inggris';

  @override
  String get aiProvOpenAiVoice => 'Transkripsi Whisper dan GPT';

  @override
  String get aiProvGroq => 'Whisper yang sangat cepat';

  @override
  String get aiProvGeminiAudio => 'Pakai key Gemini-mu';

  @override
  String aiKeyTitle(String name) {
    return 'Key $name';
  }

  @override
  String get aiKeyCustomTitle => 'Mesin custom';

  @override
  String aiKeyGet(String name) {
    return 'Buat key $name';
  }

  @override
  String get aiKeyStartFrom => 'Mulai dari';

  @override
  String get aiKeyBaseUrl => 'Base URL';

  @override
  String get aiKeyModel => 'Model';

  @override
  String get aiKeyField => 'API key';

  @override
  String get aiKeyFieldOptional => 'API key (opsional)';

  @override
  String get aiKeySavedHint =>
      'Key sudah tersimpan. Tempel key baru untuk menggantinya.';

  @override
  String get aiKeyShow => 'Tampilkan key';

  @override
  String get aiKeyHide => 'Sembunyikan key';

  @override
  String aiKeyPrivacyText(String name) {
    return 'Kalimat yang tidak Sela pahami dikirim ke $name lewat akunmu. Key disimpan terenkripsi di HP ini, tidak pernah ikut backup.';
  }

  @override
  String aiKeyPrivacyVoice(String name) {
    return 'Suaramu dikirim ke $name lewat akunmu. Key disimpan terenkripsi di HP ini, tidak pernah ikut backup.';
  }

  @override
  String get aiKeyRemove => 'Hapus key';

  @override
  String get aiKeyNeedsKey => 'Tempel key-mu dulu.';

  @override
  String get aiKeyNeedsUrl => 'Isi alamat yang diawali http:// atau https://.';

  @override
  String get aiKeyNotSaved => 'Key tidak bisa disimpan di HP ini.';

  @override
  String get aiKeyTest => 'Tes';

  @override
  String get aiKeyTesting => 'Mengetes…';

  @override
  String get aiKeyTestOk => 'Key berfungsi';

  @override
  String get aiKeyTestInvalid => 'Key ditolak';

  @override
  String get aiKeyTestUsedUp => 'Kuota habis';

  @override
  String aiKeyTestFailed(String name) {
    return 'Tidak bisa menghubungi $name';
  }

  @override
  String get aiStampKeyInvalid => 'Key salah';

  @override
  String get aiStampUsedUp => 'Habis';

  @override
  String aiUsageToday(int count) {
    return 'Hari ini · $count permintaan';
  }

  @override
  String aiNowKeyRejected(String name) {
    return 'Key $name ditolak';
  }

  @override
  String aiNowUsedUp(String name) {
    return 'Kuota $name sedang habis';
  }
}
