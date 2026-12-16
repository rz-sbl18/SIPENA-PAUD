import 'package:flutter/foundation.dart';

String formatRupiah(int amount, {bool signed = false, bool isCredit = true}) {
  final absAmount = amount.abs();
  final digits = absAmount.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final posFromRight = digits.length - i;
    if (i > 0 && posFromRight % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }
  final formatted = 'Rp ${buffer.toString()}';
  if (!signed || absAmount == 0) return formatted;
  return isCredit ? '+$formatted' : '-$formatted';
}

enum UserRole { admin, teacher, parent }

class StudentBook {
  const StudentBook({
    required this.bookNo,
    required this.nis,
    required this.name,
    required this.group,
    required this.guardianName,
    required this.guardianRelation,
    required this.phone,
    required this.birthInfo,
    required this.address,
    required this.healthNote,
    required this.activationCode,
    required this.isParentActive,
    required this.balance,
    required this.totalDeposits,
    required this.totalWithdrawals,
  });

  final String bookNo;
  final String nis;
  final String name;
  final String group;
  final String guardianName;
  final String guardianRelation;
  final String phone;
  final String birthInfo;
  final String address;
  final String healthNote;
  final String activationCode;
  final bool isParentActive;
  final int balance;
  final int totalDeposits;
  final int totalWithdrawals;

  StudentBook copyWith({
    String? phone,
    bool? isParentActive,
    int? balance,
    int? totalDeposits,
    int? totalWithdrawals,
  }) {
    return StudentBook(
      bookNo: bookNo,
      nis: nis,
      name: name,
      group: group,
      guardianName: guardianName,
      guardianRelation: guardianRelation,
      phone: phone ?? this.phone,
      birthInfo: birthInfo,
      address: address,
      healthNote: healthNote,
      activationCode: activationCode,
      isParentActive: isParentActive ?? this.isParentActive,
      balance: balance ?? this.balance,
      totalDeposits: totalDeposits ?? this.totalDeposits,
      totalWithdrawals: totalWithdrawals ?? this.totalWithdrawals,
    );
  }
}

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

class SchoolAnnouncement {
  const SchoolAnnouncement({
    required this.category,
    required this.dateLabel,
    required this.title,
    required this.body,
    required this.author,
    required this.readInfo,
  });

  final String category;
  final String dateLabel;
  final String title;
  final String body;
  final String author;
  final String readInfo;
}

class AppUser {
  const AppUser({
    required this.name,
    required this.roleLabel,
    required this.role,
    required this.phone,
    required this.statusLabel,
    required this.isPending,
  });

  final String name;
  final String roleLabel;
  final UserRole role;
  final String phone;
  final String statusLabel;
  final bool isPending;

  AppUser copyWith({String? statusLabel, bool? isPending, String? phone}) {
    return AppUser(
      name: name,
      roleLabel: roleLabel,
      role: role,
      phone: phone ?? this.phone,
      statusLabel: statusLabel ?? this.statusLabel,
      isPending: isPending ?? this.isPending,
    );
  }
}

class SchoolSettings {
  const SchoolSettings({
    required this.schoolName,
    required this.npsn,
    required this.academicYear,
    required this.address,
    required this.minDeposit,
    required this.teacherWithdrawalLimit,
    required this.allowParentSelfRegistration,
    required this.notifyOnMutation,
  });

  final String schoolName;
  final String npsn;
  final String academicYear;
  final String address;
  final int minDeposit;
  final int teacherWithdrawalLimit;
  final bool allowParentSelfRegistration;
  final bool notifyOnMutation;

