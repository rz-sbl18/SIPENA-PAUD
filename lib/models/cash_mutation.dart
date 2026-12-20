import 'package:cloud_firestore/cloud_firestore.dart';

class CashMutation {
  const CashMutation({
    required this.receiptNo,
    required this.dateLabel,
    required this.timeLabel,
    required this.studentBookNo,
    required this.studentName,
    required this.group,
    required this.description,
    required this.recorder,
    required this.amount,
    required this.isCredit,
    required this.balanceAfter,
    this.createdAt,
  });

  final String receiptNo;
  final String dateLabel;
  final String timeLabel;
  final String studentBookNo;
  final String studentName;
  final String group;
  final String description;
  final String recorder;
  final int amount;
  final bool isCredit;
  final int balanceAfter;
  final DateTime? createdAt;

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
      dateLabel: (map['dateLabel'] ?? '') as String,
      timeLabel: (map['timeLabel'] ?? '') as String,
      studentBookNo: (map['studentBookNo'] ?? '') as String,
      studentName: (map['studentName'] ?? '') as String,
      group: (map['group'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      recorder: (map['recorder'] ?? '') as String,
      amount: ((map['amount'] ?? 0) as num).toInt(),
      isCredit: (map['isCredit'] ?? true) as bool,
      balanceAfter: ((map['balanceAfter'] ?? 0) as num).toInt(),
      createdAt: parsedDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'receiptNo': receiptNo,
      'dateLabel': dateLabel,
      'timeLabel': timeLabel,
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
}
