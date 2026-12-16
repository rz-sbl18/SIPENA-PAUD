# SIPENA PAUD

Aplikasi multiplatform (Android dan Web) untuk pencatatan tabungan siswa, buku penghubung guru dan wali murid, serta administrasi sekolah pada **POS PAUD Tunas Ceria** (Tugas Mata Kuliah Pemrograman Multiplatform).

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
   flutter analyze
   flutter test
   ```

## Struktur Proyek

```text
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
```
