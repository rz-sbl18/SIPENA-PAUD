# Daftar periksa uji layar web (D-7)

Cara pakai: jalankan `flutter run -d chrome`, masuk dengan akun sesuai kolom Peran, ikuti langkah, lalu isi kolom Hasil dengan LULUS atau GAGAL beserta catatan. Semua baris dimulai dengan status BELUM DIUJI.

Peran yang diuji: **A** = admin, **G** = guru. Wali murid dipakai di Android, bukan di web.

## 0. Masuk dan peran (setelah PR #10 digabung)

| # | Langkah | Yang diharapkan | Peran | Hasil |
|---|---|---|---|---|
| 0.1 | Masuk sebagai admin | Meja kerja web terbuka, menu kanan atas menampilkan nama dan peran akun | A | BELUM DIUJI |
| 0.2 | Masuk sebagai guru di jendela lebar | Meja kerja web terbuka, menu Pengaturan tidak ada | G | BELUM DIUJI |
| 0.3 | Masuk sebagai guru di jendela sempit (di bawah 900 px) | Tampilan guru mobile terbuka | G | BELUM DIUJI |
| 0.4 | Masuk sebagai admin di jendela sempit | Meja kerja web tetap terbuka | A | BELUM DIUJI |
| 0.5 | Klik menu kanan atas | Hanya ada nama akun dan Keluar, tidak ada pilihan ganti peran | A, G | BELUM DIUJI |
| 0.6 | Muat ulang (F5) | Tetap masuk dengan peran yang sama | A, G | BELUM DIUJI |

## 1. Ringkasan Kas (dashboard)

| # | Langkah | Yang diharapkan | Peran | Hasil |
|---|---|---|---|---|
| 1.1 | Buka tab | Saldo kas, jumlah buku, dan mutasi terbaru tampil sesuai data | A, G | BELUM DIUJI |
| 1.2 | Klik Catat Setoran, isi nominal valid | Muncul "Setoran tercatat", saldo naik, mutasi baru di daftar | A, G | BELUM DIUJI |
| 1.3 | Klik Catat Penarikan di atas saldo | Pesan ditolak, saldo tidak berubah | A, G | BELUM DIUJI |
| 1.4 | Cek nama pencatat pada mutasi baru | Nama akun yang masuk, bukan nama tetap | A, G | BELUM DIUJI |

## 2. Buku Siswa dan Detail Siswa (3 tab)

| # | Langkah | Yang diharapkan | Peran | Hasil |
|---|---|---|---|---|
| 2.1 | Ketik di kolom cari | Daftar tersaring menurut nama atau nomor buku | A, G | BELUM DIUJI |
| 2.2 | Klik Tambah Siswa | Tombol hanya ada untuk admin. Dialog hasil menampilkan nomor buku dan kode aktivasi | A (G tidak boleh melihat) | BELUM DIUJI |
| 2.3 | Buka satu siswa, tab Lembar Mutasi | Mutasi siswa itu saja, terbaru di atas, tanggal benar | A, G | BELUM DIUJI |
| 2.4 | Tab Data Induk Siswa | Data siswa dan wali lengkap | A, G | BELUM DIUJI |
| 2.5 | Tab Buku Penghubung | Catatan milik siswa itu saja | A, G | BELUM DIUJI |
| 2.6 | F5 di halaman detail | Kembali ke dashboard tanpa error (halaman detail tidak bertahan, itu wajar) | A, G | BELUM DIUJI |

## 3. Data Orang Tua

| # | Langkah | Yang diharapkan | Peran | Hasil |
|---|---|---|---|---|
| 3.1 | Buka tab | Daftar wali, jumlah "Terhubung" sesuai | A, G | BELUM DIUJI |
| 3.2 | Siswa baru yang wali belum mendaftar | Lencana menampilkan kode aktivasi dan "Belum Aktif" | A, G | BELUM DIUJI |
| 3.3 | Setelah wali mendaftar di Android | Lencana berubah menjadi "Aktif · Android" | A | BELUM DIUJI |
| 3.4 | Klik Buka Buku | Detail siswa terbuka di tab Data Induk | A, G | BELUM DIUJI |

## 4. Jurnal Kas

