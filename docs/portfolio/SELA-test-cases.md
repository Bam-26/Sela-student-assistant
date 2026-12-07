# SELA — test case manual

Uji di HP Android dengan APK release. Isi kolom **Hasil** dengan `Lulus` / `Gagal`, dan tulis
catatan kalau gagal. Hasil di bawah belum diisi: belum ada yang diuji manual.

| Perangkat | Android | Versi app | Tanggal uji | Penguji |
|---|---|---|---|---|
| | | 0.1.4 (5) | | |

## FR-01 — Timeline Hari Ini

| ID | Langkah | Hasil yang diharapkan | Hasil | Catatan |
|---|---|---|---|---|
| TC-01 | Buka app setelah onboarding | Today tampil: tanggal, minggu akademik, kelas hari ini dengan ruangan | | |
| TC-02 | Lihat timeline saat ada kelas berlangsung | Penanda jam sekarang ada di posisi yang benar | | |
| TC-03 | Buat tugas dengan deadline kemarin | Tugas muncul di bagian Overdue | | |
| TC-04 | Centang tugas di Today, lalu tekan Undo | Tugas selesai, lalu kembali belum selesai | | |

## FR-02 — Jadwal kuliah dan perubahan kelas

| ID | Langkah | Hasil yang diharapkan | Hasil | Catatan |
|---|---|---|---|---|
| TC-05 | Tandai satu kelas minggu ini **batal** | Kelas tampil dicoret di Today dan Kalender; minggu depan tetap normal | | |
| TC-06 | Ubah **ruangan** satu kelas | Ruang lama dicoret, ruang baru tampil dengan stempel Room changed | | |
| TC-07 | Tambah **kelas pengganti** ("kelas pengganti SWE407 besok jam 2 di A3-204") | Kelas pengganti muncul besok jam 14:00 dengan label | | |
| TC-08 | Cek minggu libur semester di Kalender | Tidak ada kelas di minggu libur | | |

## FR-03 — Import timetable XMUM

| ID | Langkah | Hasil yang diharapkan | Hasil | Catatan |
|---|---|---|---|---|
| TC-09 | Timetable → Import → pilih file HTML timetable | Preview kelas tampil sebelum disimpan | | |
| TC-10 | Konfirmasi import | Semua kelas tampil di hari, jam, dan ruangan yang benar | | |
| TC-11 | Import file yang sama sekali lagi | Kelas tidak dobel | | |
| TC-12 | Pilih file yang bukan timetable | Muncul pesan error, data lama tidak berubah | | |

## FR-04 — Input bahasa alami

| ID | Langkah | Hasil yang diharapkan | Hasil | Catatan |
|---|---|---|---|---|
| TC-13 | Ketik "submit FYP report jumat" | Preview: Task, deadline Jumat ini | | |
| TC-14 | Ketik "kopi 8.5" | Preview: pengeluaran 8.50 dalam mata uang yang dipilih | | |
| TC-15 | Ketik "meeting tiap Senin jam 9 pagi" | Preview: acara berulang setiap Senin 09:00 | | |
| TC-16 | Ketik "Party jumat di cancel" (Party sudah ada) | Minta konfirmasi, item terhapus, bisa Undo; tidak membuat tugas baru | | |
| TC-17 | Tekan mic dan ucapkan satu kalimat | Kata yang terdengar tampil untuk dicek sebelum disimpan | | |

## FR-05 — Saran di waktu kosong

| ID | Langkah | Hasil yang diharapkan | Hasil | Catatan |
|---|---|---|---|---|
| TC-18 | Punya tugas belum selesai dan celah ≥ 15 menit hari ini | Kartu saran Sela muncul di Today | | |
| TC-19 | Tekan **Put it here** | Tugas terjadwal di celah itu | | |
| TC-20 | Tekan **Dismiss** | Saran itu hilang sampai besok | | |
| TC-21 | Tulis di Aturan Saya "paper minimal 2 jam", lalu cek saran | Tugas paper hanya disarankan di celah ≥ 2 jam | | |

## Ringkasan

| Total | Lulus | Gagal | Belum diuji |
|---|---|---|---|
| 21 | | | 21 |

## Pengujian otomatis (sudah dijalankan)

- 3 Desember 2026: `flutter test` 1.016 lulus, 0 gagal; `flutter analyze` 0 error.
