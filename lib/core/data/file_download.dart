// Memilih implementasi unduh berkas sesuai platform. Di web berkas diunduh
// lewat browser; di platform lain fungsi mengembalikan false (belum didukung).
export 'file_download_stub.dart'
    if (dart.library.js_interop) 'file_download_web.dart';
