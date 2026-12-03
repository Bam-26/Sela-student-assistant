# Sela — Rangkuman pemahaman & request

Rangkuman semua yang Gartt minta dan putuskan untuk app **Sela**, plus status terakhirnya.
Dipakai sebagai pegangan sebelum lanjut ke tahap berikutnya.

Keputusan terkini 2026-12-01 — Sela dibagikan sebagai APK melalui website pemilik. Data disimpan lokal. AI opsional memakai provider dan API key pengguna. Firebase telah dihapus dari aplikasi. Sinkronisasi antarperangkat tercatat sebagai future enhancement di `docs/IMPROVEMENTS.md`.

---

## 1. Latar belakang & masalah

- Sela adalah **project portfolio**: app catatan + kalender yang berfungsi seperti **personal assistant**.
- Sebelumnya pakai **Plan Joy**, tapi terasa ribet dan kurang cocok:
  - terlalu banyak yang harus diisi untuk satu rencana (time, start, repeat, reminder, sub-plans, notes, kotak *important vs urgent*);
  - banyak fitur penting dikunci di versi **Pro**.
- Belum pernah menemukan app catatan/kalender yang benar-benar menarik perhatian.
- Inspirasi: video TikTok tentang orang yang memakai **Hermes** (agent AI) sebagai asisten pribadi di grup chat, yang bisa mengingatkan dan diajak diskusi.

## 2. Yang Sela harus bisa (kebutuhan inti)

- Melihat **hari ini mau ngapain saja**.
- Melihat **kelas di mana** (ruangan).
- Mengetahui **kelas pengganti (replacement)**, kelas batal, atau pindah ruangan.
- Menambah **rencana/kegiatan untuk nanti**.
- Semuanya terasa ringan, tanpa form yang panjang.

## 3. Konsep yang disetujui: "Satu kolom input, satu timeline hari ini"

1. **Ketik bebas, app yang mengurutkan.** Satu kolom input seperti chat. App mendeteksi sendiri apakah itu event, deadline/tugas, catatan, rencana "nanti", atau pengeluaran.
   Contoh: "besok jam 2 kelas pengganti Software Testing di A3-204", "kumpul laporan FYP jumat", "ide: fitur filter wifi buat CafeGo", "makan 15rb".
2. **Layar utama = timeline "Hari Ini"**: kelas lengkap dengan ruangan, celah waktu kosong, deadline terdekat, catatan relevan.
3. **Jadwal kuliah yang paham pengganti**: jadwal semester diinput sekali lalu berulang tiap minggu. Kelas batal, pindah ruangan, atau kelas pengganti cukup ditandai untuk minggu itu saja. Kelas lama tampil dicoret, kelas pengganti tampil dengan label.
4. **Briefing pagi & tutup hari**: ringkasan pagi, dan malamnya ceklis yang selesai. Yang belum selesai bisa digeser ke besok dengan satu tap.
5. **"Nanti" sebagai tempat parkir** untuk rencana tanpa tanggal ("coba cafe Y", "belajar Docker"). Rencana ini disodorkan saat ada waktu kosong.

## 4. Tambahan & keputusan dari Gartt

| Topik | Keputusan / permintaan |
|---|---|
| **Saran di waktu kosong** | Ada kartu "ngambang" yang menyarankan apa yang bisa dikerjakan di celah waktu kosong. Disepakati **saran + pindahkan** (tugas dipindah ke slot itu), **bukan copy**. Tombol: *Taruh di sini / Nanti / Abaikan*. |
| **Input jadwal kuliah** | Tidak perlu isi start/end per kelas. Bisa **import HTML timetable XMUM** (format download dari portal), atau ketik bebas. Tanggal mulai semester + jumlah minggu cukup diisi sekali, lalu app membuat pengulangan mingguan sendiri. |
| **Hari Sabtu** | Hari kuliah bisa dipilih sendiri (Senin–Minggu) di onboarding. Dari timetable Gartt ternyata ada kelas **Sabtu** (SWE407, 09:00–15:00). |
| **"Aturan Saya" (ide tambahan 1)** | Catatan markdown berisi kebiasaan kecil yang harus dihormati Sela. Contoh: *paper minimal 2 jam karena kalau kurang fokus pecah*, *kalau jeda cuma 1 jam jangan sarankan makan*. Baris yang dipahami Sela dipakai oleh mesin saran. |
| **Ringkasan besok (ide tambahan 2)** | Malam hari (jamnya ditentukan user, default 22:00) muncul ringkasan aktivitas besok: kelas, kelas pengganti/batal, deadline, dan pengeluaran hari ini. |
| **Keuangan** | Ingin mencatat uang keluar, karena selalu gagal konsisten di app money tracker biasa. Solusinya: catat dari kolom input yang sama ("grab 8.5") + pertanyaan singkat saat tutup hari. |
| **Notifikasi** | Butuh pengingat: briefing pagi, ringkasan besok, pengingat sebelum kelas, pengingat tugas. |
| **Kalender** | **Dibuat sendiri, bukan Google Calendar.** Gartt tidak suka desain Google Calendar. Tampilan minggu & bulan custom. |
| **Nama asisten** | **Sela** (dari "sela waktu"), dengan karakter maskot. |
| **Tampilan** | **Minimalis, playful, berwarna.** Belum ada contoh app acuan. |
| **Target pengguna** | Untuk **mahasiswa secara umum** (bukan hanya Gartt). Import XMUM adalah bonus. |
| **Platform** | **Flutter** (app mobile). |
| **Stack** | Sudah menguasai Firebase, Flutter, React. Belum pernah Supabase & Next.js (kandidat untuk versi berikutnya). |
| **AI** | Provider teks/suara opsional dengan API key milik pengguna, termasuk Gemini melalui API langsung. Parser lokal dipakai lebih dahulu. |
| **Sinkron antar device** | **Belum perlu** (scope jadi besar). Versi 1 local-first, tanpa login. |
| **Google Calendar sync** | Tidak. |
| **Hermes / asisten di Telegram** | Ditaruh di **versi berikutnya**. |
| **Sinkronisasi antarperangkat** | Future enhancement. Pilihan backend seperti Firebase akan dievaluasi ketika fitur ini dirancang. |
| **Target waktu** | **Seminggu.** |

