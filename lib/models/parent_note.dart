import 'package:cloud_firestore/cloud_firestore.dart';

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
    this.createdAt,
  });

  final String studentBookNo;
  final String studentName;
  final String group;
  final String sender;
  final String senderRole;
  final String timeLabel;
  final String body;
  final bool isUnread;
  final DateTime? createdAt;

  bool get fromParent => senderRole == 'Wali Murid';

  ParentNote markRead() => ParentNote(
        studentBookNo: studentBookNo,
        studentName: studentName,
        group: group,
        sender: sender,
        senderRole: senderRole,
        timeLabel: timeLabel,
        body: body,
        isUnread: false,
        createdAt: createdAt,
      );

  factory ParentNote.fromMap(Map<String, dynamic> map) {
    final rawCreatedAt = map['createdAt'];
    DateTime? parsedDate;
    if (rawCreatedAt is Timestamp) {
      parsedDate = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      parsedDate = rawCreatedAt;
    }

    return ParentNote(
      studentBookNo: (map['studentBookNo'] ?? '') as String,
      studentName: (map['studentName'] ?? '') as String,
      group: (map['group'] ?? '') as String,
      sender: (map['sender'] ?? '') as String,
      senderRole: (map['senderRole'] ?? '') as String,
      timeLabel: (map['timeLabel'] ?? '') as String,
      body: (map['body'] ?? '') as String,
      isUnread: (map['isUnread'] ?? false) as bool,
      createdAt: parsedDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'studentBookNo': studentBookNo,
      'studentName': studentName,
      'group': group,
      'sender': sender,
      'senderRole': senderRole,
      'timeLabel': timeLabel,
      'body': body,
      'isUnread': isUnread,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}
