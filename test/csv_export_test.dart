import 'package:flutter_test/flutter_test.dart';
import 'package:sipena_paud/core/data/csv_export.dart';
import 'package:sipena_paud/models/cash_mutation.dart';
import 'package:sipena_paud/models/student_book.dart';

CashMutation _mutation({String description = 'Setoran mingguan'}) {
  return CashMutation(
    receiptNo: 'KM-261228-ABCDEFGHIJ',
    studentBookNo: '26-A01',
    studentName: 'Anak A',
    group: 'Kelompok A',
    description: description,
    recorder: 'Ibu Neni',
    amount: 10000,
    isCredit: true,
    balanceAfter: 60000,
    // 01.14 UTC = 08.14 WIB, tidak bergantung zona waktu perangkat.
    createdAt: DateTime.utc(2026, 12, 28, 1, 14),
  );
}

StudentBook _student() {
  return const StudentBook(
    bookNo: '26-A01',
    nis: '1001',
    name: 'Anak A',
    group: 'Kelompok A',
    guardianName: 'Bpk. Wali',
    guardianRelation: 'Ayah',
    phone: '0821-3340-9172',
    birthInfo: 'Bogor, 1 Januari 2021',
    address: 'Jl. Rahasia No. 1',
    healthNote: 'Alergi kacang',
    activationCode: 'TC-RAHASIA',
    isParentActive: false,
    balance: 60000,
    totalDeposits: 70000,
    totalWithdrawals: 10000,
  );
}

void main() {
  group('csvCell', () {
    test('nilai biasa tidak berubah', () {
      expect(csvCell('Anak A'), 'Anak A');
      expect(csvCell(''), '');
    });

    test('koma, tanda kutip, dan baris baru dibungkus tanda kutip', () {
      expect(csvCell('a,b'), '"a,b"');
      expect(csvCell('dia "si" kecil'), '"dia ""si"" kecil"');
      expect(csvCell('baris1\nbaris2'), '"baris1\nbaris2"');
    });

    test('pemisah tab hanya membungkus nilai yang memuat tab', () {
      expect(csvCell('a,b', delimiter: csvTab), 'a,b');
      expect(csvCell("a\tb", delimiter: csvTab), "\"a\tb\"");
    });

    test('nilai yang menyerupai rumus diberi awalan apostrof', () {
      expect(csvCell('=1+1'), "'=1+1");
      expect(csvCell('@SUM(A1)'), "'@SUM(A1)");
      expect(csvCell('+cmd|calc'), "'+cmd|calc");
      expect(csvCell('-2+3x'), "'-2+3x");
    });

    test('nomor telepon dan angka bertanda tidak diubah', () {
      expect(csvCell('+62 821-3340-9172'), '+62 821-3340-9172');
      expect(csvCell('-5'), '-5');
    });
  });

  group('buildMutationsTable', () {
    test('header dan baris sesuai urutan kolom', () {
      final csv = buildMutationsTable([_mutation()]);
      final lines = csv.split('\r\n');
      expect(lines, hasLength(2));
      expect(
        lines[0],
        'No Kuitansi,Tanggal,Jam,No Buku,Nama Siswa,Kelompok,Jenis,Uraian,'
        'Nominal,Saldo Setelah,Pencatat',
      );
      expect(
        lines[1],
        'KM-261228-ABCDEFGHIJ,28 Des 2026,08.14 WIB,26-A01,Anak A,'
        'Kelompok A,Setoran,Setoran mingguan,10000,60000,Ibu Neni',
      );
    });

    test('uraian berkoma dibungkus tanda kutip', () {
      final csv = buildMutationsTable([_mutation(description: 'Beli, buku')]);
      expect(csv, contains('"Beli, buku"'));
    });

    test('pemisah tab dipakai di seluruh baris', () {
      final csv = buildMutationsTable([_mutation()], delimiter: csvTab);
      final cells = csv.split('\r\n')[1].split('\t');
      expect(cells, hasLength(11));
      expect(cells[6], 'Setoran');
    });

    test('daftar kosong hanya berisi header', () {
      final csv = buildMutationsTable(const []);
      expect(csv.split('\r\n'), hasLength(1));
    });
  });

  group('buildStudentsTable', () {
    test('tidak memuat kode aktivasi, alamat, dan catatan kesehatan', () {
      final csv = buildStudentsTable([_student()]);
      expect(csv, isNot(contains('TC-RAHASIA')));
      expect(csv, isNot(contains('Jl. Rahasia')));
      expect(csv, isNot(contains('Alergi')));
    });

    test('baris siswa berisi saldo dan status wali', () {
      final csv = buildStudentsTable([_student()]);
      expect(
        csv.split('\r\n')[1],
        '26-A01,1001,Anak A,Kelompok A,Bpk. Wali,Ayah,0821-3340-9172,'
        '60000,70000,10000,Belum aktif',
      );
    });
  });

  group('rapi di Excel', () {
    test('petunjuk sep= ditaruh di baris pertama dan pemisah titik koma', () {
      final csv = buildMutationsTable(
        [_mutation()],
        delimiter: csvSemicolon,
        excelHint: true,
      );
      final lines = csv.split('\r\n');
      expect(lines[0], 'sep=;');
      expect(lines[1].split(';'), hasLength(11));
      expect(lines[2].split(';'), hasLength(11));
    });

    test('uraian bertitik koma dibungkus tanda kutip saat pemisah titik koma',
        () {
      final csv = buildMutationsTable(
        [_mutation(description: 'Beli buku; pensil')],
        delimiter: csvSemicolon,
      );
      expect(csv, contains('"Beli buku; pensil"'));
    });

    test('tanpa petunjuk, baris pertama adalah judul kolom', () {
      final csv = buildStudentsTable([_student()]);
      expect(csv.startsWith('No Buku,'), isTrue);
      expect(csv.contains('sep='), isFalse);
    });

    test('petunjuk sep= juga ada pada tabel siswa', () {
      final csv = buildStudentsTable(
        [_student()],
        delimiter: csvSemicolon,
        excelHint: true,
      );
      expect(csv.startsWith('sep=;\r\nNo Buku;'), isTrue);
    });
  });
}
