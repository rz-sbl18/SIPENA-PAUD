# SIPENA PAUD

Aplikasi multiplatform (Android dan Web) untuk pencatatan tabungan siswa, buku penghubung guru dan wali murid, serta administrasi sekolah pada **POS PAUD Tunas Ceria** (Tugas Mata Kuliah Pemrograman Multiplatform).

## Fitur Utama

- **Autentikasi & Registrasi:** Login email/kata sandi Firebase, dialog lupa kata sandi (`sendPasswordResetEmail`), serta registrasi mandiri wali murid menggunakan nomor buku dan kode aktivasi.
- **Mobile Guru & Wali Murid (Android):** Pencatatan setoran/penarikan kas dengan nama pencatat dinamis, buku induk siswa, buku penghubung, serta pemantauan saldo tabungan oleh wali murid.
- **Web Admin & Laporan:** Meja kerja admin/guru berbasis peran, manajemen data siswa & pengumuman, serta ekspor laporan kas ke CSV.

## Menjalankan Aplikasi

1. Clone repositori dan masuk ke direktori proyek:
   ```bash
   git clone https://github.com/rz-sbl18/SIPENA-PAUD.git
   cd SIPENA-PAUD
   flutter pub get
   ```
2. Jalankan target Android atau Web:
   ```bash
   flutter run
   flutter run -d chrome
   ```
3. Jalankan pengecekan statis dan pengujian:
   ```bash
   flutter analyze --no-fatal-infos
   flutter test
   ```

## Build Rilis Android & Ikon Aplikasi

- **Ikon Aplikasi:** Saat ini `assets/icon/app_icon.png` masih menggunakan ikon *placeholder*. Untuk menggantinya dengan logo resmi, timpa file `assets/icon/app_icon.png` lalu jalankan:
  ```bash
  dart run flutter_launcher_icons
  ```
- **Release Signing:** Konfigurasi `android/app/build.gradle.kts` membaca `android/key.properties` bila tersedia (dan otomatis fallback ke `debug` jika belum ada). Salin `android/key.properties.example` menjadi `android/key.properties` dan isi dengan keystore lokal Anda (jangan pernah commit `key.properties` atau file `.jks`/`.keystore` ke repositori), lalu jalankan:
  ```bash
  flutter build apk --release
  ```

## Pengujian, QA, dan CI

- **CI Otomatis:** GitHub Actions (`.github/workflows/ci.yml`) menjalankan `flutter pub get`, `flutter analyze --no-fatal-infos`, dan `flutter test` pada setiap `push` dan `pull_request` ke `main`.
- **Dokumentasi QA & Deploy:**
  - [Checklist QA Android & Auth](docs/qa-android.md)
  - [Checklist QA Web](docs/qa-web.md)
  - [Panduan Deploy Web](docs/deploy-web.md)
- **Catatan Status:** Fitur tandai catatan sudah dibaca (**D-3**) masih menunggu implementasi `markNotesRead` pada backend (Orang 1).

## Struktur Proyek

```text
.github/
└── workflows/
    └── ci.yml
assets/
└── icon/
    └── app_icon.png
docs/
├── deploy-web.md
├── qa-android.md
└── qa-web.md
lib/
├── main.dart
├── core/
│   ├── theme/sipena_theme.dart
│   ├── data/sipena_store.dart
│   └── widgets/ledger_widgets.dart
└── features/
    ├── auth/
    │   ├── login_screen.dart
    │   └── parent_register_screen.dart
    ├── mobile/
    │   ├── parent_shell.dart
    │   ├── guru_shell.dart
    │   └── android_settings_screen.dart
    └── web/
        └── web_shell.dart
test/
├── add_announcement_test.dart
├── add_student_test.dart
├── app_test.dart
├── cash_mutation_test.dart
├── csv_export_test.dart
├── login_forgot_password_test.dart
├── mobile_shells_test.dart
├── parent_register_test.dart
└── role_routing_test.dart
```
