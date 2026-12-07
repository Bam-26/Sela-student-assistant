# SELA — bahan portofolio

Semua isi di folder ini siap disalin ke portofolio. Link GitHub diisi sendiri.

| Isi | Lokasi |
|---|---|
| Teks portofolio | file ini |
| Template + hasil test manual | [SELA-test-cases.md](SELA-test-cases.md) |
| Screenshot (6, 1170×2532) | [screenshots/](screenshots/) |
| Logo / ikon app | [logo/](logo/) |

---

## 1. Ringkasan proyek

**Sela — asisten pribadi untuk mahasiswa**

Sela adalah aplikasi Android untuk mahasiswa yang menyatukan tugas, catatan, jadwal kuliah,
kalender, dan catatan pengeluaran dalam satu app. Pengguna cukup mengetik seperti mengirim
pesan ("kelas pengganti SWE407 besok jam 2 di A3-204", "kopi 8.5", "submit FYP report jumat"),
lalu Sela mengenali apakah itu tugas, acara, catatan, perubahan kelas, atau pengeluaran.

Nama *Sela* berasal dari "sela waktu". Sela mencari celah waktu kosong di antara kelas dan
menyarankan tugas yang bisa dikerjakan di celah itu.

| | |
|---|---|
| **Untuk siapa** | Mahasiswa yang jadwal kuliahnya sering berubah (kelas batal, pindah ruang, kelas pengganti) dan merasa app planner biasa terlalu banyak form |
| **Tahun** | 2026 (Oktober – Desember) |
| **Peran** | Product owner, perancang requirement & desain, pengarah AI coding (Claude Code), penguji |
| **Platform** | Android (APK). Offline, tanpa akun |
| **Status** | Versi 0.1.4, 1.016 test otomatis lulus |

**Tech stack**

- **Flutter & Dart** — aplikasi mobile
- **Riverpod** — state management · **go_router** — navigasi
- **Drift (SQLite)** — database lokal, dengan transaksi dan migrasi skema
- **flutter_local_notifications** — briefing pagi, ringkasan besok, pengingat kelas
- **flutter_secure_storage** — menyimpan API key AI milik pengguna
- **speech_to_text / record** — input suara
- **AI opsional (bring your own key)** — Gemini, OpenAI, Claude, atau endpoint sendiri; parser lokal EN/ID/MS tetap jalan tanpa AI
- **Arsitektur** — feature-first clean architecture: presentation → domain (Dart murni, full unit test) → data
- **Proses** — incremental development dengan Claude Code: 11 increment dibangun otomatis semalaman, lalu polish dan perbaikan manual

---

## 2. Requirement (FR-01 – FR-05)

Requirement ini ditulis untuk Claude sebagai acuan perilaku app. Versi lengkap (F1–F19) ada di
`docs/SPEC.md`.

### FR-01 — Timeline "Hari Ini"
Layar utama menampilkan tanggal, minggu akademik, kelas (dengan ruangan), acara, sesi kerja
tugas, dan celah waktu kosong dalam satu timeline. Tugas yang lewat deadline muncul di bagian
*Overdue*, dan tugas yang belum selesai bisa digeser ke besok.

*Kriteria penerimaan:* penanda jam sekarang berada di posisi yang benar; bagian Overdue/Due soon
disembunyikan kalau kosong; centang tugas bisa di-Undo.

### FR-02 — Jadwal kuliah yang paham perubahan
Jadwal semester diisi sekali dan berulang tiap minggu, melewati minggu libur. Satu pertemuan
bisa ditandai **batal**, **pindah waktu**, **pindah ruang**, atau ditambah **kelas pengganti**,
tanpa mengubah minggu lain.

*Kriteria penerimaan:* kelas lama tampil dicoret dan kelas pengganti tampil dengan label, sama di
Today, Kalender, dan pengingat.

### FR-03 — Import timetable dari HTML portal kampus (XMUM)
Pengguna mengunggah file HTML timetable; app menampilkan preview kelas sebelum disimpan.

*Kriteria penerimaan:* rowspan, hari, jam, ruangan, dan rentang minggu terbaca benar; mata kuliah
yang sudah ada dipakai ulang berdasarkan kode; penyimpanan bersifat atomik (gagal = semua data
jadwal kembali seperti semula, ada tombol coba lagi); import berulang tidak menggandakan kelas.

### FR-04 — Input bahasa alami (smart input)
Satu kolom input mengenali tugas, acara, catatan, wishlist, pengeluaran, pembatalan, dan kelas
pengganti dalam bahasa Inggris, Indonesia, dan Melayu, termasuk tanggal, jam, lokasi, kode mata
kuliah, tag, dan pengulangan ("tiap Senin", "every 2 weeks").

*Kriteria penerimaan:* preview yang bisa diedit muncul saat mengetik; hasil yang ragu tidak
disimpan otomatis; perintah batal ("Party jumat di cancel") mencari item yang sudah ada, selalu
minta konfirmasi, dan bisa di-Undo — tidak pernah membuat tugas baru.

### FR-05 — Saran di waktu kosong
Sela mencari celah minimal 15 menit dan menyarankan tugas yang paling mendesak berdasarkan
deadline dan "Aturan Saya" (misalnya "paper minimal 2 jam").

