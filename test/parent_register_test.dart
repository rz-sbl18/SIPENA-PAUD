import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipena_paud/core/data/sipena_store.dart';
import 'package:sipena_paud/core/theme/sipena_theme.dart';
import 'package:sipena_paud/features/auth/parent_register_screen.dart';

void main() {
  Widget buildRegisterApp(SipenaStore store) {
    return MaterialApp(
      theme: SipenaTheme.light(),
      home: ParentRegisterScreen(
        store: store,
        onActivatedHome: () {},
      ),
    );
  }

  group('ParentRegisterScreen (mode memori)', () {
    testWidgets('menolak konfirmasi kata sandi yang tidak cocok', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildRegisterApp(SipenaStore()));

      await tester.enterText(
        find.widgetWithText(TextField, 'Kata Sandi Baru'),
        'Sandi1234',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Ulangi Kata Sandi Baru'),
        'SandiBeda',
      );

      await tester.ensureVisible(find.text('Aktifkan Akun Wali Murid'));
      await tester.tap(find.text('Aktifkan Akun Wali Murid'));
      await tester.pumpAndSettle();

      expect(
        find.text('Konfirmasi kata sandi harus sama persis.'),
        findsOneWidget,
      );
    });

    testWidgets('menolak kata sandi kurang dari 8 karakter', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildRegisterApp(SipenaStore()));

      await tester.enterText(
        find.widgetWithText(TextField, 'Kata Sandi Baru'),
        '123456',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Ulangi Kata Sandi Baru'),
        '123456',
      );

      await tester.ensureVisible(find.text('Aktifkan Akun Wali Murid'));
      await tester.tap(find.text('Aktifkan Akun Wali Murid'));
      await tester.pumpAndSettle();

      expect(find.text('Kata sandi minimal 8 karakter.'), findsOneWidget);
    });

    testWidgets('mengaktifkan akun wali murid pada mode memori', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildRegisterApp(SipenaStore()));

      await tester.enterText(
        find.widgetWithText(TextField, 'Kata Sandi Baru'),
        'Sandi1234',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Ulangi Kata Sandi Baru'),
        'Sandi1234',
      );

      await tester.ensureVisible(find.text('Aktifkan Akun Wali Murid'));
      await tester.tap(find.text('Aktifkan Akun Wali Murid'));
      await tester.pumpAndSettle();

      expect(find.text('Akun Wali Murid Aktif'), findsOneWidget);
    });
  });
}
