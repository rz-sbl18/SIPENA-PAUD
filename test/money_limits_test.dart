import 'package:flutter_test/flutter_test.dart';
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
}
