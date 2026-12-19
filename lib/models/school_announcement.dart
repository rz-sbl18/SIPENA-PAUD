import 'package:cloud_firestore/cloud_firestore.dart';

class SchoolAnnouncement {
  const SchoolAnnouncement({
    required this.category,
    required this.dateLabel,
    required this.title,
    required this.body,
    required this.author,
    required this.readInfo,
    this.createdAt,
  });

  final String category;
  final String dateLabel;
  final String title;
  final String body;
  final String author;
  final String readInfo;
  final DateTime? createdAt;

  factory SchoolAnnouncement.fromMap(Map<String, dynamic> map) {
    final rawCreatedAt = map['createdAt'];
    DateTime? parsedDate;
    if (rawCreatedAt is Timestamp) {
      parsedDate = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      parsedDate = rawCreatedAt;
    }

    return SchoolAnnouncement(
      category: (map['category'] ?? '') as String,
      dateLabel: (map['dateLabel'] ?? '') as String,
      title: (map['title'] ?? '') as String,
      body: (map['body'] ?? '') as String,
      author: (map['author'] ?? '') as String,
      readInfo: (map['readInfo'] ?? '') as String,
      createdAt: parsedDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'category': category,
      'dateLabel': dateLabel,
      'title': title,
      'body': body,
      'author': author,
      'readInfo': readInfo,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }
}
