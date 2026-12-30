import '../core/constants/formatters.dart';
import '../core/data/announcement_factory.dart';
import '../core/data/receipt_number.dart';
import '../core/data/student_identifiers.dart';
import '../models/app_user.dart';
import '../models/cash_mutation.dart';
import '../models/parent_note.dart';
import '../models/school_announcement.dart';
import '../models/school_settings.dart';
import '../models/student_book.dart';
import '../models/user_role.dart';

/// Validasi kebijakan penarikan tabungan:
/// - Saldo tidak boleh minus (tanpa syarat saldo minimal).
/// - Guru: maks [teacherWithdrawalLimit] sekali tarik & 1x per 7 hari per siswa.
/// - Darurat (Admin): boleh melewati kedua batas, wajib mengisi alasan.
void validateWithdrawalPolicy({
  required StudentBook student,
  required int amount,
  required String description,
  required int teacherWithdrawalLimit,
  required Iterable<CashMutation> existingMutations,
  UserRole? actorRole,
  DateTime? now,
}) {
  if (amount <= 0) {
    throw ArgumentError('Nominal penarikan harus lebih dari Rp 0.');
  }
  if (!student.isActive) {
    throw ArgumentError('${student.name} sudah nonaktif, transaksi ditolak.');
  }
  if (amount > student.balance) {
    throw ArgumentError(
      'Saldo ${student.name} tidak mencukupi (${formatRupiah(student.balance)}).',
    );
  }

  final checkTime = now ?? DateTime.now();
  final exceedsAmount = amount > teacherWithdrawalLimit;
  final hasRecentWithdrawal = existingMutations.any((m) {
    final createdAt = m.createdAt;
    if (m.isCredit || m.studentBookNo != student.bookNo || createdAt == null) {
      return false;
    }
    return !checkTime.isBefore(createdAt) &&
        checkTime.difference(createdAt) < const Duration(days: 7);
  });

  if (actorRole == UserRole.teacher) {
    if (exceedsAmount) {
      throw ArgumentError(
        'Penarikan oleh guru maksimal '
        '${formatRupiah(teacherWithdrawalLimit)} per transaksi. '
        'Untuk keadaan darurat, minta admin mencatat penarikan ini.',
      );
    }
    if (hasRecentWithdrawal) {
      throw ArgumentError(
        'Penarikan oleh guru maksimal 1 kali dalam 7 hari per siswa. '
        'Untuk keadaan darurat, minta admin mencatat penarikan ini.',
      );
    }
  } else if ((exceedsAmount || hasRecentWithdrawal) &&
      description.trim().isEmpty) {
    throw ArgumentError(
      'Penarikan darurat melewati batas guru wajib mengisi alasan penarikan.',
    );
  }
}

/// Kontrak sumber data SIPENA-PAUD (dapat diimplementasikan oleh
/// InMemorySipenaRepository saat ini maupun FirebaseSipenaRepository nanti).
abstract class SipenaRepository {
  List<StudentBook> get students;
  List<CashMutation> get mutations;
  List<ParentNote> get notes;
  List<SchoolAnnouncement> get announcements;
  List<AppUser> get users;
  SchoolSettings get settings;

  StudentBook findStudent(String bookNo);
  StudentBook? findStudentOrNull(String bookNo);

  /// Mencatat setoran dan menunggu sampai benar-benar tersimpan (A1).
  /// Melempar [ArgumentError]/[StateError] bila gagal, supaya UI tidak
  /// menampilkan berhasil sebelum server mengonfirmasi.
  Future<CashMutation> recordDeposit({
    required String bookNo,
    required int amount,
    required String description,
    required String recorder,
  });

  /// Mencatat penarikan dan menunggu sampai benar-benar tersimpan (A1).
  Future<CashMutation> recordWithdrawal({
    required String bookNo,
    required int amount,
    required String description,
    required String recorder,
    UserRole? actorRole,
  });

  StudentBook activateParentAccount({
    required String bookNo,
    required String activationCode,
    required String phone,
    required String pin,
  });

  /// Membuat akun login guru beserta profilnya. Guru menerima email untuk
  /// membuat kata sandi. Gagal: [ArgumentError] atau [StateError].
  Future<void> addTeacherAccount({
    required String name,
    required String groupName,
    required String phone,
    required String email,
  });

