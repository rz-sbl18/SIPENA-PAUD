import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipena_paud/core/data/sipena_store.dart';
import 'package:sipena_paud/core/theme/sipena_theme.dart';
import 'package:sipena_paud/features/auth/login_screen.dart';

void main() {
  Widget buildLoginApp(SipenaStore store) {
    return MaterialApp(
      theme: SipenaTheme.light(),
      home: LoginScreen(
        store: store,
        onEnterParent: () {},
        onEnterGuru: () {},
      ),
    );
  }

  group('LoginScreen & Lupa Kata Sandi (mode memori)', () {
    testWidgets('menampilkan pesan wajib diisi saat email dan sandi kosong', (
      tester,
    ) async {
      await tester.pumpWidget(buildLoginApp(SipenaStore()));

      await tester.tap(find.text('Masuk dengan Email'));
      await tester.pumpAndSettle();

      expect(find.text('Email dan kata sandi wajib diisi.'), findsOneWidget);
    });

    testWidgets(
      'tombol Lupa kata sandi membuka dialog dengan email awal dan pesan mode memori',
      (tester) async {
        await tester.pumpWidget(buildLoginApp(SipenaStore()));

        await tester.enterText(
          find.widgetWithText(TextField, 'contoh: wali@paudtunasceria.id'),
          'wali@paud.sch.id',
        );

        await tester.tap(find.text('Lupa kata sandi?'));
        await tester.pumpAndSettle();

        expect(find.text('Lupa Kata Sandi'), findsOneWidget);
        expect(find.text('wali@paud.sch.id'), findsWidgets);

        await tester.tap(find.text('Kirim Tautan'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Fitur reset kata sandi hanya tersedia saat terhubung ke Firebase.',
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Tutup'));
        await tester.pumpAndSettle();
        expect(find.text('Lupa Kata Sandi'), findsNothing);
      },
    );
  });
}
