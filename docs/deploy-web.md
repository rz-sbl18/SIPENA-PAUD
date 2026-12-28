# Menayangkan versi web (Firebase Hosting)

Keputusan D4: web SIPENA PAUD ditayangkan lewat Firebase Hosting di proyek `sipena-paud`, satu proyek dengan Auth dan Firestore. Konfigurasinya ada di bagian `hosting` pada `firebase.json` (folder `build/web`).

Deploy dijalankan dari komputer pengelola repo. Sandbox pengembangan tidak punya akses ke akun Firebase.

## Sebelum deploy pertama

1. Pasang Firebase CLI dan masuk: `firebase login`.
2. Di konsol Firebase, buka Build, lalu Hosting, lalu mulai (sekali saja). Proyek `sipena-paud` sudah terdaftar di `.firebaserc`.
3. **Pastikan tes rules lulus** (`npm test` di folder `firestore-tests`). Setelah ditayangkan, aplikasi bisa dibuka siapa saja, dan yang melindungi data hanya aturan Firestore.
4. Pastikan kata sandi akun uji sudah diganti dan admin sungguhan sudah dibuat (tugas B8).

## Deploy

```powershell
flutter build web --release
firebase deploy --only hosting
```

Alamat bawaan biasanya `https://sipena-paud.web.app`. Alamat pastinya tertulis di keluaran perintah deploy.

## Sesudah deploy

- Buka alamat itu, masuk dengan akun admin, dan jalankan daftar periksa `docs/qa-web.md`.
- Bila memakai domain sendiri, tambahkan domain itu di Authentication, Settings, Authorized domains.
- Batasi API key web di Google Cloud Console (HTTP referrers) ke alamat Hosting. Ini bagian tugas B5 dan B7.
- Muat ulang paksa (Ctrl+F5) setelah deploy bila browser masih menampilkan versi lama. `index.html`, `flutter_bootstrap.js`, dan `flutter_service_worker.js` diberi `Cache-Control: no-cache` agar versi baru cepat dipakai.

## Kembali ke versi sebelumnya

Di konsol Firebase, Hosting, riwayat rilis, pilih rilis sebelumnya, lalu Rollback.