  /// Mencabut akses guru dengan menghapus profilnya. Akun di Authentication
  /// tetap ada dan hanya bisa dihapus lewat konsol Firebase.
  Future<void> removeTeacherAccount(String uid);

  /// Menerbitkan buku tabungan siswa baru. Nomor buku dan kode aktivasi
  /// dibuat otomatis, saldo awal 0.
  Future<StudentBook> addStudent({
    required String nis,
    required String name,
    required String group,
    required String guardianName,
    required String guardianRelation,
    required String phone,
    required String birthInfo,
    required String address,
    required String healthNote,
  });

  /// Menerbitkan pengumuman baru; tanggal dan keterangan dibuat otomatis.
  Future<SchoolAnnouncement> addAnnouncement({
    required String category,
    required String title,
    required String body,
    required String author,
  });

  /// Mengubah data profil siswa dan/atau menonaktifkannya (D-1).
  /// Saldo, total mutasi, nomor buku, dan kode aktivasi tidak bisa diubah
  /// lewat sini. Ditunggu sampai tersimpan; melempar [StateError] bila
  /// gagal dan [ArgumentError] bila siswa tidak ditemukan.
  Future<StudentBook> updateStudent({
    required String bookNo,
    String? nis,
    String? name,
    String? group,
    String? guardianName,
    String? guardianRelation,
    String? phone,
    String? birthInfo,
    String? address,
    String? healthNote,
    bool? isActive,
  });

  /// Mengubah isi pengumuman (D-5). Ditunggu sampai tersimpan.
  Future<SchoolAnnouncement> updateAnnouncement({
    required String id,
    String? category,
    String? title,
    String? body,
  });

  /// Menghapus pengumuman (D-5). Ditunggu sampai terhapus.
  Future<void> deleteAnnouncement(String id);

  /// Menandai catatan satu siswa sudah dibaca. Hanya catatan dari pihak
  /// lawan: wali membaca catatan sekolah, staf membaca catatan wali.
  Future<void> markNotesRead({
    required String studentBookNo,
    required bool readerIsParent,
  });

  void sendParentReply({
    required String studentBookNo,
    required String sender,
    required String senderRole,
    required String body,
  });

  /// Menyimpan pengaturan dan menunggu server. Gagal: [StateError].
  Future<void> updateSchoolSettings(SchoolSettings next);
}

class InMemorySipenaRepository implements SipenaRepository {

  final List<StudentBook> _students = [
    const StudentBook(
      bookNo: '25-B04',
      nis: 'PAUD-2025-014',
      name: 'Aisyah Putri',
      group: 'Kelompok B',
      guardianName: 'Ibu Siti Aminah',
      guardianRelation: 'Ibu Kandung',
      phone: '0812-2345-6789',
      birthInfo: 'Bandung, 14 Maret 2021',
      address: 'Jl. Cikutra Baru VI No. 18, Bandung',
      healthNote: 'Alergi susu sapi murni, membawa botol air minum sendiri.',
      activationCode: 'TC-8804',
      isParentActive: true,
      balance: 50000,
      totalDeposits: 85000,
      totalWithdrawals: 35000,
    ),
    const StudentBook(
      bookNo: '25-B07',
      nis: 'PAUD-2025-019',
      name: 'Zahra Amelia',
      group: 'Kelompok B',
      guardianName: 'Ibu Rina Marlina',
      guardianRelation: 'Ibu Kandung',
      phone: '0856-7890-1234',
      birthInfo: 'Bandung, 22 Mei 2021',
      address: 'Jl. PHH Mustofa No. 92, Bandung',
      healthNote: 'Tidak ada catatan khusus.',
      activationCode: 'TC-8807',
      isParentActive: true,
      balance: 95000,
      totalDeposits: 105000,
      totalWithdrawals: 10000,
    ),
    const StudentBook(
      bookNo: '25-A02',
      nis: 'PAUD-2026-002',
      name: 'Budi Santoso',
      group: 'Kelompok A',
      guardianName: 'Bpk. Hendra Santoso',
      guardianRelation: 'Ayah Kandung',
      phone: '0818-9901-4512',
      birthInfo: 'Cimahi, 09 Agustus 2022',
      address: 'Jl. Pahlawan Gang Asri No. 7, Bandung',
      healthNote: 'Tidak ada catatan khusus.',
      activationCode: 'TC-8802',
      isParentActive: true,
      balance: 42000,
      totalDeposits: 52000,
      totalWithdrawals: 10000,
    ),
    const StudentBook(
      bookNo: '25-A09',
      nis: 'PAUD-2026-009',
      name: 'Muhammad Rafli',
      group: 'Kelompok A',
      guardianName: 'Ibu Nurhayati',
      guardianRelation: 'Ibu Kandung',
      phone: '0813-2209-4418',
      birthInfo: 'Bandung, 17 Januari 2022',
      address: 'Jl. Neglasari Raya No. 11, Bandung',
      healthNote: 'Tidak ada catatan khusus.',
      activationCode: 'TC-8841',
      isParentActive: false,
      balance: 25000,
      totalDeposits: 25000,
      totalWithdrawals: 0,
    ),
    const StudentBook(
      bookNo: '25-B11',
      nis: 'PAUD-2025-022',
      name: 'Nadira Khairunnisa',
      group: 'Kelompok B',
      guardianName: 'Ibu Dessy Ratnasari',
      guardianRelation: 'Ibu Kandung',
      phone: '0811-2460-7810',
      birthInfo: 'Bandung, 03 November 2020',
      address: 'Jl. Suci Komplek Griya No. 4, Bandung',
      healthNote: 'Tidak ada catatan khusus.',
      activationCode: 'TC-8811',
      isParentActive: true,
      balance: 68000,
      totalDeposits: 68000,
      totalWithdrawals: 0,
    ),
  ];

