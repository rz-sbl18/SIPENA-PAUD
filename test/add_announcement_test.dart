import 'package:flutter_test/flutter_test.dart';
import 'package:sipena_paud/core/constants/formatters.dart';
import 'package:sipena_paud/core/data/announcement_factory.dart';
import 'package:sipena_paud/core/data/sipena_store.dart';

void main() {
  test('label tanggal memakai singkatan bulan Indonesia tanpa nol di depan', () {
    expect(formatDateLabel(DateTime(2026, 12, 27)), '27 Des 2026');
    expect(formatDateLabel(DateTime(2027, 1, 5)), '5 Jan 2027');
  });

  group('newAnnouncement', () {
    test('merapikan isian dan mengisi tanggal serta keterangan otomatis', () {
      final ann = newAnnouncement(
        category: 'INFO KEGIATAN',
        title: '  Libur Semester  ',
        body: '  Sekolah libur mulai 22 Desember.  ',
        author: 'Admin PAUD',
        now: DateTime(2026, 12, 20),
      );
      expect(ann.title, 'Libur Semester');
      expect(ann.body, 'Sekolah libur mulai 22 Desember.');
      expect(ann.dateLabel, '20 Des 2026');
      expect(ann.readInfo, 'Baru diterbitkan');
      expect(ann.author, 'Admin PAUD');
    });

    test('menolak judul atau isi kosong dan yang terlalu panjang', () {
      expect(
        () => newAnnouncement(
          category: 'INFO KEGIATAN',
          title: ' ',
          body: 'isi',
          author: 'A',
        ),
        throwsArgumentError,
      );
      expect(
        () => newAnnouncement(
          category: 'INFO KEGIATAN',
          title: 'Judul',
          body: '',
          author: 'A',
        ),
        throwsArgumentError,
      );
      expect(
        () => newAnnouncement(
          category: 'INFO KEGIATAN',
          title: 'x' * (maxAnnouncementTitleLength + 1),
          body: 'isi',
          author: 'A',
        ),
        throwsArgumentError,
      );
      expect(
        () => newAnnouncement(
          category: 'INFO KEGIATAN',
          title: 'Judul',
          body: 'x' * (maxAnnouncementBodyLength + 1),
          author: 'A',
        ),
        throwsArgumentError,
      );
    });
  });

  group('SipenaStore.addAnnouncement', () {
    test('pengumuman baru tampil paling atas', () async {
      final store = SipenaStore();
      final before = store.announcements.length;
      final created = await store.addAnnouncement(
        category: 'INFO KEGIATAN',
        title: 'Rapat Wali Murid',
        body: 'Rapat dilaksanakan Sabtu pukul 09.00 WIB.',
        author: 'Admin PAUD',
      );
      expect(store.announcements.length, before + 1);
      expect(store.announcements.first.title, 'Rapat Wali Murid');
      expect(store.announcements.first.author, created.author);
    });

    test('isian kosong ditolak dan daftar tidak berubah', () async {
      final store = SipenaStore();
      final before = store.announcements.length;
      await expectLater(
        store.addAnnouncement(
          category: 'INFO KEGIATAN',
          title: '',
          body: 'isi',
          author: 'Admin PAUD',
        ),
        throwsArgumentError,
      );
      expect(store.announcements.length, before);
    });
  });
}
