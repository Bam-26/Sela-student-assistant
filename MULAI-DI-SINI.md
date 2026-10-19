# Sela — Panduan menjalankan build semalaman (Windows)

Waktu setup: sekitar **30–45 menit** (paling lama saat download Flutter). Setelah script jalan,
kamu bisa tidur. Laptop harus **menyala, dicolok charger, dan terhubung internet** sampai pagi.

---

## 1. Install Git

Buka **PowerShell** (Start → ketik "PowerShell"), lalu jalankan:

```powershell
winget install --id Git.Git -e
```

Kalau `winget` tidak ada, download dari https://git-scm.com/downloads/win dan install dengan
pilihan default. **Tutup PowerShell, lalu buka lagi** setelah selesai.

## 2. Install Flutter

```powershell
mkdir C:\src
git clone https://github.com/flutter/flutter.git -b stable C:\src\flutter
$p = [Environment]::GetEnvironmentVariable('Path','User')
[Environment]::SetEnvironmentVariable('Path', "$p;C:\src\flutter\bin", 'User')
```

**Tutup PowerShell, buka lagi**, lalu jalankan:

```powershell
flutter --version
```

Perintah pertama ini akan men-download Dart SDK (beberapa menit). Malam ini kamu **belum perlu**
Android Studio: test berjalan tanpa Android. Kalau `flutter doctor` memberi tanda merah untuk
Android/Visual Studio, abaikan dulu.

## 3. Install Claude Code

```powershell
irm https://claude.ai/install.ps1 | iex
```

Tutup dan buka lagi PowerShell, lalu cek dengan `claude --version`.

## 4. Taruh folder project

Extract zip ini ke **`C:\dev\sela`**. Path tidak boleh mengandung spasi, dan **jangan** taruh di
dalam folder project scraping-mu. Lalu:

```powershell
cd C:\dev\sela
powershell -ExecutionPolicy Bypass -File .\scripts\check-setup.ps1
```

Semua baris harus `[OK]`.

## 5. Login Claude Code (sekali saja)

```powershell
cd C:\dev\sela
claude
```

- Pilih login dengan **akun Claude (claude.ai)**, yaitu akun yang sama dengan langganan kamu.
- Kalau ditanya apakah kamu percaya folder ini (*trust this folder*), jawab **Yes**.
- Ketik `/exit`.

Setelah itu jalankan sekali lagi dengan mode tanpa izin, terima peringatannya, lalu `/exit`:

```powershell
claude --dangerously-skip-permissions
```

Langkah ini memastikan peringatan sekali-pakai sudah diterima, supaya nanti tidak menghentikan
script di tengah malam.

## 6. Cegah laptop tidur

```powershell
powercfg /change standby-timeout-ac 0
powercfg /change hibernate-timeout-ac 0
```

- Script juga mencegah sleep selama berjalan, tapi pengaturan di atas lebih aman.
- **Jangan tutup lid laptop.** Atau ubah dulu di Control Panel → Power Options → *Choose what
  closing the lid does* → *Do nothing* (saat dicolok).
- Layar boleh mati sendiri; itu tidak masalah.

## 7. Jalankan builder

Pakai **jendela PowerShell terpisah** (bukan terminal VS Code). Kalau VS Code tertutup, prosesnya
ikut mati.

```powershell
cd C:\dev\sela
powershell -ExecutionPolicy Bypass -File .\scripts\run-overnight.ps1 -PolishUntil 07:30
```

Yang terjadi setelah itu:

1. Script membuat project Flutter, lalu menjalankan **increment 00 → 10** satu per satu.
2. Setiap increment dicek dengan `flutter analyze` + `flutter test`. Kalau lulus, langsung
   di-commit ke git.
3. Kalau gagal, Claude diberi log error-nya dan mencoba lagi (maksimal 4 kali). Kalau tetap
   gagal, hasilnya disimpan sebagai *partial*, dicatat, lalu lanjut ke increment berikutnya.
   Increment berikutnya diminta ikut membereskan sisa masalah itu.
4. Kalau kena **limit 5 jam atau limit mingguan**, script membaca jam reset dari pesan Claude,
   menunggu sampai jam itu, lalu **lanjut sendiri**.
5. Setelah semua increment selesai, script melakukan **polish pass** berulang sampai jam 07:30.
   Setiap pass yang membuat test gagal otomatis di-*revert*.

Script bisa dihentikan kapan saja dengan `Ctrl+C`. Kalau dijalankan lagi dengan perintah yang
sama, script melanjutkan dari increment yang belum selesai.

## 8. Ngintip progres

- Buka file **`C:\dev\sela\.autobuild\PROGRESS.md`** untuk tabel status semua increment.
- `.autobuild\BLOCKED.md` berisi increment yang belum berhasil.
- `docs\build-log\` berisi ringkasan dari Claude per increment.
- `.autobuild\logs\` berisi log mentah.

**Opsional, lewat HP:** buka PowerShell **kedua** di `C:\dev\sela`, jalankan `claude remote-control`,
lalu scan QR-nya dengan app Claude di HP (tab Code). Dari HP kamu bisa bertanya, misalnya
*"baca .autobuild/PROGRESS.md, sudah sampai mana?"*. Pakai ini untuk **membaca saja**, jangan
minta dia mengubah kode selagi builder jalan, supaya tidak bentrok. Pemakaian ini juga ikut
menghitung kuota kamu.

## 9. Besok pagi

1. Buka `.autobuild\PROGRESS.md` dan `.autobuild\BLOCKED.md`.
2. Kirim isi kedua file itu ke chat Claude, supaya kita review bersama dan putuskan perbaikan.
3. Install **Android Studio** (untuk Android SDK + emulator), atau pakai HP Android lewat USB
   dengan *USB debugging* aktif. Lalu jalankan `flutter run` di `C:\dev\sela`.
4. Setup Firebase + Gemini mengikuti `docs/FIREBASE_SETUP.md` (dibuat oleh increment 09).
   Sebelum itu, app tetap jalan penuh dengan parser lokal.

---

### Catatan penting

- `--dangerously-skip-permissions` membuat Claude Code bebas menjalankan perintah di laptopmu
  tanpa bertanya. Aturan di `CLAUDE.md` membatasi dia ke folder project ini, tapi aturan itu
  tidak dijamin 100%. Karena itu, jangan simpan file penting di dalam `C:\dev\sela`.
- Claude Code memakai kuota langganan yang sama dengan claude.ai. Selama builder jalan, chat
  biasa juga ikut menghabiskan kuota yang sama.
- Proses scraping di VS Code boleh tetap jalan. Laptop mungkin hanya jadi sedikit lebih lambat.
