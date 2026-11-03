# Perubahan tulisan yang diminta (2026-11-03)

Sudah diterapkan di kode pada 2026-11-03, kecuali yang tercantum di "Next improvement". Tulisan yang tidak ada di sini tetap sama.
`{...}` terisi otomatis oleh aplikasi. Kunci kiri ada di `lib/core/l10n/app_en.arb`, kecuali bagian Notifikasi.

## Sapaan
| Kunci | Tulisan baru |
|---|---|
| `greetingNight` | Hey, night owl! |

## Saat masih kosong
| Kunci | Tulisan baru |
|---|---|
| `emptyToday` | A fresh start! What's on your mind today? |
| `dayNothingPlanned` | Nothing on the calendar. Enjoy the breathing room! |
| `emptySomeday` | Little wishes, big dreams. Keep them all here. |
| `emptyMoney` | No spending logged. Your wallet says thanks! |
| `moneyNoCategory` | No spending recorded this month. |
| `emptyNotes` | Got a thought? Save it here before it slips away. |
| `notesNoResults` | Hmm, no matching notes. Try another search? |
| `noteEmptyPreview` | Nothing to show just yet. |
| `emptyTimetable` | No classes here yet. Let's add your timetable! |
| `rulesEmptyPreview` | No rules yet. Add a few to help me know your routine. |

## Saran Sela
| Kunci | Tulisan baru |
|---|---|
| `suggestDoTask` | How about working on {title}? |
| `suggestSomeday` | Feel like trying {title}? |
| `suggestLunch` | Time for a lunch break? |
| `suggestDinner` | Dinner time? (tetap) |

## Saat mengetik di input
| Kunci | Tulisan baru |
|---|---|
| `inputHint` | What's on your mind? |
| `inputUnderstood` | Got it! Here's what I understood: |
| `inputNotUnderstood` | I'm not quite sure what you meant, so I'll save it as a task for now. |
| `inputThinking` | Let me figure that out… |
| `problemNeedsTitle` | What should we call it? |
| `problemNeedsTime` | When should it happen? |
| `problemNeedsAmount` | How much did you spend? |
| `problemNeedsCourse` | Which course is this for? |
| `problemNoClass` | Hmm, I couldn't find that class on this day. |

## Onboarding
| Kunci | Tulisan baru |
|---|---|
| `onbWelcomeTitle` | Hi, I'm Sela, your personal assistant! |
| `onbWelcomeBody` | Your time is precious. Let's make every little moment count. |
| `onbFeatureTodayTitle` | Your day, at a glance |
| `onbFeatureTodayBody` | Your classes, plans, and free time, all in one place. |
| `onbFeatureChangesTitle` | Plans change? No worries! |
| `onbFeatureChangesBody` | Cancelled class? Different room? I'll help you keep up. |
| `onbFeatureTypeTitle` | Just tell me! |
| `onbFeatureTypeBody` | Got something to do? Type it your way, and I'll help organize it. |
| `onbFeatureFreeTitle` | Make your free time count |
| `onbFeatureFreeBody` | A little free time? I'll help you find something worth doing. |
| baru (judul privasi) | Privacy matters, too. |
| `onbReassure` | Free and works offline. Your data stays on your phone. (lihat Perlu diputuskan) |
| `onbNameTitle` | What should I call you? (tetap) |
| `onbStudyDaysHelper` | Missing a day? I'll add it when you import your timetable. |
| `onbHoursHelper` | I'll look for free time within these hours. |
| `onbAddLaterHint` | All set! Let's take a look at your timetable. (lihat Perlu diputuskan) |
| `onbNotifWhy` | One last thing! Can I send you reminders and daily briefings? You can always say no. |

## Close the day
| Kunci | Tulisan baru |
|---|---|
| `closeDayNoTasks` | Nothing on your list today. Enjoy the quiet! |
| `closeDayDone` | Good night. Rest well! |

## Notifikasi (`lib/domain/engines/briefing_texts.dart`)
| Fungsi | Tulisan baru |
|---|---|
| `tomorrowTitle` | A little peek at tomorrow |
| `freeTomorrow` | Nothing scheduled tomorrow. Sleep well! |
| `classesTomorrow` | 0: Tomorrow's looking clear; 1: 1 class tomorrow; lainnya: {count} classes tomorrow |
| `spentToday` | kosong: No spending recorded today.; ada: Today's spending: {amount}. |
| `closeDayTasks` | 1 tugas: One down! Nice work!; semua: All tasks done. You did it! |
| `taskReminderTitle` | It's time for {title}! |

## My Rules, wishlist, dan Settings
| Kunci | Tulisan baru |
|---|---|
| `wishBoughtBody` | Want me to log this as an expense? |
| `wishPriceInvalid` | That amount doesn't look right. Try 350 or 12.50. |
| `notifPermissionHint` | Turn on notifications so I can send you reminders and briefings. |
| `settingsAiHint` | I can understand most things offline. AI helps when I'm not quite sure what you mean. |
| `aboutTagline` | Making the most of your little moments. |

## Saat gagal
| Kunci | Tulisan baru |
|---|---|
| `importNoClasses` | I couldn't find any classes in this file. |
| `importFailed` | I couldn't open that file. Could you try another one? |
| `backupInvalid` | This file doesn't look like a Sela backup. |
| `backupFailed` | Something went wrong. Please try again. |
| `backupImportConfirmBody` | Restoring this backup will replace everything currently in Sela. This can't be undone. |

## Permintaan lain yang dicatat
- Bagian "No date" tetap seperti sekarang. Diputuskan lagi setelah redesign.
- Onboarding menawarkan pilihan quote, ayat Alkitab, atau variasi lain. Quote tampil di halaman awal.
- Onboarding langkah 3: "More" lebih terlihat. Langkah 4: penjelasan Morning briefing dan Tomorrow summary.
- Keyboard menutup saat mengetuk di luar kolom. Perbaiki overflow saat keyboard terbuka di Today.

## Sudah diputuskan (menggantikan tulisan di atas)
- `onbReassure`: Free and works offline. Your data is saved on your phone.
- `onbAddLaterHint`: No rush! We'll open your timetable after setup.
- Tampilan aplikasi Inggris saja, tetapi input tetap paham Inggris dan Indonesia.
- Opsi bahasa di Settings tidak diubah dulu.
- Tambah tipe pemasukan. Default tanggal tetap "No date".
- Kata sehari-hari ditambahkan ke parser, misalnya "mau makan" dan "dpt uang".
- Quote: ZenQuotes, batch `/api/quotes` disimpan di HP, ganti tiap tengah malam, dengan link sumber.
- Ayat: NLT lewat fungsi Vercel (`vercel/`), key hanya disimpan di Vercel. Tidak ada terjemahan lain: ayat yang sudah diambil disimpan di HP, dan kalau belum ada yang tersimpan saat offline, hari itu menampilkan quote.
- Mood maskot tambahan sudah masuk: senang, kaget, mikir, kedip, malu, sedih, ngantuk. Kesal tidak dipakai.
- Quote atau ayat hari itu tidak boleh berganti. Kalau pagi offline dan memakai daftar bawaan, itu dipakai seharian walaupun kemudian online.

## Next improvement (versi berikutnya)
- Tampilan Bahasa Indonesia yang lengkap, termasuk opsi bahasa di Settings dan `app_id.arb`.
- Redesign halaman lain, `/review-animations`, penulisan ulang `DESIGN.md`, dan ikon aplikasi (sesi desain berikutnya).
