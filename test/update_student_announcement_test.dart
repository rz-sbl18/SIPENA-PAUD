import 'package:flutter_test/flutter_test.dart';
import 'package:sipena_paud/repositories/sipena_repository.dart';

void main() {
  test('updateStudent mengubah profil tanpa menyentuh saldo (D-1)', () async {
    final repo = InMemorySipenaRepository();
    final before = repo.students.first;
    final updated = await repo.updateStudent(
      bookNo: before.bookNo,
      name: 'Nama Baru',
      phone: '0800-0000',
    );
    expect(updated.name, 'Nama Baru');
    expect(updated.phone, '0800-0000');
    expect(updated.balance, before.balance);
    expect(updated.activationCode, before.activationCode);
    expect(repo.findStudent(before.bookNo).name, 'Nama Baru');
  });

  test('updateStudent bisa menonaktifkan siswa', () async {
    final repo = InMemorySipenaRepository();
    final bookNo = repo.students.first.bookNo;
    final updated = await repo.updateStudent(bookNo: bookNo, isActive: false);
    expect(updated.isActive, isFalse);
    expect(repo.findStudent(bookNo).isActive, isFalse);
  });

  test('updateStudent siswa tidak ditemukan melempar ArgumentError', () async {
    final repo = InMemorySipenaRepository();
    expect(
      () => repo.updateStudent(bookNo: 'tidak-ada', name: 'X'),
      throwsArgumentError,
    );
  });

  test('update dan delete pengumuman (D-5)', () async {
    final repo = InMemorySipenaRepository();
    final id = repo.announcements.first.id;
    expect(id, isNotEmpty);
    final updated = await repo.updateAnnouncement(id: id, title: 'Judul Baru');
    expect(updated.title, 'Judul Baru');
    await repo.deleteAnnouncement(id);
    expect(repo.announcements.where((a) => a.id == id), isEmpty);
  });

  test('siswa nonaktif tidak bisa setor maupun tarik', () async {
    final repo = InMemorySipenaRepository();
    await repo.updateStudent(bookNo: '25-B04', isActive: false);

    await expectLater(
      repo.recordDeposit(
          bookNo: '25-B04', amount: 1000, description: '', recorder: 'Uji'),
      throwsArgumentError,
    );
    await expectLater(
      repo.recordWithdrawal(
          bookNo: '25-B04', amount: 1000, description: '', recorder: 'Uji'),
      throwsArgumentError,
    );
  });
}
