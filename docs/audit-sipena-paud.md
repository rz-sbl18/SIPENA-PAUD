# SIPENA PAUD: Audit dan Pembagian Kerja (untuk dibaca AI)

## 0. Instruksi untuk AI (baca ini dulu)

Berkas ini adalah brief proyek. Pengguna akan menempelkannya lalu menulis satu kalimat seperti **"saya Orang 1"**, **"saya Orang 2"**, atau **"saya Orang 3"**.

Saat itu terjadi:

1. Pahami bagian 1 (konteks) dan bagian 2 (aturan bersama).
2. Buka **hanya** bagian peran pengguna (bagian 4, 5, atau 6). Itu daftar kerjanya.
3. Jangan mengerjakan tugas orang lain. Jika tugas pengguna bergantung pada orang lain, katakan apa yang ditunggu.
4. Mulai dari tugas dengan prioritas P0 tertinggi yang tidak menunggu pihak lain. Jelaskan rencana dalam beberapa kalimat, lalu kerjakan.
5. Jika pengguna tidak menyebut nomor, tanyakan satu kali: "Anda Orang 1, 2, atau 3?"
6. Jangan menebak. Jika perlu membaca berkas, baca dulu. Kondisi konsol Firebase tidak bisa Anda lihat, jadi minta pengguna melaporkannya.
7. Jangan meminta atau menerima kata sandi, kunci layanan, atau rahasia lain di percakapan.
8. Berkomunikasi dalam bahasa Indonesia.
9. Setiap tugas selesai bila memenuhi "Syarat selesai" di bagian 2.

Pemetaan cepat:

| Kalimat pengguna | Bagian yang dipakai |
|---|---|
| saya Orang 1 | bagian 4 (backend, keamanan, data) |
| saya Orang 2 | bagian 5 (web desktop) |
| saya Orang 3 | bagian 6 (Android, autentikasi, QA, dokumentasi) |

## 1. Konteks proyek

