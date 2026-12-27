import 'dart:math';

const _receiptAlphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

/// Nomor kuitansi unik (A3), mis. `KM-261228-K7QX2M9P4D`.
///
/// Bagian tengah adalah tanggal, bagian akhir 10 karakter dari gabungan
/// mikrodetik dan acak aman, sehingga dua transaksi pada milidetik yang
/// sama praktis tidak bertabrakan. Rules melarang update `mutations`,
/// jadi tabrakan berarti transaksi gagal; nomor lama berbasis
/// `millisecondsSinceEpoch % 100000` hanya punya 100.000 kemungkinan.
String generateReceiptNo(String prefix, {DateTime? now, Random? random}) {
  final at = now ?? DateTime.now();
  final rng = random ?? Random.secure();
  final date =
      '${(at.year % 100).toString().padLeft(2, '0')}'
      '${at.month.toString().padLeft(2, '0')}'
      '${at.day.toString().padLeft(2, '0')}';
  final micros = at.microsecondsSinceEpoch.toRadixString(32).toUpperCase();
  final tail = StringBuffer(
    micros.padLeft(6, '0').substring(micros.length > 6 ? micros.length - 6 : 0),
  );
  while (tail.length < 10) {
    tail.write(_receiptAlphabet[rng.nextInt(_receiptAlphabet.length)]);
  }
  return '$prefix-$date-$tail';
}
