import 'package:flutter_test/flutter_test.dart';
import 'package:sipena_paud/models/user_role.dart';
import 'package:sipena_paud/repositories/sipena_repository.dart';

void main() {
  test('setoran di bawah minimum ditolak (A6)', () async {
    final repo = InMemorySipenaRepository();
    final bookNo = repo.students.first.bookNo;
    expect(
      () => repo.recordDeposit(
        bookNo: bookNo,
        amount: 1000,
        description: 'Setoran kecil',
        recorder: 'Ibu Dewi',
      ),
      throwsArgumentError,
    );
  });

  test('penarikan oleh guru maksimal Rp 50.000 dan 1x per 7 hari per siswa', () async {
    final repo = InMemorySipenaRepository();
    final bookNo = repo.students.first.bookNo;
    await repo.recordDeposit(
      bookNo: bookNo,
      amount: 100000,
      description: 'Topup saldo uji',
      recorder: 'Ibu Dewi',
    );

    // Lebih dari Rp 50.000 oleh guru ditolak.
    expect(
      () => repo.recordWithdrawal(
        bookNo: bookNo,
        amount: 60000,
        description: 'Melebihi batas guru',
        recorder: 'Ibu Neni',
        actorRole: UserRole.teacher,
      ),
      throwsArgumentError,
    );

    // Penarikan pertama <= Rp 50.000 oleh guru berhasil.
    await repo.recordWithdrawal(
      bookNo: bookNo,
      amount: 30000,
      description: 'Keperluan alat tulis',
      recorder: 'Ibu Neni',
      actorRole: UserRole.teacher,
    );

    // Penarikan kedua dalam 7 hari oleh guru untuk siswa yang sama ditolak.
    expect(
      () => repo.recordWithdrawal(
        bookNo: bookNo,
        amount: 10000,
        description: 'Tarik kedua dalam 7 hari',
        recorder: 'Ibu Neni',
        actorRole: UserRole.teacher,
      ),
      throwsArgumentError,
    );
  });

  test('tanpa syarat saldo minimal: saldo boleh ditarik sampai Rp 0 tapi tidak boleh minus', () async {
    final repo = InMemorySipenaRepository();
    final student = repo.students.first;

    // Tarik seluruh saldo (tidak ditahan minimal Rp 50.000).
    await repo.recordWithdrawal(
      bookNo: student.bookNo,
      amount: student.balance,
      description: 'Kebutuhan mendesak keluarga',
      recorder: 'Ibu Dewi',
      actorRole: UserRole.admin,
    );
    expect(repo.findStudent(student.bookNo).balance, 0);

    // Saldo tidak boleh minus.
    expect(
      () => repo.recordWithdrawal(
        bookNo: student.bookNo,
        amount: 5000,
        description: 'Melebihi saldo',
        recorder: 'Ibu Dewi',
        actorRole: UserRole.admin,
      ),
      throwsArgumentError,
    );
  });

  test('darurat lewat admin boleh melewati kedua batas tapi wajib mengisi alasan', () async {
    final repo = InMemorySipenaRepository();
    final bookNo = repo.students.first.bookNo;
    await repo.recordDeposit(
      bookNo: bookNo,
      amount: 150000,
      description: 'Topup saldo uji',
      recorder: 'Ibu Dewi',
    );

    // Admin melewati Rp 50.000 tanpa alasan ditolak.
    expect(
      () => repo.recordWithdrawal(
        bookNo: bookNo,
        amount: 75000,
        description: '   ',
        recorder: 'Ibu Dewi',
        actorRole: UserRole.admin,
      ),
      throwsArgumentError,
    );

    // Admin melewati Rp 50.000 dengan alasan berhasil.
    await repo.recordWithdrawal(
      bookNo: bookNo,
      amount: 75000,
      description: 'Darurat biaya berobat anak',
      recorder: 'Ibu Dewi',
      actorRole: UserRole.admin,
    );

    // Admin menarik lagi di hari yang sama (lewat batas 7 hari) tanpa alasan ditolak.
    expect(
      () => repo.recordWithdrawal(
        bookNo: bookNo,
        amount: 20000,
        description: '',
        recorder: 'Ibu Dewi',
        actorRole: UserRole.admin,
      ),
      throwsArgumentError,
    );

    // Admin menarik lagi dengan alasan berhasil.
    final second = await repo.recordWithdrawal(
      bookNo: bookNo,
      amount: 20000,
      description: 'Darurat lanjutan obat',
      recorder: 'Ibu Dewi',
      actorRole: UserRole.admin,
    );
    expect(second.amount, 20000);
  });
}