- **Aplikasi:** SIPENA PAUD, aplikasi Flutter (Android + Web) untuk POS PAUD Tunas Ceria. Isinya buku tabungan siswa, buku komunikasi guru dan orang tua, serta administrasi sekolah. Proyek tugas kuliah multiplatform.
- **Repo:** `https://github.com/rz-sbl18/SIPENA-PAUD`, cabang utama `main`. Pemilik repo: `rz-sbl18`.
- **Backend:** Firebase Auth (email/kata sandi) dan Cloud Firestore, proyek `sipena-paud`.
- **Peran pengguna:** `admin` (pengelola, Ibu Neni), guru, dan wali murid (`parent`).
- **Arsitektur data:** `SipenaStore` (`ChangeNotifier`) membungkus antarmuka `SipenaRepository`. Ada dua implementasi: `InMemorySipenaRepository` (untuk tes) dan `FirebaseSipenaRepository` (dipakai `main.dart`).
- **Koleksi Firestore:** `users/{uid}`, `students/{bookNo}`, `activation_codes/{bookNo}`, `mutations/{receiptNo}`, `notes`, `announcements`, `settings/school`.
- **Rules:** `firestore.rules` sudah dideploy. Fungsi bantu: `hasProfile`, `isAdmin`, `isTeacher`, `isStaff`, `isParentOf(bookNo)`. Registrasi wali memakai satu `WriteBatch` dan rules memvalidasinya dengan `getAfter`.
- **Fitur yang sudah ada:** login, Tambah Siswa (nomor buku dan kode aktivasi otomatis), Catat Setoran, Catat Penarikan (menolak di atas saldo), Tulis Pengumuman (sudah digabung lewat PR #4), registrasi wali dengan kode aktivasi.
- **Status git:** `main` ada di `749dffd`. PR #4 (`tambah-pengumuman`, commit `43ec488`) sudah digabung pada 27 Desember 2026; pengumuman setelah F5 tetap perlu diuji. Berkas audit ini ditambahkan lewat PR terpisah.
- **Tes yang ada:** `test/app_test.dart` (6), `test/add_student_test.dart` (6), `test/add_announcement_test.dart` (5), dan `firestore-tests/rules.test.js` (17 skenario, **belum pernah dijalankan**).
- **Uji manual yang sudah lulus:** login, Tambah Siswa, Setoran, Penarikan.
- **Belum diuji:** registrasi wali, pengumuman setelah F5, alur guru, dokumen `settings/school`.
- **Batas pengetahuan:** kondisi konsol Firebase (App Check, pembatasan API key, backup) tidak diketahui.
- **Tenggat:** belum diketahui.

## 2. Aturan bersama

### Kepemilikan berkas
| Orang | Memiliki |
|---|---|
| 1 | `firestore.rules`, `firestore-tests/`, `lib/repositories/*`, `lib/models/*`, `lib/core/data/*`, `firebase.json`, konsol Firebase |
| 2 | `lib/features/web/**`, `web/`, konfigurasi hosting, pemilihan layar di `lib/main.dart` |
| 3 | `lib/features/mobile/**`, `lib/features/auth/**`, `android/**`, `README.md`, `docs/`, `.github/` |

- Antarmuka repositori (`lib/repositories/sipena_repository.dart`) **hanya diubah Orang 1**. Orang 2 dan 3 mengajukan kebutuhan lewat isu GitHub atau pesan ke Orang 1, lalu menunggu perubahannya digabung.
- Jangan mengedit berkas milik orang lain tanpa kesepakatan. Jika terpaksa, ubah sekecil mungkin dan sebut di deskripsi PR.

### Alur git
- Satu fitur, satu cabang, satu PR. Nama cabang: `fitur/<singkat>` atau `perbaikan/<singkat>`.
- Commit atas nama sendiri dan bertanda tangan. Jangan push langsung ke `main`.
- Tinjauan oleh satu orang lain sebelum digabung. Gabungkan dengan **Squash and merge**.
- Jangan force-push ke `main`.

### Syarat selesai tiap tugas
1. `flutter analyze` tanpa temuan.
2. `flutter test` lulus.
3. Perubahan rules: `npm test` lulus di `firestore-tests/` dan ada skenario baru untuk perubahan itu.
4. Diuji manual untuk peran terkait (admin, guru, wali). Hasilnya ditulis di deskripsi PR.
5. Kode berjalan tanpa `unawaited` pada operasi yang mengubah data.

### Skala prioritas
- **P0**: harus selesai sebelum dipakai sekolah.
- **P1**: perlu untuk pemakaian harian.
- **P2**: peningkatan.

## 3. Keputusan yang harus diambil dulu

| ID | Pertanyaan | Rekomendasi | Menghambat |
|---|---|---|---|
| D1 | Apa yang dilakukan dengan "PIN"? | Ubah label menjadi kata sandi (minimal 8 karakter, tanpa isian bawaan). Ganti "Ganti PIN" dengan "Ganti kata sandi" lewat autentikasi ulang Firebase. | B1, B2, B3 |
| D2 | Cara membuat akun guru | Paket Spark: aplikasi Firebase kedua di sisi klien. Paket Blaze: Cloud Functions. | B6 |
| D3 | Notifikasi | Dalam aplikasi dulu, push ditunda. | D-3, D-4 |
| D4 | Hosting web | Firebase Hosting. | E3 |
| D5 | Batas tarik guru dan setoran minimum (nilai dan siapa yang mengubah) | Tanyakan ke Ibu Neni, simpan di `settings/school`, periksa di rules. | A6 |

Jika keputusan belum diambil, AI menandai tugas yang bergantung padanya sebagai "menunggu keputusan" dan mengerjakan tugas lain.

## 4. Orang 1: backend, keamanan, dan data

**Tujuan:** data uang benar dan aman, rules terbukti bekerja, kontrak repositori siap dipakai Orang 2 dan 3.

**Kerjakan lebih dulu:** kontrak repositori, supaya Orang 2 dan 3 tidak menunggu.

### Tugas
| ID | P | Yang dikerjakan | Lokasi dan detail |
|---|---|---|---|
| B4 | P0 | Jalankan `npm test` di `firestore-tests/`, perbaiki rules atau tes yang gagal, laporkan hasilnya. Skrip: `firebase emulators:exec --config ../firebase.json --only firestore --project demo-sipena "node --test"`. Emulator butuh Java dan Firebase CLI. | `firestore-tests/rules.test.js`, `firestore.rules` |
| A1 | P0 | `recordDeposit` dan `recordWithdrawal` memakai `unawaited(_commitAtomicMutation(...))`, sehingga kegagalan server tidak sampai ke UI. Ubah menjadi `Future` yang ditunggu dan lempar kesalahan yang jelas. Beri tahu Orang 2 dan 3 bahwa tanda tangan berubah. | `firebase_sipena_repository.dart` sekitar baris 339 dan 383 |
| A2 | P0 | `dateLabel: 'Hari ini'` dan `timeLabel: 'Baru saja'` ikut tersimpan permanen. Jangan simpan label. Simpan `createdAt` dan hitung label saat tampil (ada `formatDateLabel` di `lib/core/constants/formatters.dart`). Pertimbangkan migrasi data lama. | baris sekitar 325-326 dan 369-370 |
| A3 | P0 | Nomor kuitansi dari `millisecondsSinceEpoch % 100000` bisa bertabrakan. Rules melarang update `mutations`, jadi tabrakan membuat transaksi gagal. Buat nomor yang unik (misalnya berbasis tanggal ditambah urutan atau ID acak yang cukup panjang). | `_generateReceiptNo`, baris sekitar 304-308 |
| B6 | P0 | `addTeacherAccount` menulis `users` dengan ID acak tanpa akun Auth, sehingga guru tidak bisa login. Implementasikan sesuai D2. | baris sekitar 490 |
| B8 | P0 | Buat akun admin sungguhan untuk Ibu Neni (Auth + dokumen `users/{uid}` dengan `role: admin`), lalu nonaktifkan akun uji `uji@gmail.com`. Ini langkah di konsol, minta pengguna melakukannya dan memastikan UID di dokumen sama dengan UID di Auth. | konsol Firebase |
| B5 | P1 | Aktifkan App Check dan batasi API key. Kode aktivasi `TC-` + 6 karakter dari 31 simbol hanya dilindungi jumlah kemungkinan. | konsol, `student_identifiers.dart` |
| B9 | P1 | Atur cadangan atau ekspor Firestore terjadwal. | konsol |
| A6 | P1 | Berlakukan `minDeposit` dan `teacherWithdrawalLimit` di rules dan repositori (nilai dari D5). Tambahkan `updateSchoolSettings` yang ditunggu. Orang 2 membuat form-nya. | `settings/school` |
| D-1 | P1 | Tambah `updateStudent` (ubah data, nonaktifkan). Rules: hanya admin. | repositori dan rules |
| D-3 | P1 | Tambah `markNotesRead`. `readInfo` saat ini statis. | repositori dan model |
| E7 | P1 | Lindungi `main`, wajibkan PR, hapus cabang liar (`fix/firestore-security`, cadangan lokal). | pengaturan GitHub |
| A5 | P2 | Pastikan perubahan saldo oleh guru selalu disertai catatan mutasi, misalnya `lastReceiptNo` di dokumen siswa dan pemeriksaan `getAfter` di rules. | `teacherMoneyUpdate` |
| B7 | P2 | Batasi API key di `google-services.json`. Berkas itu bukan rahasia. | konsol |
| D-6 | P2 | Satu wali dengan lebih dari satu anak (saat ini satu `studentBookNo` per pengguna). | model dan rules |
| D-8 | P2 | Sembilan listener `snapshots()` tanpa batas. Tambah `limit` atau paginasi jika data tumbuh. | `_startListeners()` |
| E5 | P2 | Tambah tes untuk repositori Firebase. | `test/` |

### Jangan sentuh
`lib/features/**` dan `android/**` (milik Orang 2 dan 3).

## 5. Orang 2: web desktop

**Tujuan:** tampilan web sesuai peran, bersih dari sisa prototipe, siap di-hosting.

**Ketergantungan:** A4, A6, D-1 menunggu kontrak repositori dari Orang 1. Mulai dari C1-C3.

### Tugas
| ID | P | Yang dikerjakan | Lokasi dan detail |
|---|---|---|---|
| C1 | P0 | `main.dart` memilih tampilan dari lebar layar, bukan peran. Pilih dari `currentUserProfile.role`: admin dan guru ke tampilan staf, wali ke `ParentShell`. Tentukan juga perilaku guru di layar lebar (tampilan staf dengan tab terbatas). | `lib/main.dart` |
| C2 | P1 | Hapus pengganti peran prototipe ("Ibu Neni · Wali Kelas B") dan ganti `_isGuruRole` dengan peran dari profil asli. | `web_nav_bar.dart` sekitar 279-309 |
| C3 | P1 | Batasi tab per peran. Sekarang hanya Tambah Siswa yang dibatasi (`_canAddStudent`). Tab Pengguna, Pengaturan, dan Laporan perlu pembatasan. | `lib/features/web/**` |
| A4 | P1 | Nama pencatat web diambil dari profil pengguna, bukan 'Ibu Neni'/'Ibu Dewi'. | `web_shell.dart` sekitar 88 |
| A6 | P1 | Form pengaturan sekolah: nama, NPSN, tahun ajaran, alamat, setoran minimum, batas tarik guru. Saat ini hanya dua saklar yang bisa diubah. | `web_admin_comm_section.dart` sekitar 424 dan 437 |
| D-1 | P1 | UI ubah dan nonaktifkan siswa (setelah `updateStudent` dari Orang 1). | `web_students_section.dart` |
| D-2 | P1 | Ekspor atau cetak (PDF atau CSV) untuk buku tabungan dan laporan. Tombol laporan belum berfungsi nyata. | bagian laporan dan detail siswa |
| D-7 | P1 | Buat daftar periksa tiap layar sesuai Figma dan uji: dashboard, students, studentDetail (3 tab), parents, transactions, notes, announcements, reports, users, settings. | `WebSection` enum |
| E3 | P1 | Tambah konfigurasi Firebase Hosting di `firebase.json` (D4) dan dokumentasikan perintah deploy. | `firebase.json`, `web/` |
| E2 | P1 | Judul `<title>` dan `manifest.json` web masih `sipena_paud`, deskripsi masih "A new Flutter project." | `web/index.html`, `web/manifest.json` |
| D-5 | P2 | Ubah dan hapus pengumuman (perlu perubahan repositori dari Orang 1). | `web_admin_comm_section.dart` |
| E6 | P2 | Font Roboto gagal diambil dari gstatic di Chrome pemilik repo. Pertimbangkan membundel font. | `pubspec.yaml` |

### Jangan sentuh
`lib/repositories/*`, `firestore.rules`, `lib/features/mobile/**`, `lib/features/auth/**`, `android/**`.

## 6. Orang 3: Android, autentikasi, QA, dokumentasi

**Tujuan:** akun wali aman, aplikasi Android siap dirilis, repo punya dokumentasi dan CI.

**Ketergantungan:** D-3 (tandai dibaca) menunggu repositori dari Orang 1. Mulai dari B1, B2, E1.

### Tugas
| ID | P | Yang dikerjakan | Lokasi dan detail |
|---|---|---|---|
| B1 | P0 | Kolom "PIN" registrasi wali dipakai sebagai kata sandi Firebase dan sudah terisi `240815`. Hapus isian bawaan, ganti label menjadi kata sandi, wajibkan panjang minimal (D1). | `parent_register_screen.dart` baris 26-27 dan 57 |
| B2 | P0 | Dialog "Ganti PIN" tidak menyimpan apa pun tetapi menampilkan "berhasil diperbarui". Ganti dengan "Ganti kata sandi" lewat autentikasi ulang Firebase, atau hapus. Saklar notifikasi hanya `setState` lokal, simpan atau hapus. | `android_settings_screen.dart` sekitar 18-66 |
| E1 | P0 | Build rilis memakai kunci debug. Siapkan keystore rilis. Keystore dan kata sandinya jangan masuk repo. | `android/app/build.gradle.kts` baris 39 |
| B3 | P1 | Tambah lupa kata sandi (`sendPasswordResetEmail`) dan pertimbangkan verifikasi email. Saat ini tidak ada. | `lib/features/auth/**` |
| A4 | P1 | Nama pencatat di layar guru tertulis tetap 'Ibu Neni'. Ambil dari profil pengguna. | `guru_shell.dart` baris 133, 140, 331, 342, 575 |
| E2 | P1 | Nama aplikasi Android, deskripsi, dan ikon masih bawaan (`sipena_paud`). | `android/app/src/main/AndroidManifest.xml`, `pubspec.yaml` |
| E4 | P1 | README baru (hanya 43 baris, tanpa petunjuk Firebase, rules, atau tes), folder `docs/`, dan CI GitHub Actions yang menjalankan `flutter analyze` dan `flutter test`. | `README.md`, `.github/workflows/` |
| D-3 | P1 | UI tandai catatan dan notifikasi sudah dibaca (setelah `markNotesRead` dari Orang 1). | layar mobile |
| C4 | P2 | Jalur lama `activateParentAccount` (mode non-Firebase) memperbarui siswa tanpa `await` dan akan ditolak rules baru. Hapus atau pastikan hanya dipakai mode memori. | `parent_register_screen.dart` baris 114 |
| D-4 | P2 | Notifikasi sesuai D3 (dalam aplikasi dulu, push ditunda). | layar mobile |
| E5 | P2 | Tes untuk layar mobile dan alur registrasi. | `test/` |

### Jangan sentuh
`lib/repositories/*`, `firestore.rules`, `lib/features/web/**`.

## 7. Urutan pengerjaan

1. **Awal (P0 yang tidak saling menunggu):** Orang 1 mengerjakan B4 dan A1-A3. Orang 3 mengerjakan B1, B2, E1. Orang 2 mengerjakan C1. Pemilik repo menguji pengumuman setelah F5 (PR #4 sudah digabung), membuat dokumen `settings/school`, dan menguji registrasi wali dengan kode dari dialog Tambah Siswa.
2. **Setelah kontrak repositori Orang 1 digabung:** Orang 2 dan 3 menyambungkan UI (A4, A6, D-1, D-3).
3. **Sebelum dipakai sekolah:** B6, B8, E1, E3, lalu uji lengkap tiga peran (admin, guru, wali) di perangkat nyata.
4. **Setelah berjalan:** semua P2.

Tenggat: belum diketahui. Isi di sini: __________

## 8. Catatan kebenaran data

Rujukan baris dan kondisi di atas berasal dari pembacaan kode cabang `tambah-pengumuman` (status git diperbarui 28 Desember 2026 setelah PR #4 digabung ke `main`) (7.874 baris di 31 berkas Dart) dan laporan uji pemilik repo. Aplikasi tidak dijalankan oleh penyusun audit (tanpa Flutter dan Firebase). Nomor baris bisa bergeser setelah PR berikutnya, jadi cari berdasarkan nama fungsi bila baris tidak cocok.