| # | Langkah | Yang diharapkan | Peran | Hasil |
|---|---|---|---|---|
| 4.1 | Buka tab | Semua mutasi, terbaru di atas | A, G | BELUM DIUJI |
| 4.2 | Catat setoran dan penarikan dari tab ini | Sama seperti 1.2 dan 1.3 | A, G | BELUM DIUJI |
| 4.3 | Cek label tanggal mutasi lama | Tanggal sesuai saat dicatat, bukan "Hari ini" | A, G | BELUM DIUJI |

## 5. Buku Penghubung

| # | Langkah | Yang diharapkan | Peran | Hasil |
|---|---|---|---|---|
| 5.1 | Buka tab | Daftar catatan, lencana belum dibaca benar | A, G | BELUM DIUJI |
| 5.2 | Kirim balasan | Balasan masuk ke siswa yang dimaksud, bukan siswa lain | A, G | BELUM DIUJI |
| 5.3 | Cek pengirim balasan | Nama akun yang masuk | A, G | BELUM DIUJI |

## 6. Pengumuman

| # | Langkah | Yang diharapkan | Peran | Hasil |
|---|---|---|---|---|
| 6.1 | Klik Tulis Pengumuman, isi judul dan isi | Muncul "Pengumuman diterbitkan", item baru di paling atas | A, G | BELUM DIUJI |
| 6.2 | Kirim dengan judul kosong | Pesan kesalahan, tidak tersimpan | A, G | BELUM DIUJI |
| 6.3 | F5 | Pengumuman tetap ada | A, G | BELUM DIUJI |
| 6.4 | Cek penulis | Nama akun yang masuk | A, G | BELUM DIUJI |

## 7. Laporan

| # | Langkah | Yang diharapkan | Peran | Hasil |
|---|---|---|---|---|
| 7.1 | Buka tab | Angka sesuai data nyata (lihat temuan T1, saat ini sebagian angka karangan) | A, G | BELUM DIUJI |

## 8. Akun Pengguna dan Pengaturan Sekolah (hanya admin)

| # | Langkah | Yang diharapkan | Peran | Hasil |
|---|---|---|---|---|
| 8.1 | Menu Pengaturan terlihat | Hanya untuk admin | A | BELUM DIUJI |
| 8.2 | Daftar akun | Semua akun tampil dengan peran dan status | A | BELUM DIUJI |
| 8.3 | Tambah Akun Guru | Dokumen akun tersimpan (guru belum bisa masuk, lihat B6) | A | BELUM DIUJI |
| 8.4 | Ubah dua saklar kebijakan, F5 | Nilai tetap setelah dimuat ulang | A | BELUM DIUJI |
| 8.5 | Guru mencoba membuka bagian ini | Tidak bisa, tombolnya tidak ada | G | BELUM DIUJI |

## Temuan kode yang sudah dibaca (perlu diperbaiki, bukan hanya diuji)

| ID | Temuan | Lokasi |
|---|---|---|
| T1 | Laporan memuat teks tetap: "91,6% Dibaca", "22 dari 24 akun wali", "Bukti KM & KK Desember 2026", dan kartu per peran ("1 Akun · 100% Aktif", "2 Akun", "1 Menunggu") | `lib/features/web/widgets/web_finance_section.dart` sekitar baris 72-135 |
| T2 | Balasan Buku Penghubung selalu dikirim ke siswa pertama di daftar, dan petunjuk kolom bertuliskan nama tetap "Aisyah Putri" | `lib/features/web/widgets/web_admin_comm_section.dart` sekitar baris 64 dan 75 |
| T3 | Halaman Pengaturan hanya menampilkan nama sekolah, NPSN, tahun ajaran, alamat, setoran minimal, dan batas tarik. Hanya dua saklar yang bisa diubah | `web_admin_comm_section.dart` bagian `_buildSettings` |
| T4 | Dialog Tambah Akun Guru menyebut "PIN awal 6 angka", padahal akun memakai kata sandi (keputusan D1) | `lib/features/web/web_shell.dart` dialog `_openAddTeacherDialog` |
| T5 | Tidak ada tombol cetak atau ekspor di layar web (pencarian "Cetak", "Ekspor", "Unduh" kosong) | `lib/features/web/**` |
| T6 | Keterangan "Total setoran semester ganjil" di detail siswa bersifat tetap | `web_students_section.dart` sekitar baris 485-495 |
| T7 | Kode aktivasi tampil di Data Orang Tua untuk peran apa pun yang membuka tab itu, termasuk guru | `web_students_section.dart` `_buildParents` |