  final List<CashMutation> _mutations = [
    CashMutation(
      receiptNo: 'KM-2612-041',
      createdAt: DateTime(2026, 12, 15, 8, 14),
      studentBookNo: '25-B04',
      studentName: 'Aisyah Putri',
      group: 'Kelompok B',
      description: 'Setoran tabungan mingguan kelas',
      recorder: 'Ibu Neni',
      amount: 10000,
      isCredit: true,
      balanceAfter: 50000,
    ),
    CashMutation(
      receiptNo: 'KM-2612-040',
      createdAt: DateTime(2026, 12, 15, 8, 5),
      studentBookNo: '25-B07',
      studentName: 'Zahra Amelia',
      group: 'Kelompok B',
      description: 'Setoran tabungan mingguan kelas',
      recorder: 'Ibu Neni',
      amount: 15000,
      isCredit: true,
      balanceAfter: 95000,
    ),
    CashMutation(
      receiptNo: 'KK-2612-009',
      createdAt: DateTime(2026, 12, 14, 10, 20),
      studentBookNo: '25-A02',
      studentName: 'Budi Santoso',
      group: 'Kelompok A',
      description: 'Penarikan perlengkapan buku gambar',
      recorder: 'Ibu Dewi',
      amount: 10000,
      isCredit: false,
      balanceAfter: 42000,
    ),
    CashMutation(
      receiptNo: 'KM-2612-039',
      createdAt: DateTime(2026, 12, 14, 8, 30),
      studentBookNo: '25-B11',
      studentName: 'Nadira Khairunnisa',
      group: 'Kelompok B',
      description: 'Setoran tabungan rutin Kelompok B',
      recorder: 'Ibu Neni',
      amount: 12000,
      isCredit: true,
      balanceAfter: 68000,
    ),
    CashMutation(
      receiptNo: 'KM-2612-038',
      createdAt: DateTime(2026, 12, 12, 8, 18),
      studentBookNo: '25-A09',
      studentName: 'Muhammad Rafli',
      group: 'Kelompok A',
      description: 'Setoran awal pembukaan buku tabungan',
      recorder: 'Ibu Dewi',
      amount: 25000,
      isCredit: true,
      balanceAfter: 25000,
    ),
  ];

  final List<ParentNote> _notes = [
    const ParentNote(
      studentBookNo: '25-B04',
      studentName: 'Aisyah Putri',
      group: 'Kelompok B',
      sender: 'Ibu Neni Suryani',
      senderRole: 'Wali Kelas',
      timeLabel: '09.40 WIB',
      body:
          'Hari ini Aisyah mengikuti kegiatan menempel kolase daun kering sampai selesai dan membantu merapikan meja kelompoknya.',
      isUnread: false,
    ),
    const ParentNote(
      studentBookNo: '25-B04',
      studentName: 'Aisyah Putri',
      group: 'Kelompok B',
      sender: 'Ibu Siti Aminah',
      senderRole: 'Wali Murid',
      timeLabel: '10.12 WIB',
      body:
          'Terima kasih kabarnya Bu Neni. Besok Aisyah izin membawa bekal buah potong untuk makan bersama teman kelas.',
      isUnread: true,
    ),
    const ParentNote(
      studentBookNo: '25-A02',
      studentName: 'Budi Santoso',
      group: 'Kelompok A',
      sender: 'Bpk. Hendra Santoso',
      senderRole: 'Wali Murid',
      timeLabel: '08.05 WIB',
      body:
          'Mohon izin Budi hadir pukul 08.30 WIB karena kontrol gigi rutin di puskesmas.',
      isUnread: true,
    ),
  ];

