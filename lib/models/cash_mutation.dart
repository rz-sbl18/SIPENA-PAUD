import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/formatters.dart';

class CashMutation {
  const CashMutation({
    required this.receiptNo,
    required this.studentBookNo,
    required this.studentName,
    required this.group,
    required this.description,
    required this.recorder,
    required this.amount,
    required this.isCredit,
    required this.balanceAfter,
    this.createdAt,
    this._legacyDateLabel,
    this._legacyTimeLabel,
  });

  final String receiptNo;
  final String studentBookNo;
  final String studentName;
  final String group;
  final String description;
  final String recorder;
  final int amount;
  final bool isCredit;
  final int balanceAfter;
  final DateTime? createdAt;

  // Label lama dari dokumen sebelum A2. Hanya dipakai bila createdAt kosong;
  // tidak pernah ditulis lagi ke Firestore.
  final String? _legacyDateLabel;
  final String? _legacyTimeLabel;

  /// Dihitung dari [createdAt] saat tampil, bukan disimpan (A2).
  String get dateLabel {
    final at = createdAt;
    if (at != null) return formatDateLabel(toWib(at));
    return _legacyDateLabel ?? '';
  }

  /// Dihitung dari [createdAt] saat tampil, bukan disimpan (A2).
  String get timeLabel {
    final at = createdAt;
    if (at != null) return formatTimeLabel(at);
    return _legacyTimeLabel ?? '';
  }

  factory CashMutation.fromMap(Map<String, dynamic> map) {
    final rawCreatedAt = map['createdAt'];
    DateTime? parsedDate;
    if (rawCreatedAt is Timestamp) {
      parsedDate = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      parsedDate = rawCreatedAt;
    }

    return CashMutation(
      receiptNo: (map['receiptNo'] ?? '') as String,
      studentBookNo: (map['studentBookNo'] ?? '') as String,
      studentName: (map['studentName'] ?? '') as String,
      group: (map['group'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      recorder: (map['recorder'] ?? '') as String,
      amount: ((map['amount'] ?? 0) as num).toInt(),
      isCredit: (map['isCredit'] ?? true) as bool,
      balanceAfter: ((map['balanceAfter'] ?? 0) as num).toInt(),
      createdAt: parsedDate,
      legacyDateLabel: map['dateLabel'] as String?,
      legacyTimeLabel: map['timeLabel'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'receiptNo': receiptNo,
      'studentBookNo': studentBookNo,
      'studentName': studentName,
      'group': group,
      'description': description,
      'recorder': recorder,
      'amount': amount,
      'isCredit': isCredit,
      'balanceAfter': balanceAfter,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  CashMutation copyWith({int? balanceAfter, DateTime? createdAt}) {
    return CashMutation(
      receiptNo: receiptNo,
      studentBookNo: studentBookNo,
      studentName: studentName,
      group: group,
      description: description,
      recorder: recorder,
      amount: amount,
      isCredit: isCredit,
      balanceAfter: balanceAfter ?? this.balanceAfter,
      createdAt: createdAt ?? this.createdAt,
      legacyDateLabel: _legacyDateLabel,
      legacyTimeLabel: _legacyTimeLabel,
    );
  }
}