## 5. Cara membangun yang diminta

- Harus jadi **app yang benar-benar app**, dengan model pengembangan yang jelas. Dipilih **Incremental** (bukan waterfall): setiap increment menghasilkan app yang bisa jalan, lulus test, dan di-commit.
- Minta **arsitektur** disarankan, dan disetujui: Flutter + Riverpod + go_router, lapisan *presentation → domain (Dart murni, full unit test) → data (Drift/SQLite)*, AI service dengan fallback, notifikasi lokal, importer XMUM.
- Minta dibuat **langkah-langkah + script yang jalan tanpa henti semalaman** di laptop (Windows) memakai Claude Code:
  - dibagi per increment supaya beban per run tidak berat;
  - kalau error, ulangi dengan membawa log error-nya;
  - kalau selesai, lanjut ke increment berikutnya;
  - **mencatat reset limit 5 jam** (dan mingguan), lalu langsung jalan lagi saat reset;
  - mode `--dangerously-skip-permissions` **disetujui**;
  - tujuannya: pagi app sudah jadi dan kuota mingguan terpakai.
- Sempat bertanya apakah Claude di VS Code bisa tersambung ke chat ini. Jawabannya tidak bisa. Keputusan selama build diatur lewat `CLAUDE.md` + `docs/DECISIONS.md`. Opsi intip progres dari HP: `claude remote-control`.

## 6. Rencana increment (semua disetujui)

| # | Increment | Isi |
|---|---|---|
| 00 | Fondasi | Struktur project, tema, font, maskot Sela, navigasi 5 tab, l10n EN + ID |
| 01 | Data | Entity, repository, database Drift, backup JSON |
| 02 | Engines | Minggu akademik, pengulangan kelas + pengecualian, pencari waktu kosong, timeline |
| 03 | Timetable | Importer HTML XMUM, onboarding, kelola jadwal, aksi batal/pindah/ganti ruang |
| 04 | Hari Ini | Timeline Today, Nanti (Someday), Catatan |
| 05 | Kalender | Tampilan minggu & bulan custom, halaman per hari |
| 06 | Input pintar | Parser lokal EN/ID/MS + layanan Gemini + catat pengeluaran |
| 07 | Saran & Aturan | "Aturan Saya" + kartu saran Sela |
| 08 | Pengingat | Notifikasi, briefing pagi, ringkasan besok, tutup hari |
| 09 | Uang & polish | Layar keuangan, pengaturan lengkap, README portfolio, panduan Firebase |
| 10 | Stabilisasi | Review menyeluruh, test perjalanan pengguna end-to-end, rapikan warning |

## 7. Status terakhir (20 Okt 2026)

- Build semalaman jalan sekitar 9,5 jam (Opus 5.5, paket Pro), **tanpa sekali pun kena limit**.
- **Semua 11 increment DONE** dan lulus `flutter analyze` + `flutter test`. 03-timetable dan 06-smart-input butuh 2 percobaan karena timeout, bukan karena test gagal.
- 6 polish pass ter-commit. Polish pass 1 di-revert. Commit terakhir `7b19429`.
- Bug script yang diketahui: jam selesai polish dihitung saat polish dimulai, sehingga terbaca "besok 07:30". Script dihentikan manual.

## 8. Yang belum / langkah berikutnya

1. Cek ulang di laptop: `flutter analyze` dan `flutter test`.
2. **Jalankan app di HP/emulator** (perlu Android Studio + `flutter doctor --android-licenses`, lalu `flutter run`). Sejauh ini belum ada yang mencoba app-nya secara langsung.
3. **Review kode** dengan mengirim zip `lib`, `test`, `docs`, `pubspec.yaml`.
4. **Uji provider AI** dari Settings → AI & Voice menggunakan key pengguna.
5. Versi berikutnya (di luar v1): login + sync (Supabase), asisten via Telegram/WhatsApp ala Hermes, widget home screen.