  final List<SchoolAnnouncement> _announcements = [
    SchoolAnnouncement(
      category: 'SURAT EDARAN UTAMA',
      dateLabel: '14 Des 2026',
      title: 'Pembagian Laporan Perkembangan & Libur Akhir Semester Ganjil',
      body:
          'Pembagian buku laporan perkembangan anak serta buku tabungan fisik dilaksanakan pada Sabtu, 20 Desember 2026 pukul 08.00 sampai 10.30 WIB di ruang kelas masing-masing. Kegiatan belajar semester genap dimulai Senin, 5 Januari 2027.',
      author: 'Ibu Dewi (Pengelola POS PAUD Tunas Ceria)',
      readInfo: 'Dibaca 22 dari 24 wali murid',
      id: 'pengumuman-1',
    ),
    SchoolAnnouncement(
      category: 'EDARAN KAS SEKOLAH',
      dateLabel: '10 Des 2026',
      title: 'Batas Akhir Penarikan Tabungan Semester Ganjil',
      body:
          'Wali murid yang membutuhkan penarikan dana tabungan untuk keperluan perlengkapan belajar semester baru dapat menghubungi wali kelas paling lambat Kamis, 18 Desember 2026 pukul 11.00 WIB.',
      author: 'Ibu Dewi (Pengelola POS PAUD Tunas Ceria)',
      readInfo: 'Dibaca 20 dari 24 wali murid',
      id: 'pengumuman-2',
    ),
  ];

  final List<AppUser> _users = [
    const AppUser(
      name: 'Ibu Dewi Rahmawati',
      roleLabel: 'Pengelola Kas · Admin Sekolah',
      role: UserRole.admin,
      phone: '0811-2004-8812',
      statusLabel: 'Aktif Penuh · Utama',
      isPending: false,
    ),
    const AppUser(
      name: 'Ibu Neni Suryani, S.Pd.',
      roleLabel: 'Guru · Wali Kelas Kelompok B',
      role: UserRole.teacher,
      phone: '0812-7731-4056',
      statusLabel: 'Aktif · PIN sudah diganti',
      isPending: false,
    ),
    const AppUser(
      name: 'Ibu Rahma Lestari, S.Pd.',
      roleLabel: 'Guru · Wali Kelas Kelompok A',
      role: UserRole.teacher,
      phone: '0857-1902-3348',
      statusLabel: 'Menunggu masuk pertama',
      isPending: true,
    ),
    const AppUser(
      name: 'Ibu Siti Aminah',
      roleLabel: 'Wali Murid · Aisyah Putri (25-B04)',
      role: UserRole.parent,
      phone: '0812-2345-6789',
      statusLabel: 'Aktif · Android Wali',
      isPending: false,
    ),
    const AppUser(
      name: 'Ibu Nurhayati',
      roleLabel: 'Wali Murid · M. Rafli (25-A09)',
      role: UserRole.parent,
      phone: '0813-2209-4418',
      statusLabel: 'Kode TC-8841 Belum Aktif',
      isPending: true,
    ),
  ];

  SchoolSettings _settings = const SchoolSettings(
    schoolName: 'POS PAUD Tunas Ceria',
    npsn: '69984210',
    academicYear: '2026/2027 (Semester Ganjil)',
    address: 'Jl. Cikutra Baru Raya No. 42, Bandung',
    minDeposit: 5000,
    teacherWithdrawalLimit: 50000,
    allowParentSelfRegistration: true,
    notifyOnMutation: true,
  );

  @override
  List<StudentBook> get students => List.unmodifiable(_students);

  @override
  List<CashMutation> get mutations => List.unmodifiable(_mutations);

  @override
  List<ParentNote> get notes => List.unmodifiable(_notes);

  @override
  List<SchoolAnnouncement> get announcements => List.unmodifiable(_announcements);

