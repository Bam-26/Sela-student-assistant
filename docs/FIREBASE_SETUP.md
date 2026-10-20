# Menyiapkan Firebase AI Logic (Gemini) untuk Sela

Sela **berjalan penuh tanpa Firebase**. Parser lokal (offline) memahami sebagian besar kalimat.
AI hanya dipakai untuk kalimat yang parser lokal kurang yakin (confidence < 0.6), dan hanya kalau
kamu menyalakannya di **Pengaturan → AI**. Selama Firebase belum diatur, Pengaturan menampilkan
"AI belum diatur — lihat README".

Panduan ini memakai paket **Spark (gratis)** dan backend **Gemini Developer API**. Tidak perlu
kartu kredit.

---

## 0. Yang perlu disiapkan

- Akun Google.
- Flutter SDK yang sama dengan proyek ini (`flutter --version`).
- Node.js (untuk Firebase CLI). Cek dengan `node --version`.
- Android SDK / emulator untuk mencoba hasilnya.

## 1. Buat project Firebase (paket Spark)

1. Buka <https://console.firebase.google.com> lalu klik **Create a project / Buat project**.
2. Beri nama, misalnya `sela-app`. Google Analytics **tidak perlu** (boleh dimatikan; Sela tidak
   memakai analytics).
3. Setelah project jadi, pastikan paketnya **Spark** (lihat di kiri bawah konsol).

## 2. Aktifkan Firebase AI Logic dengan Gemini Developer API

1. Di menu kiri pilih **Build → AI Logic** (dulu bernama "Vertex AI in Firebase").
2. Klik **Get started**.
3. Pilih penyedia **Gemini Developer API** (bukan Vertex AI Gemini API, yang butuh paket Blaze).
4. Ikuti wizard-nya. Firebase akan membuat API key Gemini dan menyimpannya di sisi server.
   Key ini **tidak** masuk ke aplikasi atau repo.
5. (Disarankan) Aktifkan **App Check** nanti kalau aplikasi akan dibagikan ke orang lain, supaya
   kuota tidak disalahgunakan.

## 3. Pasang CLI

```bash
npm install -g firebase-tools
firebase login

dart pub global activate flutterfire_cli
```

Pastikan folder pub global ada di PATH. Di Windows biasanya
`%LOCALAPPDATA%\Pub\Cache\bin`. Cek dengan `flutterfire --version`.

## 4. Jalankan `flutterfire configure`

Di folder proyek ini:

```bash
flutterfire configure
```

- Pilih project yang tadi dibuat.
- Pilih platform **android** (dan **ios** kalau perlu).
- Package name Android diambil dari `android/app/build.gradle.kts` (`applicationId`).

Hasilnya:

- `lib/firebase_options.dart` diganti dengan konfigurasi asli. File placeholder yang sekarang
  sengaja melempar `UnsupportedError`, sehingga `main.dart` tahu Firebase belum diatur.
- `android/app/google-services.json` ditambahkan.

> File-file ini berisi identitas project (bukan rahasia server), tetapi kalau repo-nya publik
> kamu boleh memasukkannya ke `.gitignore` dan menyimpannya di tempat lain.

## 5. Tambahkan plugin Google Services (kalau belum)

Versi FlutterFire terbaru biasanya menambahkannya sendiri. Kalau belum ada:

`android/settings.gradle.kts`, di blok `plugins { … }`:

```kotlin
id("com.google.gms.google-services") version "4.4.4" apply false
```

`android/app/build.gradle.kts`, di blok `plugins { … }`:

```kotlin
id("com.google.gms.google-services")
```

(Gunakan versi terbaru plugin kalau 4.4.4 sudah usang.)

## 6. (Opsional) Ganti model

Model diatur di satu tempat: [`lib/core/ai_config.dart`](../lib/core/ai_config.dart).

```dart
static const String model = 'gemini-2.5-flash';
static const Duration timeout = Duration(seconds: 8);
```

Kalau Google merilis model baru atau model lama dihentikan, cukup ganti string ini. Daftar model
ada di dokumentasi Firebase AI Logic.

## 7. Build ulang dan cek

```bash
flutter clean
flutter pub get
flutter run
```

Buka **Lainnya → Pengaturan → AI**. Statusnya harus **"Siap — Gemini bantu kalimat yang
rumit"**. Coba ketik kalimat yang aneh di kolom input Today. Kalau parser lokal kurang yakin,
Sela akan bertanya ke Gemini lalu tetap menampilkan kartu pratinjau sebelum menyimpan.

---

## Privasi

- Yang dikirim ke Gemini hanya **kalimat yang kamu ketik** plus konteks minimum: tanggal/jam
  sekarang, mata uang, serta kode dan nama mata kuliahmu (supaya kelas bisa dicocokkan),
  dan baris "Aturan Saya" yang belum dipahami Sela (sebagai konteks kebiasaanmu).
- Database, catatan, pengeluaran, dan jadwal lengkap **tidak pernah** dikirim.
- AI bisa dimatikan kapan saja di Pengaturan. Sela langsung kembali ke parser offline saja.

## Pemecahan masalah

| Gejala | Penyebab & solusi |
|---|---|
| Status tetap "AI belum diatur" | `lib/firebase_options.dart` masih placeholder, atau `Firebase.initializeApp` gagal. Jalankan ulang `flutterfire configure`, lalu `flutter clean`. Lihat log `Firebase not configured, AI disabled: …` di konsol. |
| Build Android gagal: `google-services.json` missing | File belum ada di `android/app/`. Jalankan `flutterfire configure` lagi untuk platform android. |
| Build gagal: plugin `com.google.gms.google-services` not found | Langkah 5 belum dilakukan, atau versinya tidak cocok dengan versi Android Gradle Plugin. Pakai versi terbaru. |
| AI siap tetapi hasil tidak pernah berubah | Normal untuk kalimat yang jelas: AI hanya dipanggil saat confidence < 0.6. Error, timeout (8 detik), atau kuota habis diabaikan diam-diam dan hasil lokal yang dipakai. |
| Error kuota / 429 | Batas gratis Gemini Developer API tercapai. Tunggu, atau kurangi pemakaian. Sela tetap jalan dengan parser lokal. |
| Model tidak ditemukan | Model di `ai_config.dart` sudah dihentikan. Ganti dengan model yang tersedia. |
