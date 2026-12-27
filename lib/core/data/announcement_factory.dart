import '../../models/school_announcement.dart';
import '../constants/formatters.dart';

const int maxAnnouncementTitleLength = 120;
const int maxAnnouncementBodyLength = 2000;

/// Memvalidasi isian formulir lalu membentuk pengumuman baru. Tanggal diisi
/// otomatis; jumlah pembaca belum dilacak sehingga diberi keterangan baru terbit.
SchoolAnnouncement newAnnouncement({
  required String category,
  required String title,
  required String body,
  required String author,
  DateTime? now,
}) {
  final cleanTitle = title.trim();
  final cleanBody = body.trim();
  if (category.trim().isEmpty) {
    throw ArgumentError('Kategori pengumuman wajib dipilih.');
  }
  if (cleanTitle.isEmpty) {
    throw ArgumentError('Judul pengumuman wajib diisi.');
  }
  if (cleanTitle.length > maxAnnouncementTitleLength) {
    throw ArgumentError(
      'Judul maksimal $maxAnnouncementTitleLength karakter.',
    );
  }
  if (cleanBody.isEmpty) {
    throw ArgumentError('Isi pengumuman wajib diisi.');
  }
  if (cleanBody.length > maxAnnouncementBodyLength) {
    throw ArgumentError(
      'Isi pengumuman maksimal $maxAnnouncementBodyLength karakter.',
    );
  }
  return SchoolAnnouncement(
    category: category.trim(),
    dateLabel: formatDateLabel(now ?? DateTime.now()),
    title: cleanTitle,
    body: cleanBody,
    author: author.trim().isEmpty ? 'Pengelola' : author.trim(),
    readInfo: 'Baru diterbitkan',
  );
}
