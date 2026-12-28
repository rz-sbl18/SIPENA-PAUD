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
  testWidgets(
      'admin melihat kode aktivasi dan keterangan setoran non-statis (T6, T7)',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final store = SipenaStore();
    await tester.pumpWidget(
      MaterialApp(
        theme: SipenaTheme.light(),
        home: WebShell(store: store, onLogoutToMobile: () {}),
      ),
    );

    await tester.tap(find.text('Data Orang Tua'));
    await tester.pumpAndSettle();
    expect(find.text('Kode TC-8841 Belum Aktif'), findsOneWidget);

    await tester.tap(find.text('Buka Buku').first);
    await tester.pumpAndSettle();
    expect(find.text('Total setoran tercatat'), findsOneWidget);
    expect(find.text('Total setoran semester ganjil'), findsNothing);
  });

  testWidgets(
      'guru tidak melihat kode aktivasi wali di Buku Siswa dan Data Orang Tua (T7)',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final store = _TeacherStore();
    await tester.pumpWidget(
      MaterialApp(
        theme: SipenaTheme.light(),
        home: WebShell(store: store, onLogoutToMobile: () {}),
      ),
    );

    await tester.tap(find.text('Buku Siswa'));
    await tester.pumpAndSettle();
    expect(find.textContaining('TC-8841'), findsNothing);
    expect(find.text('Belum Aktif'), findsOneWidget);

    await tester.tap(find.text('Data Orang Tua'));
    await tester.pumpAndSettle();
    expect(find.textContaining('TC-8841'), findsNothing);
    expect(find.text('Belum Aktif'), findsOneWidget);
  });
}
