class ParentNote {
  const ParentNote({
    required this.studentBookNo,
    required this.studentName,
    required this.group,
    required this.sender,
    required this.senderRole,
    required this.timeLabel,
    required this.body,
    required this.isUnread,
  });

  final String studentBookNo;
  final String studentName;
  final String group;
  final String sender;
  final String senderRole;
  final String timeLabel;
  final String body;
  final bool isUnread;
}
