import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sipena_paud/core/data/sipena_store.dart';
import 'package:sipena_paud/core/data/student_identifiers.dart';

void main() {
  group('pembuat nomor buku dan kode aktivasi', () {
    test('nomor urut berlanjut per tahun lintas kelompok', () {
      expect(
        nextBookNo(
          existing: ['26-A01', '26-B02', '25-B11'],
          group: 'Kelompok A',
          year: 2026,
        ),
        '26-A03',
      );
    });

    test('tahun baru mulai dari 01', () {
      expect(
        nextBookNo(existing: ['25-B11'], group: 'Kelompok B', year: 2026),
        '26-B01',
      );
    });

    test('kode aktivasi berformat TC- dan 6 karakter tanpa huruf mirip', () {
      expect(generateActivationCode(Random(1)), matches(RegExp(r'^TC-[A-HJKMNP-Z2-9]{6}$')));
    });
  });

  group('SipenaStore.addStudent', () {
    Future<StudentBook> addBudi(SipenaStore store) {
      return store.addStudent(
        nis: 'PAUD-2026-001',
        name: ' Budi Santoso ',
        group: 'Kelompok A',
        guardianName: 'Bapak Santoso',
        guardianRelation: 'Ayah Kandung',
        phone: '0812-0000-1111',
        birthInfo: 'Bandung, 2 Mei 2021',
        address: 'Jl. Contoh No. 1',
        healthNote: '',
      );
    }

    test('menerbitkan buku dengan saldo 0 dan orang tua belum aktif', () async {
      final store = SipenaStore();
      final before = store.students.length;
      final created = await addBudi(store);

      final yy = (DateTime.now().year % 100).toString().padLeft(2, '0');
      expect(created.bookNo, startsWith('$yy-A'));
      expect(created.name, 'Budi Santoso');
      expect(created.balance, 0);
      expect(created.totalDeposits, 0);
      expect(created.totalWithdrawals, 0);
      expect(created.isParentActive, isFalse);
      expect(created.activationCode, matches(RegExp(r'^TC-[A-HJKMNP-Z2-9]{6}$')));
      expect(store.students.length, before + 1);
      expect(store.findStudent(created.bookNo).name, 'Budi Santoso');
    });

    test('dua siswa mendapat nomor buku berbeda', () async {
      final store = SipenaStore();
      final first = await addBudi(store);
      final second = await addBudi(store);
      expect(second.bookNo, isNot(first.bookNo));
    });

    test('menolak nama atau wali kosong', () async {
      final store = SipenaStore();
      await expectLater(
        store.addStudent(
          nis: '',
          name: '  ',
          group: 'Kelompok A',
          guardianName: 'Wali',
          guardianRelation: 'Wali',
          phone: '',
          birthInfo: '',
          address: '',
          healthNote: '',
        ),
        throwsArgumentError,
      );
      await expectLater(
        store.addStudent(
          nis: '',
          name: 'Siswa',
          group: 'Kelompok A',
          guardianName: '',
          guardianRelation: 'Wali',
          phone: '',
          birthInfo: '',
          address: '',
          healthNote: '',
        ),
        throwsArgumentError,
      );
    });
  });
}
