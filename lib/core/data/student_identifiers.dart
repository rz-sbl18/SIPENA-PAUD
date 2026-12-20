import 'dart:math';

import '../../models/student_book.dart';

/// Huruf kelompok dari nama kelompok, mis. "Kelompok B" menjadi "B".
String groupLetter(String group) {
  final trimmed = group.trim();
  if (trimmed.isEmpty) {
    throw ArgumentError('Kelompok wajib dipilih.');
  }
  return trimmed.substring(trimmed.length - 1).toUpperCase();
}

/// Nomor buku berikutnya dengan format `YY-KNN`, mis. `26-A03`.
/// Nomor urut berjalan per tahun (lintas kelompok) sehingga tidak pernah
/// bentrok dengan nomor buku yang sudah terbit di tahun yang sama.
String nextBookNo({
  required Iterable<String> existing,
  required String group,
  required int year,
}) {
  final yy = (year % 100).toString().padLeft(2, '0');
  final pattern = RegExp('^$yy-[A-Z](\\d+)\$', caseSensitive: false);
  var maxSeq = 0;
  for (final bookNo in existing) {
    final match = pattern.firstMatch(bookNo.trim());
    if (match == null) continue;
    final seq = int.parse(match.group(1)!);
    if (seq > maxSeq) maxSeq = seq;
  }
  final seq = (maxSeq + 1).toString().padLeft(2, '0');
  return '$yy-${groupLetter(group)}$seq';
}

/// Huruf dan angka yang mudah dibedakan (tanpa I, L, O, 0, 1).
const _codeAlphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

/// Kode aktivasi sekolah acak berformat `TC-K7P4WX` (6 karakter, 31 pilihan
/// per karakter) agar tidak mudah ditebak lewat percobaan berulang.
String generateActivationCode([Random? random]) {
  final rng = random ?? Random.secure();
  final buffer = StringBuffer('TC-');
  for (var i = 0; i < 6; i++) {
    buffer.write(_codeAlphabet[rng.nextInt(_codeAlphabet.length)]);
  }
  return buffer.toString();
}

/// Memvalidasi isian formulir lalu membentuk buku siswa baru:
/// saldo dan total mutasi mulai dari 0, orang tua belum aktif.
StudentBook newStudentBook({
  required String bookNo,
  required String activationCode,
  required String nis,
  required String name,
  required String group,
  required String guardianName,
  required String guardianRelation,
  required String phone,
  required String birthInfo,
  required String address,
  required String healthNote,
}) {
  if (name.trim().isEmpty) {
    throw ArgumentError('Nama siswa wajib diisi.');
  }
  if (group.trim().isEmpty) {
    throw ArgumentError('Kelompok wajib dipilih.');
  }
  if (guardianName.trim().isEmpty) {
    throw ArgumentError('Nama wali murid wajib diisi.');
  }
  return StudentBook(
    bookNo: bookNo,
    nis: nis.trim(),
    name: name.trim(),
    group: group.trim(),
    guardianName: guardianName.trim(),
    guardianRelation: guardianRelation.trim(),
    phone: phone.trim(),
    birthInfo: birthInfo.trim(),
    address: address.trim(),
    healthNote: healthNote.trim(),
    activationCode: activationCode,
    isParentActive: false,
    balance: 0,
    totalDeposits: 0,
    totalWithdrawals: 0,
  );
}