  @override
  List<AppUser> get users => List.unmodifiable(_users);

  @override
  SchoolSettings get settings => _settings;

  @override
  StudentBook findStudent(String bookNo) {
    return _students.firstWhere((s) => s.bookNo == bookNo);
  }

  @override
  StudentBook? findStudentOrNull(String bookNo) {
    for (final s in _students) {
      if (s.bookNo == bookNo) return s;
    }
    return null;
  }

  @override
  Future<CashMutation> recordDeposit({
    required String bookNo,
    required int amount,
    required String description,
    required String recorder,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Nominal setoran harus lebih dari Rp 0.');
    }
    if (amount < _settings.minDeposit) {
      throw ArgumentError(
        'Setoran minimal ${formatRupiah(_settings.minDeposit)}.',
      );
    }
    final index = _students.indexWhere((s) => s.bookNo == bookNo);
    if (index == -1) {
      throw ArgumentError('Buku tabungan $bookNo tidak ditemukan.');
    }
    final student = _students[index];
    if (!student.isActive) {
      throw ArgumentError('${student.name} sudah nonaktif, transaksi ditolak.');
    }
    final updated = student.copyWith(
      balance: student.balance + amount,
      totalDeposits: student.totalDeposits + amount,
    );
    _students[index] = updated;

    final mutation = CashMutation(
      receiptNo: generateReceiptNo('KM'),
      createdAt: DateTime.now(),
      studentBookNo: updated.bookNo,
      studentName: updated.name,
      group: updated.group,
      description: description.trim().isEmpty
          ? 'Setoran tabungan kelas'
          : description.trim(),
      recorder: recorder,
      amount: amount,
      isCredit: true,
      balanceAfter: updated.balance,
    );
    _mutations.insert(0, mutation);
    return mutation;
  }

  @override
  Future<CashMutation> recordWithdrawal({
    required String bookNo,
    required int amount,
    required String description,
    required String recorder,
    UserRole? actorRole,
  }) async {
    final index = _students.indexWhere((s) => s.bookNo == bookNo);
    if (index == -1) {
      throw ArgumentError('Buku tabungan $bookNo tidak ditemukan.');
    }
    final student = _students[index];
    final resolvedRole = actorRole ??
        _users
            .where((u) => u.name.toLowerCase() == recorder.trim().toLowerCase())
            .map((u) => u.role)
            .firstOrNull;
    validateWithdrawalPolicy(
      student: student,
      amount: amount,
      description: description,
      teacherWithdrawalLimit: _settings.teacherWithdrawalLimit,
      existingMutations: _mutations,
      actorRole: resolvedRole,
    );
    final updated = student.copyWith(
      balance: student.balance - amount,
      totalWithdrawals: student.totalWithdrawals + amount,
    );
    _students[index] = updated;

    final mutation = CashMutation(
      receiptNo: generateReceiptNo('KK'),
      createdAt: DateTime.now(),
      studentBookNo: updated.bookNo,
      studentName: updated.name,
      group: updated.group,
      description: description.trim().isEmpty
          ? 'Penarikan keperluan siswa'
          : description.trim(),
      recorder: recorder,
      amount: amount,
      isCredit: false,
      balanceAfter: updated.balance,
    );
    _mutations.insert(0, mutation);
    return mutation;
  }

  @override
  StudentBook activateParentAccount({
    required String bookNo,
    required String activationCode,
    required String phone,
    required String pin,
  }) {
    if (pin.trim().length != 6 || int.tryParse(pin.trim()) == null) {
      throw ArgumentError('PIN keamanan harus terdiri dari 6 angka.');
    }
    final index = _students.indexWhere(
      (s) =>
          s.bookNo.toUpperCase() == bookNo.trim().toUpperCase() &&
          s.activationCode.toUpperCase() == activationCode.trim().toUpperCase(),
    );
    if (index == -1) {
      throw ArgumentError('Nomor buku dan kode aktivasi sekolah tidak cocok.');
    }
    final updated = _students[index].copyWith(
      isParentActive: true,
      phone: phone.trim().isEmpty ? _students[index].phone : phone.trim(),
    );
    _students[index] = updated;

    final userIdx = _users.indexWhere(
      (u) => u.role == UserRole.parent && u.name == updated.guardianName,
    );
    if (userIdx != -1) {
      _users[userIdx] = _users[userIdx].copyWith(
        phone: updated.phone,
        statusLabel: 'Aktif · Android Wali',
        isPending: false,
      );
    }
    return updated;
  }

