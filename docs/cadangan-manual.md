# Cadangan Manual Firestore (B9)

Paket Spark tidak menyediakan ekspor/cadangan terjadwal otomatis.
Lakukan cadangan manual berkala, misalnya tiap akhir bulan:

1. Buka Firebase Console proyek `sipena-paud`, menu Firestore Database.
2. Periksa koleksi `students`, `mutations`, `users`, `notes`,
   `announcements`, dan `settings`.
3. Ekspor laporan tabungan dari aplikasi (menu Laporan) sebagai PDF/CSV
   dan simpan bersama tanggal cadangan.
4. Simpan salinan `firestore.rules` dari repo ini; rules adalah bagian
   dari cadangan keamanan.
5. Catat tanggal cadangan dan siapa yang melakukannya.

Jika sekolah membutuhkan cadangan otomatis, proyek perlu naik ke Blaze
atau memakai layanan ekspor terjadwal berbayar.
