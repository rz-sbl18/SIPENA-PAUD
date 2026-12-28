# Daftar periksa uji layar Android & Autentikasi (E4)

Cara pakai: jalankan `flutter run` pada perangkat/emulator Android, masuk dengan akun sesuai kolom Peran, ikuti langkah, lalu isi kolom Hasil dengan LULUS atau GAGAL beserta catatan. Semua baris dimulai dengan status BELUM DIUJI.

Peran yang diuji: **G** = guru, **W** = wali murid, **Semua** = sebelum login / semua peran.

## 1. Identitas Aplikasi & Release Signing

| # | Langkah | Yang diharapkan | Peran | Hasil |
|---|---|---|---|---|
| 1.1 | Periksa nama aplikasi di launcher Android | Label aplikasi tampil sebagai `SIPENA PAUD` | Semua | BELUM DIUJI |
| 1.2 | Periksa ikon launcher & adaptive icon | Ikon menggunakan aset dari `assets/icon/app_icon.png` dengan latar `#143E32` | Semua | BELUM DIUJI |
| 1.3 | Build rilis lokal (`flutter build apk --release`) | Build memakai konfigurasi `android/key.properties` bila tersedia, atau fallback aman ke debug bila belum ada | Semua | BELUM DIUJI |

## 2. Autentikasi & Registrasi Wali Murid

| # | Langkah | Yang diharapkan | Peran | Hasil |
|---|---|---|---|---|
| 2.1 | Tekan `Masuk dengan Email` saat email/kata sandi kosong | Muncul pesan `Email dan kata sandi wajib diisi.` | Semua | BELUM DIUJI |
| 2.2 | Login dengan email/kata sandi salah (mode Firebase) | Pesan error tampil di layar Login (tidak hilang oleh layar loading) | Semua | BELUM DIUJI |
| 2.3 | Tekan `Lupa kata sandi?` setelah mengisi email | Dialog `Lupa Kata Sandi` terbuka dengan email awal terisi | Semua | BELUM DIUJI |
| 2.4 | Kirim tautan reset pada mode Firebase (email valid / tidak terdaftar) | Muncul pesan netral `Jika email terdaftar, tautan reset kata sandi telah dikirim. Periksa kotak masuk atau folder spam.` | Semua | BELUM DIUJI |
| 2.5 | Buka `Registrasi Akun Wali Murid` | Kolom `Email Wali Murid` tampil pada mode Firebase; kata sandi wajib minimal 8 karakter | W | BELUM DIUJI |
| 2.6 | Aktifkan akun wali pada mode memori | Hanya jalur memori (`!isFirebaseBacked`) yang memanggil aktivasi lokal hingga muncul `Akun Wali Murid Aktif` | W | BELUM DIUJI |

## 3. Mobile Guru (`GuruShell`)

| # | Langkah | Yang diharapkan | Peran | Hasil |
|---|---|---|---|---|
| 3.1 | Masuk sebagai guru di layar sempit (`< 900 px`) | `GuruShell` terbuka, judul AppBar menampilkan nama profil pengguna (fallback `Guru` jika kosong) | G | BELUM DIUJI |
| 3.2 | Catat setoran / penarikan kas | Mutasi tersimpan dengan `recorder` sesuai nama profil guru, tanggal WIB, dan nomor kuitansi unik | G | BELUM DIUJI |
| 3.3 | Buka tab Profil (`Identitas Pengajar`) | Nama pengajar tampil sesuai profil akun yang masuk | G | BELUM DIUJI |

## 4. Mobile Wali Murid (`ParentShell`)

| # | Langkah | Yang diharapkan | Peran | Hasil |
|---|---|---|---|---|
| 4.1 | Masuk sebagai wali murid di layar HP | `ParentShell` terbuka, `Saldo Buku Tabungan` tampil tanpa *overflow* | W | BELUM DIUJI |
| 4.2 | Berpindah antar-tab di `ParentShell` | Semua tab dapat dibuka lancar tanpa error layout | W | BELUM DIUJI |

## 5. Catatan & Isu Terbuka

- Akun `admin` pada layar sempit (`< 900 px`) masih diarahkan ke `WebShell` sehingga mengalami *overflow* sekitar `231 px`.
- Nama statis `'Ibu Neni'` masih tersisa di area Web (`lib/features/web/web_shell.dart` dan `lib/features/web/widgets/web_nav_bar.dart`).
- Subjudul/kontak statis pada tab profil di `lib/features/mobile/guru_shell.dart` masih menggunakan teks contoh.
- Tugas **D-3** (UI tandai catatan dan notifikasi sudah dibaca) masih menunggu metode `markNotesRead` dari backend (Orang 1).
