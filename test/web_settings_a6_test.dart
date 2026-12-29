import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipena_paud/core/data/sipena_store.dart';
import 'package:sipena_paud/core/theme/sipena_theme.dart';
import 'package:sipena_paud/features/web/web_shell.dart';

void main() {
  Future<void> openSettings(WidgetTester tester, SipenaStore store) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: SipenaTheme.light(),
        home: WebShell(store: store, onLogoutToMobile: () {}),
      ),
    );

    await tester.ensureVisible(find.text('Pengaturan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pengaturan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pengaturan Sekolah'));
    await tester.pumpAndSettle();
  }

  testWidgets('admin dapat menyimpan seluruh form pengaturan sekolah (A6)', (
    tester,
  ) async {
    final store = SipenaStore();
    await openSettings(tester, store);

    await tester.enterText(
      find.widgetWithText(TextField, 'Nama Lembaga PAUD'),
      'PAUD Tunas Ceria Baru',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'NPSN'),
      '69984299',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Tahun Ajaran Aktif'),
      '2026/2027 (Semester Genap)',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Alamat Sekretariat'),
      'Jl. Cikutra Baru Raya No. 88, Bandung',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Setoran Minimal Harian (Rp)'),
      '10000',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Batas Penarikan oleh Guru (Rp)'),
      '75000',
    );

    await tester.tap(find.text('Simpan Pengaturan'));
    await tester.pumpAndSettle();

    expect(store.settings.schoolName, 'PAUD Tunas Ceria Baru');
    expect(store.settings.npsn, '69984299');
    expect(store.settings.academicYear, '2026/2027 (Semester Genap)');
    expect(store.settings.address, 'Jl. Cikutra Baru Raya No. 88, Bandung');
    expect(store.settings.minDeposit, 10000);
    expect(store.settings.teacherWithdrawalLimit, 75000);
    expect(find.text('Pengaturan sekolah berhasil disimpan.'), findsOneWidget);
  });

  testWidgets('form pengaturan menolak nominal setoran negatif (A6)', (
    tester,
  ) async {
    final store = SipenaStore();
    await openSettings(tester, store);

    await tester.enterText(
      find.widgetWithText(TextField, 'Setoran Minimal Harian (Rp)'),
      '-5000',
    );
    await tester.tap(find.text('Simpan Pengaturan'));
    await tester.pumpAndSettle();

    expect(
      find.text('Setoran minimal harus berupa angka 0 atau lebih.'),
      findsOneWidget,
    );
  });
}
