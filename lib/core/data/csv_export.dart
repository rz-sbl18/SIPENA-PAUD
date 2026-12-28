import '../../models/cash_mutation.dart';
import '../../models/student_book.dart';

/// Pemisah kolom: koma untuk berkas CSV, tab untuk tempel langsung ke
/// Excel atau Google Sheets (keduanya memecah kolom menurut tab).
const csvComma = ',';
const csvTab = '\t';

/// Pemisah yang dipakai Excel dengan pengaturan regional Indonesia.
const csvSemicolon = ';';

final _safeSignedNumber = RegExp(r'^[+-][0-9 ()\-.]*$');

/// Mengubah satu nilai menjadi sel tabel yang aman.
///
/// - Nilai yang diawali `=`, `@`, tab, atau karakter kembali ke awal baris
///   diberi awalan `'` agar tidak dibaca sebagai rumus oleh spreadsheet.
///   `+` atau `-` juga diberi awalan, kecuali nilainya hanya angka bertanda
///   atau nomor telepon (misalnya `+62 821-3340`).
/// - Nilai yang memuat pemisah, tanda kutip, atau baris baru dibungkus tanda
///   kutip, dan tanda kutip di dalamnya digandakan.
String csvCell(String value, {String delimiter = csvComma}) {
  var v = value;
  if (v.isNotEmpty) {
    final first = v[0];
    final looksLikeFormula = first == '=' ||
        first == '@' ||
        first == '\t' ||
        first == '\r' ||
        ((first == '+' || first == '-') && !_safeSignedNumber.hasMatch(v));
    if (looksLikeFormula) v = "'$v";
  }
  final needsQuote = v.contains(delimiter) ||
      v.contains('"') ||
      v.contains('\n') ||
      v.contains('\r');
  if (needsQuote) v = '"${v.replaceAll('"', '""')}"';
  return v;
}

String _row(List<String> cells, String delimiter) =>
    cells.map((c) => csvCell(c, delimiter: delimiter)).join(delimiter);

/// Jurnal mutasi kas. Urutan baris mengikuti [items].
///
/// Bila [excelHint] true, baris pertama berisi `sep=<pemisah>` agar Excel
/// memecah kolom menurut pemisah itu, apa pun pengaturan regional komputernya.
String buildMutationsTable(
  Iterable<CashMutation> items, {
  String delimiter = csvComma,
  bool excelHint = false,
}) {
  final lines = <String>[
    _row(
      const [
        'No Kuitansi',
        'Tanggal',
        'Jam',
        'No Buku',
        'Nama Siswa',
        'Kelompok',
        'Jenis',
        'Uraian',
        'Nominal',
        'Saldo Setelah',
        'Pencatat',
      ],
      delimiter,
    ),
    for (final m in items)
      _row(
        [
          m.receiptNo,
          m.dateLabel,
          m.timeLabel,
          m.studentBookNo,
          m.studentName,
          m.group,
          m.isCredit ? 'Setoran' : 'Penarikan',
          m.description,
          '${m.amount}',
          '${m.balanceAfter}',
          m.recorder,
        ],
        delimiter,
      ),
  ];
  if (excelHint) lines.insert(0, 'sep=$delimiter');
  return lines.join('\r\n');
}

/// Daftar buku tabungan siswa. Kode aktivasi, alamat, dan catatan kesehatan
/// sengaja tidak diikutkan.
String buildStudentsTable(
  Iterable<StudentBook> items, {
  String delimiter = csvComma,
  bool excelHint = false,
}) {
  final lines = <String>[
    _row(
      const [
        'No Buku',
        'NIS',
        'Nama',
        'Kelompok',
        'Wali',
        'Hubungan',
        'Telepon',
        'Saldo',
        'Total Setoran',
        'Total Penarikan',
        'Status Wali',
      ],
      delimiter,
    ),
    for (final s in items)
      _row(
        [
          s.bookNo,
          s.nis,
          s.name,
          s.group,
          s.guardianName,
          s.guardianRelation,
          s.phone,
          '${s.balance}',
          '${s.totalDeposits}',
          '${s.totalWithdrawals}',
          s.isParentActive ? 'Aktif' : 'Belum aktif',
        ],
        delimiter,
      ),
  ];
  if (excelHint) lines.insert(0, 'sep=$delimiter');
  return lines.join('\r\n');
}
