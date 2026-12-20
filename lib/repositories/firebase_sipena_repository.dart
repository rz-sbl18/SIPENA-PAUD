import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/formatters.dart';
import '../core/data/student_identifiers.dart';
import '../models/app_user.dart';
import '../models/cash_mutation.dart';
import '../models/parent_note.dart';
import '../models/school_announcement.dart';
import '../models/school_settings.dart';
import '../models/student_book.dart';
import '../models/user_role.dart';
import 'sipena_repository.dart';

/// Implementasi [SipenaRepository] berbasis Cloud Firestore & Firebase Auth.
/// Memelihara cache lokal dari stream Firestore agar getter sinkron pada UI
/// tetap bekerja reaktif melalui [onDataChanged].
class FirebaseSipenaRepository implements SipenaRepository {
  FirebaseSipenaRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance {
    final user = _auth.currentUser;
    if (user != null) {
      _authStatus = AuthSessionStatus.loading;
      unawaited(_restoreSession(user.uid));
    }
  }

  AuthSessionStatus _authStatus = AuthSessionStatus.unauthenticated;
  AppUser? _currentUserProfile;
  String? _authError;

  AuthSessionStatus get authStatus => _authStatus;
  AppUser? get currentUserProfile => _currentUserProfile;
  String? get authError => _authError;

  Future<void> _restoreSession(String uid) async {
    try {
      final userSnap = await _firestore.collection('users').doc(uid).get();
      final data = userSnap.data();
      final role = data?['role'] as String?;
      const validRoles = {'admin', 'teacher', 'parent'};
      if (!userSnap.exists || data == null || role == null || !validRoles.contains(role)) {
        await _auth.signOut();
        _authStatus = AuthSessionStatus.unauthenticated;
        _authError = 'Profil pengguna belum terdaftar atau peran tidak valid. Hubungi admin sekolah.';
        _notify();
        return;
      }
      _currentUserProfile = AppUser.fromMap(data);
      _currentStudentBookNo = data['studentBookNo'] as String?;
      _authStatus = AuthSessionStatus.authenticated;
      _authError = null;
      _startListeners();
      _notify();
    } catch (e) {
      await _auth.signOut();
      _authStatus = AuthSessionStatus.unauthenticated;
      _authError = 'Gagal memuat profil pengguna: $e';
      _notify();
    }
  }

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  VoidCallback? _onDataChanged;

  final List<StreamSubscription<dynamic>> _subscriptions = [];

  List<StudentBook> _students = [];
  List<CashMutation> _mutations = [];
  List<ParentNote> _notes = [];
  List<SchoolAnnouncement> _announcements = [];
  List<AppUser> _users = [];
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

  void attachListener(VoidCallback onDataChanged) {
    _onDataChanged = onDataChanged;
  }

  void _notify() {
    _onDataChanged?.call();
  }

