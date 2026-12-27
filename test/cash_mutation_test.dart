import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipena_paud/core/data/receipt_number.dart';
import 'package:sipena_paud/models/cash_mutation.dart';

void main() {
  group('CashMutation label tanggal/jam (A2)', () {
    test('label dihitung dari createdAt dan tidak disimpan ke map', () {
      final mutation = CashMutation(
        receiptNo: 'KM-261228-ABCDEFGHIJ',
        studentBookNo: '26-A01',
        studentName: 'Anak A',
        group: 'Kelompok A',
        description: 'Setoran',
        recorder: 'Ibu Neni',
        amount: 10000,
        isCredit: true,
        balanceAfter: 60000,
        // 01.14 UTC = 08.14 WIB, tidak bergantung zona waktu perangkat.
        createdAt: DateTime.utc(2026, 12, 28, 1, 14),
      );
      expect(mutation.dateLabel, '28 Des 2026');
      expect(mutation.timeLabel, '08.14 WIB');
      expect(mutation.toMap().containsKey('dateLabel'), isFalse);
      expect(mutation.toMap().containsKey('timeLabel'), isFalse);
    });

    test('dokumen lama berlabel Hari ini tampil dari createdAt server', () {
      final mutation = CashMutation.fromMap({
        'receiptNo': 'KM-2612-12345',
        'dateLabel': 'Hari ini',
        'timeLabel': 'Baru saja',
        'studentBookNo': '26-A01',
        'amount': 10000,
        'isCredit': true,
        'balanceAfter': 60000,
        'createdAt': Timestamp.fromDate(DateTime.utc(2026, 12, 20, 2, 5)),
      });
      expect(mutation.dateLabel, '20 Des 2026');
      expect(mutation.timeLabel, '09.05 WIB');
    });
  });

  group('Nomor kuitansi (A3)', () {
    test('format KM-tanggal-10 karakter', () {
      final receipt = generateReceiptNo(
        'KM',
        now: DateTime(2026, 12, 28, 8, 14, 0, 0, 123),
        random: Random(7),
      );
      expect(receipt, matches(RegExp(r'^KM-261228-[A-Z0-9]{10}$')));
    });

    test('10000 nomor pada waktu berdekatan tidak bertabrakan', () {
      final seen = <String>{};
      final base = DateTime(2026, 12, 28, 8, 14);
      for (var i = 0; i < 10000; i++) {
        seen.add(
          generateReceiptNo('KM', now: base.add(Duration(microseconds: i))),
        );
      }
      expect(seen.length, 10000);
    });
  });
}
