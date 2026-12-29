import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipena_paud/core/data/sipena_store.dart';
import 'package:sipena_paud/core/theme/sipena_theme.dart';
import 'package:sipena_paud/features/web/web_shell.dart';

void main() {
  testWidgets('staf dapat mengubah dan menghapus pengumuman di web (D-5)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final store = SipenaStore();
    final initialCount = store.announcements.length;

    await tester.pumpWidget(
      MaterialApp(
        theme: SipenaTheme.light(),
        home: WebShell(store: store, onLogoutToMobile: () {}),
      ),
    );

    await tester.ensureVisible(find.text('Pengumuman'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pengumuman'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ubah').first);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Judul Pengumuman'),
      'Jadwal Libur Semester Diperbarui',
    );
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();

    expect(store.announcements.first.title, 'Jadwal Libur Semester Diperbarui');
    expect(find.text('Pengumuman berhasil diperbarui.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hapus').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();

    expect(store.announcements.length, initialCount - 1);
    expect(find.text('Pengumuman berhasil dihapus.'), findsOneWidget);
  });
}
