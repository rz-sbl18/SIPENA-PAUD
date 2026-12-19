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
}