  void _startListeners() {
    _subscriptions.add(
      _firestore.collection('students').snapshots().listen((snapshot) {
        _students = snapshot.docs
            .map((doc) => StudentBook.fromMap(doc.data()))
            .toList(growable: false);
        _notify();
      }),
    );

    _subscriptions.add(
      _firestore
          .collection('mutations')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .listen((snapshot) {
        _mutations = snapshot.docs
            .map((doc) => CashMutation.fromMap(doc.data()))
            .toList(growable: false);
        _notify();
      }),
    );

    _subscriptions.add(
      _firestore
          .collection('notes')
          .orderBy('createdAt', descending: false)
          .snapshots()
          .listen((snapshot) {
        _notes = snapshot.docs
            .map((doc) => ParentNote.fromMap(doc.data()))
            .toList(growable: false);
        _notify();
      }),
    );

    _subscriptions.add(
      _firestore
          .collection('announcements')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .listen((snapshot) {
        _announcements = snapshot.docs
            .map((doc) => SchoolAnnouncement.fromMap(doc.data()))
            .toList(growable: false);
        _notify();
      }),
    );

    _subscriptions.add(
      _firestore.collection('users').snapshots().listen((snapshot) {
        _users = snapshot.docs
            .map((doc) => AppUser.fromMap(doc.data()))
            .toList(growable: false);
        _notify();
      }),
    );

    _subscriptions.add(
      _firestore.collection('settings').doc('school').snapshots().listen((doc) {
        if (doc.exists && doc.data() != null) {
          _settings = SchoolSettings.fromMap(doc.data()!);
          _notify();
        }
      }),
    );
  }

  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
  }

  User? get currentFirebaseUser => _auth.currentUser;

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
    final found = findStudentOrNull(bookNo);
    if (found == null) {
      throw StateError('Buku tabungan $bookNo tidak ditemukan.');
    }
    return found;
  }

  @override
  StudentBook? findStudentOrNull(String bookNo) {
    for (final s in _students) {
      if (s.bookNo == bookNo) return s;
    }
    return null;
  }

  String? _currentStudentBookNo;
  String? get currentStudentBookNo => _currentStudentBookNo;

  String _generateReceiptNo(String prefix) {
    final now = DateTime.now();
    final suffix = (now.millisecondsSinceEpoch % 100000).toString().padLeft(5, '0');
    return '$prefix-${now.year.toString().substring(2)}${now.month.toString().padLeft(2, '0')}-$suffix';
  }

  @override
  CashMutation recordDeposit({
    required String bookNo,
    required int amount,
    required String description,
    required String recorder,
  }) {
    if (amount <= 0) {
      throw ArgumentError('Nominal setoran harus lebih dari Rp 0.');
    }
    final student = findStudent(bookNo);
    final receiptNo = _generateReceiptNo('KM');
    final nextBalance = student.balance + amount;
    final mutation = CashMutation(
      receiptNo: receiptNo,
      dateLabel: 'Hari ini',
      timeLabel: 'Baru saja',
      studentBookNo: student.bookNo,
      studentName: student.name,
      group: student.group,
      description: description.trim().isEmpty
          ? 'Setoran tabungan kelas'
          : description.trim(),
      recorder: recorder,
      amount: amount,
      isCredit: true,
      balanceAfter: nextBalance,
    );

    unawaited(_commitAtomicMutation(
      bookNo: bookNo,
      amount: amount,
      isCredit: true,
      mutation: mutation,
    ));

    return mutation;
  }

  @override
  CashMutation recordWithdrawal({
    required String bookNo,
    required int amount,
    required String description,
    required String recorder,
  }) {
    if (amount <= 0) {
      throw ArgumentError('Nominal penarikan harus lebih dari Rp 0.');
    }
    final student = findStudent(bookNo);
    if (amount > student.balance) {
      throw ArgumentError(
        'Saldo ${student.name} tidak mencukupi (${formatRupiah(student.balance)}).',
      );
    }
    final receiptNo = _generateReceiptNo('KK');
    final nextBalance = student.balance - amount;
    final mutation = CashMutation(
      receiptNo: receiptNo,
      dateLabel: 'Hari ini',
      timeLabel: 'Baru saja',
      studentBookNo: student.bookNo,
      studentName: student.name,
      group: student.group,
      description: description.trim().isEmpty
          ? 'Penarikan keperluan siswa'
          : description.trim(),
      recorder: recorder,
      amount: amount,
      isCredit: false,
      balanceAfter: nextBalance,
    );

    unawaited(_commitAtomicMutation(
      bookNo: bookNo,
      amount: amount,
      isCredit: false,
      mutation: mutation,
    ));

    return mutation;
  }

  /// Transaksi atomik Cloud Firestore menggunakan [runTransaction] agar
  /// pembaruan saldo buku tabungan dan pencatatan mutasi tidak pernah selisih.
  Future<void> _commitAtomicMutation({
    required String bookNo,
    required int amount,
    required bool isCredit,
    required CashMutation mutation,
  }) async {
    final studentRef = _firestore.collection('students').doc(bookNo);
    final mutationRef =
        _firestore.collection('mutations').doc(mutation.receiptNo);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(studentRef);
      if (!snapshot.exists || snapshot.data() == null) {
        throw StateError('Buku tabungan $bookNo tidak ditemukan di Firestore.');
      }

      final current = StudentBook.fromMap(snapshot.data()!);
      if (!isCredit && amount > current.balance) {
        throw StateError(
          'Saldo ${current.name} tidak mencukupi (${formatRupiah(current.balance)}).',
        );
      }

      final updatedBalance =
          isCredit ? current.balance + amount : current.balance - amount;
      final updatedDeposits =
          isCredit ? current.totalDeposits + amount : current.totalDeposits;
      final updatedWithdrawals = !isCredit
          ? current.totalWithdrawals + amount
          : current.totalWithdrawals;

      transaction.update(studentRef, {
        'balance': updatedBalance,
        'totalDeposits': updatedDeposits,
        'totalWithdrawals': updatedWithdrawals,
      });

      transaction.set(mutationRef, {
        ...mutation.toMap(),
        'balanceAfter': updatedBalance,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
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

    unawaited(
      _firestore.collection('students').doc(updated.bookNo).update({
        'isParentActive': true,
        'phone': updated.phone,
      }),
    );

    return updated;
  }

  @override
  void addTeacherAccount({
    required String name,
    required String groupName,
    required String phone,
  }) {
    if (name.trim().isEmpty || phone.trim().isEmpty) {
      throw ArgumentError('Nama lengkap dan nomor telepon guru wajib diisi.');
    }
    final user = AppUser(
      name: name.trim(),
      roleLabel: 'Guru · Wali Kelas $groupName',
      role: UserRole.teacher,
      phone: phone.trim(),
      statusLabel: 'Menunggu masuk pertama',
      isPending: true,
    );
    unawaited(_firestore.collection('users').add(user.toMap()));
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
    final taken = _students.map((s) => s.bookNo).toList();
    final year = DateTime.now().year;

    // Cache lokal bisa tertinggal dari server, jadi bentrok nomor buku
    // dideteksi di dalam transaksi lalu dicoba lagi dengan nomor berikutnya.
    for (var attempt = 0; attempt < 5; attempt++) {
      final student = newStudentBook(
        bookNo: nextBookNo(existing: taken, group: group, year: year),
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
      final studentRef = _firestore.collection('students').doc(student.bookNo);
      final codeRef =
          _firestore.collection('activation_codes').doc(student.bookNo);

      final created = await _firestore.runTransaction<bool>((transaction) async {
        final existing = await transaction.get(studentRef);
        if (existing.exists) return false;
        transaction.set(studentRef, student.toMap());
        transaction.set(codeRef, {
          'activationCode': student.activationCode,
          'isUsed': false,
        });
        return true;
      });

      if (created) return student;
      taken.add(student.bookNo);
    }
    throw StateError('Gagal menerbitkan nomor buku unik. Coba lagi.');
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
    final note = ParentNote(
      studentBookNo: student.bookNo,
      studentName: student.name,
      group: student.group,
      sender: sender,
      senderRole: senderRole,
      timeLabel: 'Baru saja',
      body: body.trim(),
      isUnread: false,
    );
    unawaited(_firestore.collection('notes').add(note.toMap()));
  }

  @override
  void updateSchoolSettings(SchoolSettings next) {
    _settings = next;
    unawaited(
      _firestore
          .collection('settings')
          .doc('school')
          .set(next.toMap(), SetOptions(merge: true)),
    );
  }

  // --- Firebase Auth helpers ---

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _authStatus = AuthSessionStatus.loading;
    _authError = null;
    _notify();

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = credential.user?.uid;
      if (uid == null) {
        await _auth.signOut();
        _authStatus = AuthSessionStatus.unauthenticated;
        _notify();
        throw FirebaseAuthException(
          code: 'invalid-profile',
          message: 'Akun tidak valid.',
        );
      }

      final userSnap = await _firestore.collection('users').doc(uid).get();
      final data = userSnap.data();
      final role = data?['role'] as String?;
      const validRoles = {'admin', 'teacher', 'parent'};
      if (!userSnap.exists || data == null || role == null || !validRoles.contains(role)) {
        await _auth.signOut();
        _authStatus = AuthSessionStatus.unauthenticated;
        _notify();
        throw FirebaseAuthException(
          code: 'invalid-profile',
          message: 'Profil pengguna belum terdaftar atau peran tidak valid. Hubungi admin sekolah.',
        );
      }

      _currentUserProfile = AppUser.fromMap(data);
      _currentStudentBookNo = data['studentBookNo'] as String?;
      _authStatus = AuthSessionStatus.authenticated;
      _authError = null;
      _startListeners();
      _notify();
      return credential;
    } catch (e) {
      if (_auth.currentUser == null) {
        _authStatus = AuthSessionStatus.unauthenticated;
      }
      _notify();
      rethrow;
    }
  }

  Future<StudentBook> registerParentWithEmail({
    required String bookNo,
    required String activationCode,
    required String email,
    required String password,
    required String phone,
  }) async {
    final normalizedBookNo = bookNo.trim().toUpperCase();
    final normalizedCode = activationCode.trim().toUpperCase();

    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    try {
      final codeRef =
          _firestore.collection('activation_codes').doc(normalizedBookNo);
      final codeDoc = await codeRef.get();
      if (!codeDoc.exists || codeDoc.data() == null) {
        throw ArgumentError(
          'Nomor buku tabungan $normalizedBookNo tidak ditemukan.',
        );
      }

      final codeData = codeDoc.data()!;
      final expectedCode =
          (codeData['activationCode'] ?? '').toString().toUpperCase();
      final isUsed = (codeData['isUsed'] ?? false) as bool;
      if (isUsed) {
        throw ArgumentError('Kode aktivasi untuk buku ini sudah digunakan.');
      }
      if (expectedCode != normalizedCode) {
        throw ArgumentError('Kode aktivasi sekolah tidak cocok.');
      }

      final uid = credential.user!.uid;
      final updatedPhone = phone.trim();

      await _firestore.collection('users').doc(uid).set({
        'name': 'Wali Murid ($normalizedBookNo)',
        'roleLabel': 'Wali Murid · $normalizedBookNo',
        'role': UserRole.parent.name,
        'phone': updatedPhone,
        'statusLabel': 'Aktif · Android Wali',
        'isPending': false,
        'studentBookNo': normalizedBookNo,
        'email': email.trim(),
      });

      final studentRef =
          _firestore.collection('students').doc(normalizedBookNo);
      await studentRef.update({
        'isParentActive': true,
        if (updatedPhone.isNotEmpty) 'phone': updatedPhone,
        'parentUid': uid,
        'parentEmail': email.trim(),
      });

      await codeRef.update({'isUsed': true});

      final studentSnap = await studentRef.get();
      _startListeners();
      return StudentBook.fromMap(studentSnap.data()!);
    } catch (e) {
      await credential.user?.delete();
      rethrow;
    }
  }

  Future<void> signOut() async {
    dispose();
    _students = [];
    _mutations = [];
    _notes = [];
    _announcements = [];
    _users = [];
    _currentUserProfile = null;
    _currentStudentBookNo = null;
    _authStatus = AuthSessionStatus.unauthenticated;
    _authError = null;
    await _auth.signOut();
    _notify();
  }
}
