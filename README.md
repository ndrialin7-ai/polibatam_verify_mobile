# Polibatam Verify Mobile

Aplikasi Flutter khusus **Admin SILAU** (verifikasi berkas) dan **Admin Keuangan** (verifikasi pembayaran) untuk sistem Polibatam Verify. Aplikasi ini memakai REST API v1 dari repo web (`../polibatam-verify`), jadi backend harus sudah terpasang dulu (lihat README repo web).

## Daftar isi

1. [Prasyarat](#1-prasyarat)
2. [Pasang dependensi](#2-pasang-dependensi)
3. [Jalankan tanpa backend (mode contoh)](#3-jalankan-tanpa-backend-mode-contoh)
4. [Jalankan dengan backend lokal](#4-jalankan-dengan-backend-lokal)
5. [Jalankan dengan backend online](#5-jalankan-dengan-backend-online)
6. [Buat APK dan pasang di HP](#6-buat-apk-dan-pasang-di-hp)
7. [Tes](#7-tes)
8. [Masalah umum](#8-masalah-umum)

---

## 1. Prasyarat

| Perangkat | Keterangan |
|---|---|
| Flutter SDK (stabil terbaru) | `flutter doctor` harus hijau untuk Android |
| Android Studio | Untuk Android SDK dan emulator (Device Manager) |
| HP Android (opsional) | Aktifkan **Opsi pengembang → USB debugging** |
| Windows | Aktifkan **Developer Mode** (Settings → System → For developers): plugin Flutter butuh symlink |

## 2. Pasang dependensi

```powershell
cd C:\laragon\www\polibatam_verify_mobile
flutter pub get
flutter devices          # pastikan emulator/HP terdeteksi
```

## 3. Jalankan tanpa backend (mode contoh)

Data contoh di memori, cocok untuk melihat tampilan atau demo cepat:

```powershell
flutter run --dart-define=USE_MOCK=true
```

Login dengan email dan password apa saja; kode 2FA bisa 6 digit apa saja. Email yang mengandung kata `keuangan` masuk sebagai Admin Keuangan, selain itu sebagai Admin SILAU.

## 4. Jalankan dengan backend lokal

Alamat API diatur lewat `--dart-define=API_BASE_URL=...`. Nilai bawaannya `http://10.0.2.2:8000/api/v1`, yaitu laptop dilihat dari emulator Android.

**a. Emulator Android**

```powershell
# terminal 1, di repo web
php artisan serve
# terminal 2, di repo mobile
flutter run
```

**b. HP lewat kabel USB (paling mudah)**

`adb reverse` meneruskan port 8000 di HP ke laptop, jadi Wi-Fi dan firewall tidak berpengaruh:

```powershell
adb reverse tcp:8000 tcp:8000
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
```

**c. HP lewat Wi-Fi yang sama**

1. Backend harus mendengarkan semua alamat, bukan hanya localhost:

   ```powershell
   php artisan serve --host=0.0.0.0 --port=8000
   ```

2. Cari IP laptop dengan `ipconfig`: ambil IPv4 adaptor Wi-Fi (mis. `192.168.1.7`; abaikan `192.168.56.x` milik VirtualBox).
3. Izinkan port 8000 di Windows Firewall. Jalankan sekali di PowerShell **sebagai Administrator**:

   ```powershell
   Get-NetConnectionProfile     # lihat nama adaptor Wi-Fi
   Set-NetConnectionProfile -InterfaceAlias "<nama adaptor Wi-Fi>" -NetworkCategory Private
   New-NetFirewallRule -DisplayName "Polibatam Verify API 8000" -Direction Inbound -Protocol TCP -LocalPort 8000 -Action Allow -Profile Private
   ```

4. Uji dari browser HP: `http://192.168.1.7:8000/up` harus tampil (halaman "Application up").
5. Jalankan aplikasi:

   ```powershell
   flutter run --dart-define=API_BASE_URL=http://192.168.1.7:8000/api/v1
   ```

> Wi-Fi kampus/publik sering memblokir koneksi antar-perangkat (*client isolation*). Bila begitu, pakai cara (b) atau [§5](#5-jalankan-dengan-backend-online).

Akun uji (data dummy backend): `silau@polibatam-verify.test` dan `keuangan@polibatam-verify.test`, password `Uji12345!`. 2FA wajib: aktifkan dulu lewat web, lalu masukkan kode dari aplikasi authenticator.

## 5. Jalankan dengan backend online

Bila backend sudah online (server sungguhan atau tunnel demo, lihat README repo web §12), arahkan aplikasi ke alamat HTTPS-nya. HP bisa memakai jaringan apa saja, termasuk data seluler:

```powershell
flutter run --dart-define=API_BASE_URL=https://<domain>/api/v1
```

## 6. Buat APK dan pasang di HP

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://<domain>/api/v1
```

Hasilnya `build\app\outputs\flutter-apk\app-release.apk`. Cara memasang:

- Lewat kabel USB: `adb install -r build\app\outputs\flutter-apk\app-release.apk`.
- Tanpa kabel: kirim file APK ke HP (Drive, WhatsApp, dll.), buka, lalu izinkan **Instal aplikasi tidak dikenal** untuk aplikasi pembukanya.

Catatan:

- Build rilis **hanya mengizinkan HTTPS**; `http://` hanya berjalan di build debug (`flutter run`). Jadi APK rilis harus diarahkan ke backend online, bukan ke IP laptop.
- Alamat API tertanam saat build. Bila domain berubah, build ulang APK.
- APK saat ini ditandatangani dengan kunci debug: cukup untuk dipasang langsung, tetapi tidak untuk Play Store. Untuk Play Store perlu keystore rilis dan `applicationId` sendiri (sekarang `com.example.polibatam_verify_mobile`), lihat [panduan Flutter](https://docs.flutter.dev/deployment/android).

## 7. Tes

```powershell
flutter analyze
flutter test                     # widget test, memakai data contoh
```

Tes integrasi terhadap API sungguhan: isi `uji.json` (`TOKEN_SILAU`, `TOKEN_KEUANGAN`, `API_BASE_URL`), lalu:

```powershell
flutter test test_integrasi --dart-define-from-file=uji.json
```

Panduan uji manual lengkap: `doc/uji/PM.md` di repo web.

## 8. Masalah umum

| Gejala | Penyebab & solusi |
|---|---|
| Login gagal "tidak dapat terhubung" | Alamat API salah atau backend tak terjangkau. Buka `<alamat>/up` dari browser HP; bila gagal, cek §4c (firewall, `--host=0.0.0.0`) |
| Emulator tidak bisa ke `127.0.0.1:8000` | Di emulator, `127.0.0.1` adalah emulator itu sendiri. Pakai bawaan `10.0.2.2` |
| APK rilis tidak bisa login padahal `flutter run` bisa | APK rilis diarahkan ke `http://`. Pakai alamat `https://` (§6) |
| "Aplikasi mobile hanya untuk Admin SILAU dan Admin Keuangan." | Akun bukan Admin SILAU/Keuangan. Memang dibatasi |
| `flutter run` gagal di Windows soal symlink | Developer Mode belum aktif (§1) |
| Perubahan kode tidak muncul | Tekan `R` (hot restart) di terminal `flutter run` |