  SchoolSettings copyWith({
    String? schoolName,
    String? academicYear,
    int? minDeposit,
    int? teacherWithdrawalLimit,
    bool? allowParentSelfRegistration,
    bool? notifyOnMutation,
  }) {
    return SchoolSettings(
      schoolName: schoolName ?? this.schoolName,
      npsn: npsn,
      academicYear: academicYear ?? this.academicYear,
      address: address,
      minDeposit: minDeposit ?? this.minDeposit,
      teacherWithdrawalLimit:
          teacherWithdrawalLimit ?? this.teacherWithdrawalLimit,
      allowParentSelfRegistration:
          allowParentSelfRegistration ?? this.allowParentSelfRegistration,
      notifyOnMutation: notifyOnMutation ?? this.notifyOnMutation,
    );
  }
}

// shortcut: data disimpan di memori lokal, ganti dengan API/Firebase saat integrasi backend.
class SipenaStore extends ChangeNotifier {
  int _receiptCounter = 42;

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
    const CashMutation(
      receiptNo: 'KM-2612-041',
      dateLabel: '15 Des 2026',
      timeLabel: '08.14 WIB',
      studentBookNo: '25-B04',
      studentName: 'Aisyah Putri',
      group: 'Kelompok B',
      description: 'Setoran tabungan mingguan kelas',
      recorder: 'Ibu Neni',
      amount: 10000,
      isCredit: true,
      balanceAfter: 50000,
    ),
    const CashMutation(
      receiptNo: 'KM-2612-040',
      dateLabel: '15 Des 2026',
      timeLabel: '08.05 WIB',
      studentBookNo: '25-B07',
      studentName: 'Zahra Amelia',
      group: 'Kelompok B',
      description: 'Setoran tabungan mingguan kelas',
      recorder: 'Ibu Neni',
      amount: 15000,
      isCredit: true,
      balanceAfter: 95000,
    ),
    const CashMutation(
      receiptNo: 'KK-2612-009',
      dateLabel: '14 Des 2026',
      timeLabel: '10.20 WIB',
      studentBookNo: '25-A02',
      studentName: 'Budi Santoso',
      group: 'Kelompok A',
      description: 'Penarikan perlengkapan buku gambar',
      recorder: 'Ibu Dewi',
      amount: 10000,
      isCredit: false,
      balanceAfter: 42000,
    ),
    const CashMutation(
      receiptNo: 'KM-2612-039',
      dateLabel: '14 Des 2026',
      timeLabel: '08.30 WIB',
      studentBookNo: '25-B11',
      studentName: 'Nadira Khairunnisa',
      group: 'Kelompok B',
      description: 'Setoran tabungan rutin Kelompok B',
      recorder: 'Ibu Neni',
      amount: 12000,
      isCredit: true,
      balanceAfter: 68000,
    ),
    const CashMutation(
      receiptNo: 'KM-2612-038',
      dateLabel: '12 Des 2026',
      timeLabel: '08.18 WIB',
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

  final List<SchoolAnnouncement> _announcements = const [
    SchoolAnnouncement(
      category: 'SURAT EDARAN UTAMA',
      dateLabel: '14 Des 2026',
      title: 'Pembagian Laporan Perkembangan & Libur Akhir Semester Ganjil',
      body:
          'Pembagian buku laporan perkembangan anak serta buku tabungan fisik dilaksanakan pada Sabtu, 20 Desember 2026 pukul 08.00 sampai 10.30 WIB di ruang kelas masing-masing. Kegiatan belajar semester genap dimulai Senin, 5 Januari 2027.',
      author: 'Ibu Dewi (Pengelola POS PAUD Tunas Ceria)',
      readInfo: 'Dibaca 22 dari 24 wali murid',
    ),
    SchoolAnnouncement(
      category: 'EDARAN KAS SEKOLAH',
      dateLabel: '10 Des 2026',
      title: 'Batas Akhir Penarikan Tabungan Semester Ganjil',
      body:
          'Wali murid yang membutuhkan penarikan dana tabungan untuk keperluan perlengkapan belajar semester baru dapat menghubungi wali kelas paling lambat Kamis, 18 Desember 2026 pukul 11.00 WIB.',
      author: 'Ibu Dewi (Pengelola POS PAUD Tunas Ceria)',
      readInfo: 'Dibaca 20 dari 24 wali murid',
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

  List<StudentBook> get students => List.unmodifiable(_students);
  List<CashMutation> get mutations => List.unmodifiable(_mutations);
  List<ParentNote> get notes => List.unmodifiable(_notes);
  List<SchoolAnnouncement> get announcements => List.unmodifiable(_announcements);
  List<AppUser> get users => List.unmodifiable(_users);
  SchoolSettings get settings => _settings;

  int get totalCashBalance =>
      _students.fold(0, (sum, item) => sum + item.balance);

  int get totalDeposits =>
      _mutations.where((m) => m.isCredit).fold(0, (sum, m) => sum + m.amount);

  int get totalWithdrawals =>
      _mutations.where((m) => !m.isCredit).fold(0, (sum, m) => sum + m.amount);

  int get activeParentCount => _students.where((s) => s.isParentActive).length;

  int get unreadNotesCount => _notes.where((n) => n.isUnread).length;

  StudentBook findStudent(String bookNo) {
    return _students.firstWhere((s) => s.bookNo == bookNo);
  }

  CashMutation recordDeposit({
    required String bookNo,
    required int amount,
    required String description,
    required String recorder,
  }) {
    if (amount <= 0) {
      throw ArgumentError('Nominal setoran harus lebih dari Rp 0.');
    }
    final index = _students.indexWhere((s) => s.bookNo == bookNo);
    if (index == -1) {
      throw ArgumentError('Buku tabungan $bookNo tidak ditemukan.');
    }
    final student = _students[index];
    final updated = student.copyWith(
      balance: student.balance + amount,
      totalDeposits: student.totalDeposits + amount,
    );
    _students[index] = updated;

    _receiptCounter++;
    final mutation = CashMutation(
      receiptNo: 'KM-2612-${_receiptCounter.toString().padLeft(3, '0')}',
      dateLabel: '16 Des 2026',
      timeLabel: 'Baru saja',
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
    notifyListeners();
    return mutation;
  }

  CashMutation recordWithdrawal({
    required String bookNo,
    required int amount,
    required String description,
    required String recorder,
  }) {
    if (amount <= 0) {
      throw ArgumentError('Nominal penarikan harus lebih dari Rp 0.');
    }
    final index = _students.indexWhere((s) => s.bookNo == bookNo);
    if (index == -1) {
      throw ArgumentError('Buku tabungan $bookNo tidak ditemukan.');
    }
    final student = _students[index];
    if (amount > student.balance) {
      throw ArgumentError(
        'Saldo ${student.name} tidak mencukupi (${formatRupiah(student.balance)}).',
      );
    }
    final updated = student.copyWith(
      balance: student.balance - amount,
      totalWithdrawals: student.totalWithdrawals + amount,
    );
    _students[index] = updated;

    _receiptCounter++;
    final mutation = CashMutation(
      receiptNo: 'KK-2612-${_receiptCounter.toString().padLeft(3, '0')}',
      dateLabel: '16 Des 2026',
      timeLabel: 'Baru saja',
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
    notifyListeners();
    return mutation;
  }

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
    notifyListeners();
    return updated;
  }

  void addTeacherAccount({
    required String name,
    required String groupName,
    required String phone,
  }) {
    if (name.trim().isEmpty || phone.trim().isEmpty) {
      throw ArgumentError('Nama lengkap dan nomor telepon guru wajib diisi.');
    }
    _users.insert(
      1,
      AppUser(
        name: name.trim(),
        roleLabel: 'Guru · Wali Kelas $groupName',
        role: UserRole.teacher,
        phone: phone.trim(),
        statusLabel: 'Menunggu masuk pertama',
        isPending: true,
      ),
    );
    notifyListeners();
  }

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
        isUnread: false,
      ),
    );
    notifyListeners();
  }

  void updateSchoolSettings(SchoolSettings next) {
    _settings = next;
    notifyListeners();
  }
}
