import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipena_paud/core/data/sipena_store.dart';
import 'package:sipena_paud/main.dart';

void main() {
  group('SipenaStore & formatRupiah', () {
    test('formatRupiah formats Indonesian currency cleanly', () {
      expect(formatRupiah(0), 'Rp 0');
      expect(formatRupiah(50000), 'Rp 50.000');
      expect(formatRupiah(1250000), 'Rp 1.250.000');
      expect(formatRupiah(20000, signed: true, isCredit: true), '+Rp 20.000');
      expect(formatRupiah(10000, signed: true, isCredit: false), '-Rp 10.000');
    });

    test('deposit updates balance and withdrawal validates balance', () async {
      final store = SipenaStore();
      final before = store.findStudent('25-B04').balance;
      await store.recordDeposit(
        bookNo: '25-B04',
        amount: 20000,
        description: 'Setoran mingguan',
        recorder: 'Ibu Neni',
      );
      expect(store.findStudent('25-B04').balance, before + 20000);

      await expectLater(
        store.recordWithdrawal(
          bookNo: '25-B04',
          amount: 500000,
          description: 'Melebihi saldo',
          recorder: 'Ibu Dewi',
        ),
        throwsArgumentError,
      );
    });

    test('parent activation and teacher provisioning work cleanly', () async {
      final store = SipenaStore();
      expect(store.findStudent('25-A09').isParentActive, isFalse);

      store.activateParentAccount(
        bookNo: '25-A09',
        activationCode: 'TC-8841',
        phone: '0813-2209-4418',
        pin: '112233',
      );
      expect(store.findStudent('25-A09').isParentActive, isTrue);

      final userCountBefore = store.users.length;
      await store.addTeacherAccount(
        name: 'Ibu Sinta Maharani, S.Pd.',
        groupName: 'Kelompok A',
        phone: '0821-3340-9172',
        email: 'guru@contoh.com',
      );
      expect(store.users.length, userCountBefore + 1);
    });
  });

  group('Multiplatform UI smoke tests', () {
    testWidgets('compact viewport renders login and parent registration flow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(SipenaApp(store: SipenaStore()));
      expect(find.text('Buku Tabungan & Penghubung Siswa'), findsOneWidget);

      await tester.tap(find.text('Registrasi Akun Wali Murid'));
      await tester.pumpAndSettle();
      expect(find.text('Registrasi Wali Murid'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Kata Sandi Baru'),
        'Sandi1234',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Ulangi Kata Sandi Baru'),
        'Sandi1234',
      );

      await tester.ensureVisible(
        find.text('Aktifkan Akun Wali Murid'),
      );
      await tester.tap(find.text('Aktifkan Akun Wali Murid'));
      await tester.pumpAndSettle();
      expect(find.text('Akun Wali Murid Aktif'), findsOneWidget);
    });

    testWidgets('compact viewport enters ParentShell and shows balance', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(SipenaApp(store: SipenaStore()));
      await tester.tap(find.text('Masuk sebagai Wali Murid (Siti Aminah)'));
      await tester.pumpAndSettle();

      expect(find.text('Saldo Buku Tabungan'), findsOneWidget);
      expect(find.text('Rp 50.000'), findsOneWidget);
    });

    testWidgets('wide viewport renders WebShell top index nav and Data Orang Tua', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(SipenaApp(store: SipenaStore()));
      expect(find.text('Buku Kas Tabungan Siswa'), findsOneWidget);

      await tester.tap(find.text('Data Orang Tua'));
      await tester.pumpAndSettle();
      expect(
        find.text('Direktori Data Orang Tua & Wali Murid'),
        findsOneWidget,
      );
    });
  });
}
