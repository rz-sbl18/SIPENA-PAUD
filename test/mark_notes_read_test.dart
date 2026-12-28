import 'package:flutter_test/flutter_test.dart';
import 'package:sipena_paud/repositories/sipena_repository.dart';

void main() {
  test('staf hanya menandai catatan dari wali pada siswa itu', () async {
    final repo = InMemorySipenaRepository();
    await repo.markNotesRead(studentBookNo: '25-B04', readerIsParent: false);

    expect(
      repo.notes.where((n) => n.studentBookNo == '25-B04' && n.isUnread),
      isEmpty,
    );
    expect(
      repo.notes.where((n) => n.studentBookNo == '25-A02' && n.isUnread),
      isNotEmpty,
    );
  });

  test('wali tidak menandai catatannya sendiri', () async {
    final repo = InMemorySipenaRepository();
    await repo.markNotesRead(studentBookNo: '25-A02', readerIsParent: true);

    expect(
      repo.notes.where((n) => n.studentBookNo == '25-A02' && n.isUnread),
      isNotEmpty,
    );
  });
}
