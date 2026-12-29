import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipena_paud/core/data/sipena_store.dart';
import 'package:sipena_paud/core/theme/sipena_theme.dart';
import 'package:sipena_paud/features/web/web_shell.dart';

class _TeacherStore extends SipenaStore {
  @override
  AppUser? get currentUserProfile => const AppUser(
        name: 'Ibu Neni Suryani, S.Pd.',
        roleLabel: 'Guru · Wali Kelas Kelompok B',
        role: UserRole.teacher,
        phone: '0812-7731-4056',
        statusLabel: 'Aktif',
        isPending: false,
      );
}

void main() {
  Future<void> openFirstStudentDetail(
    WidgetTester tester,
    SipenaStore store,
  ) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: SipenaTheme.light(),
        home: WebShell(store: store, onLogoutToMobile: () {}),
      ),
    );

    await tester.tap(find.text('Buku Siswa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka Buku').first);
    await tester.pumpAndSettle();
  }

  testWidgets('admin dapat mengubah data dan menonaktifkan siswa (D-1)', (
    tester,
  ) async {
    final store = SipenaStore();
    await openFirstStudentDetail(tester, store);

    await tester.tap(find.text('Ubah Data'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Nama Lengkap Siswa'),
      'Aisyah Putri Azzahra',
    );
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();

    expect(store.findStudent('25-B04').name, 'Aisyah Putri Azzahra');
    expect(find.text('Data siswa berhasil diperbarui.'), findsOneWidget);

    await tester.tap(find.text('Nonaktifkan'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Nonaktifkan'));
    await tester.pumpAndSettle();

    expect(store.findStudent('25-B04').isActive, isFalse);
    expect(find.text('Aktifkan Kembali'), findsOneWidget);
  });

  testWidgets('guru tidak melihat tombol Ubah Data atau Nonaktifkan (D-1)', (
    tester,
  ) async {
    final store = _TeacherStore();
    await openFirstStudentDetail(tester, store);

    expect(find.text('Ubah Data'), findsNothing);
    expect(find.text('Nonaktifkan'), findsNothing);
  });
}