*Kriteria penerimaan:* tombol *Put it here* menjadwalkan tugas ke celah itu, *Later* melewati
celah itu, *Dismiss* menyembunyikan saran untuk hari itu; menerima saran makan tidak membuat acara
ganda walaupun ditekan berulang.

---

## 3. Pengujian

**Otomatis.** 1.016 test (unit, widget, integrasi SQLite) lulus pada 3 Desember 2026, dan
`flutter analyze` 0 error. Logika domain (pengulangan kelas, pencari waktu kosong, parser,
saran) ditulis dalam Dart murni sehingga bisa diuji tanpa emulator.

**Manual.** Test case per requirement ada di [SELA-test-cases.md](SELA-test-cases.md). Kolom
hasil diisi setelah diuji di HP.

---

## 4. Bug yang ditemukan dan pelajarannya

| # | Bug | Penyebab | Perbaikan | Pelajaran |
|---|---|---|---|---|
| 1 | "got paid" tercatat sebagai **pengeluaran**, dan "kena tilang 100rb" berhenti dianggap pengeluaran | Kata kunci baru di parser bentrok dengan daftar kata yang sudah ada ("paid" = kata belanja, "kena" jadi kata niat) | Daftar kata dicek silang, ditambah test regresi untuk kalimat-kalimat itu | Setiap kata kunci baru harus diuji terhadap kalimat lama, bukan hanya kalimat baru |
| 2 | "Party di hari jumat di cancel" malah **membuat tugas baru** bernama "Party" | Parser belum punya konsep "batalkan item yang sudah ada" | Perintah batal mencari item berdasarkan judul + tanggal, wajib konfirmasi, bisa Undo; kalau tidak ketemu, tidak membuat apa pun | Perintah yang menghapus data harus selalu konfirmasi dan bisa dibatalkan |
| 3 | File backup yang **hanya berisi header** bisa menghapus semua data lokal saat restore | Bagian yang hilang dianggap "kosong", lalu tabel dikosongkan | Restore menolak file yang bagiannya tidak lengkap **sebelum** menulis apa pun | Validasi dulu, tulis kemudian, dan semua dalam satu transaksi |
| 4 | Menekan "Got it" pada saran makan siang bisa membuat **acara ganda** | Acara dan feedback disimpan terpisah, tanpa ID tetap | Disimpan dalam satu transaksi database dengan ID yang stabil | Operasi multi-tabel harus atomik dan aman kalau diulang |
| 5 | Migrasi database v3 **gagal di test** padahal di HP aman | Test migrasi v1 hanya membuat tabel `items`, padahal database v1 asli juga punya `expenses` | Test migrasi memakai skema lama yang lengkap | Test migrasi harus meniru database lama yang sebenarnya |
| 6 | 1 dari 1.016 test gagal hanya dalam **bahasa Indonesia** | `tester.pageBack()` mencari tooltip "Back", padahal di ID tertulis "Kembali" | Test menekan `BackButton` langsung | Test UI harus dijalankan di semua bahasa yang didukung |
| 7 | Script build semalaman menulis jam selesai "besok 07:30" | Jam selesai dihitung saat polish *dimulai* | Dicatat, script dihentikan manual | Otomasi tetap perlu dicek manusia |

**Pelajaran tentang bekerja dengan AI**

- AI kadang mengubah lebih dari yang diminta (diminta ekspresi maskot baru, malah menggambar maskot
  baru). Solusinya aturan tertulis di `CLAUDE.md`: ubah hanya yang diminta.
- Test yang ditulis AI tapi belum dijalankan belum terbukti. Hasil akhir selalu diverifikasi
  dengan `flutter analyze` dan `flutter test`.
- Keputusan dicatat di `docs/DECISIONS.md` dan kesalahan berulang di
  `docs/COMMON-MISTAKES.md`, supaya sesi berikutnya tidak mengulanginya.

---

## 5. Screenshot

| File | Halaman |
|---|---|
| `screenshots/1-today.png` | Hari Ini: kelas, ruangan pindah (stempel *Room changed*), waktu kosong, kartu saran Sela |
| `screenshots/2-tasks.png` | Tasks: filter Open / No date / Upcoming / Overdue / Done |
| `screenshots/3-calendar-week.png` | Kalender mingguan: kelas batal dicoret, kelas pengganti diberi bingkai merah, Sabtu ikut tampil |
| `screenshots/4-calendar-month.png` | Kalender bulanan: titik warna mata kuliah dan penanda deadline |
| `screenshots/5-money.png` | Money: pengeluaran hari ini, sisa uang bulan ini |
| `screenshots/6-timetable.png` | Timetable: semester dan daftar mata kuliah |

Screenshot dibuat dari kode app yang asli dengan data contoh (bukan data pribadi), lewat
`flutter test tool/portfolio_screenshots_test.dart`.

**Logo:** `logo/sela-icon.svg` (vektor, bisa diperbesar), `logo/sela-icon-192.png` (ikon
launcher), `logo/sela-mascot-1024.png` (maskot Sela).

---

## 6. Link

| | |
|---|---|
| GitHub | *(diisi sendiri)* |
| APK | *(upload `build/app/outputs/flutter-apk/app-release.apk` ke GitHub Releases, lalu tempel link-nya)* |
| Demo | *(link video demo kalau ada)* |