  @override
  Future<void> addTeacherAccount({
    required String name,
    required String groupName,
    required String phone,
    required String email,
  }) async {
    if (name.trim().isEmpty || phone.trim().isEmpty) {
      throw ArgumentError('Nama lengkap dan nomor telepon guru wajib diisi.');
    }
    if (!email.contains('@')) {
      throw ArgumentError('Email guru tidak valid.');
    }
    _users.insert(
      1,
      AppUser(
        name: name.trim(),
        roleLabel: 'Guru · Wali Kelas $groupName',
        role: UserRole.teacher,
        phone: phone.trim(),
        statusLabel: 'Aktif',
        isPending: false,
        uid: 'guru-${_users.length}',
      ),
    );
  }

  @override
  Future<void> removeTeacherAccount(String uid) async {
    _users.removeWhere((u) => u.uid == uid && u.role == UserRole.teacher);
  }

  @override
  Future<StudentBook> addStudent({
    required String nis,
    required String name,
    required String group,
    required String guardianName,
    required String guardianRelation,
    required String phone,
    required String birthInfo,
    required String address,
    required String healthNote,
  }) async {
    final student = newStudentBook(
      bookNo: nextBookNo(
        existing: _students.map((s) => s.bookNo),
        group: group,
        year: DateTime.now().year,
      ),
      activationCode: generateActivationCode(),
      nis: nis,
      name: name,
      group: group,
      guardianName: guardianName,
      guardianRelation: guardianRelation,
      phone: phone,
      birthInfo: birthInfo,
      address: address,
      healthNote: healthNote,
    );
    _students.add(student);
    return student;
  }

  @override
  Future<SchoolAnnouncement> addAnnouncement({
    required String category,
    required String title,
    required String body,
    required String author,
  }) async {
    final announcement = newAnnouncement(
      category: category,
      title: title,
      body: body,
      author: author,
    );
    _announcements.insert(0, announcement);
    return announcement;
  }

  @override
  Future<void> markNotesRead({
    required String studentBookNo,
    required bool readerIsParent,
  }) async {
    for (var i = 0; i < _notes.length; i++) {
      final note = _notes[i];
      if (note.studentBookNo == studentBookNo &&
          note.isUnread &&
          note.fromParent != readerIsParent) {
        _notes[i] = note.markRead();
      }
    }
  }

  @override
  Future<StudentBook> updateStudent({
    required String bookNo,
    String? nis,
    String? name,
    String? group,
    String? guardianName,
    String? guardianRelation,
    String? phone,
    String? birthInfo,
    String? address,
    String? healthNote,
    bool? isActive,
  }) async {
    final index = _students.indexWhere((s) => s.bookNo == bookNo);
    if (index < 0) {
      throw ArgumentError('Siswa dengan nomor buku $bookNo tidak ditemukan.');
    }
    final updated = _students[index].copyWith(
      nis: nis,
      name: name,
      group: group,
      guardianName: guardianName,
      guardianRelation: guardianRelation,
      phone: phone,
      birthInfo: birthInfo,
      address: address,
      healthNote: healthNote,
      isActive: isActive,
    );
    _students[index] = updated;
    return updated;
  }

  @override
  Future<SchoolAnnouncement> updateAnnouncement({
    required String id,
    String? category,
    String? title,
    String? body,
  }) async {
    final index = _announcements.indexWhere((a) => a.id == id);
    if (index < 0) {
      throw ArgumentError('Pengumuman tidak ditemukan.');
    }
    final updated =
        _announcements[index].copyWith(category: category, title: title, body: body);
    _announcements[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteAnnouncement(String id) async {
    _announcements.removeWhere((a) => a.id == id);
  }

  @override
  void sendParentReply({
    required String studentBookNo,
    required String sender,
    required String senderRole,
    required String body,
  }) {
    if (body.trim().isEmpty) return;
    final student = findStudent(studentBookNo);
    _notes.add(
      ParentNote(
        studentBookNo: student.bookNo,
        studentName: student.name,
        group: student.group,
        sender: sender,
        senderRole: senderRole,
        timeLabel: 'Baru saja',
        body: body.trim(),
        isUnread: true,
      ),
    );
  }

  @override
  Future<void> updateSchoolSettings(SchoolSettings next) async {
    _settings = next;
  }
}
