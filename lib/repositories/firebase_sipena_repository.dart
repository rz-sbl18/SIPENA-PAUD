import 'dart:async';

import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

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

  void _onListenError(Object error) {
    debugPrint('Listener Firestore gagal: $error');
  }

  /// Terbaru lebih dulu. Data yang tanggalnya belum terisi server dianggap terbaru.
  static int _newestFirst(DateTime? a, DateTime? b) {
    if (a == null && b == null) return 0;
    if (a == null) return -1;
    if (b == null) return 1;
    return b.compareTo(a);
  }

  /// Terlama lebih dulu. Data yang tanggalnya belum terisi server ditaruh paling akhir.
  static int _oldestFirst(DateTime? a, DateTime? b) => _newestFirst(b, a);

  void _startListeners() {
    // Hindari listener ganda bila sesi dimulai ulang (registrasi lalu masuk).
    dispose();

    final bookNo = _currentStudentBookNo;
    if (_currentUserProfile?.role == UserRole.parent) {
      // Wali murid hanya boleh membaca data anaknya sendiri (lihat firestore.rules),
      // jadi daftar siswa, pengguna, dan seluruh mutasi tidak boleh dipantau.
      if (bookNo != null && bookNo.isNotEmpty) {
        _subscriptions.add(
          _firestore.collection('students').doc(bookNo).snapshots().listen(
            (doc) {
              final data = doc.data();
              _students = data == null ? [] : [StudentBook.fromMap(data)];
              _notify();
            },
            onError: _onListenError,
          ),
        );

        // Diurutkan di sisi klien supaya tidak butuh indeks gabungan Firestore.
        _subscriptions.add(
          _firestore
              .collection('mutations')
              .where('studentBookNo', isEqualTo: bookNo)
              .snapshots()
              .listen(
            (snapshot) {
              _mutations = snapshot.docs
                  .map((doc) => CashMutation.fromMap(doc.data()))
                  .toList()
                ..sort((a, b) => _newestFirst(a.createdAt, b.createdAt));
              _notify();
            },
            onError: _onListenError,
          ),
        );

        _subscriptions.add(
          _firestore
              .collection('notes')
              .where('studentBookNo', isEqualTo: bookNo)
              .snapshots()
              .listen(
            (snapshot) {
              _notes = snapshot.docs
                  .map((doc) => ParentNote.fromMap(doc.data()))
                  .toList()
                ..sort((a, b) => _oldestFirst(a.createdAt, b.createdAt));
              _notify();
            },
            onError: _onListenError,
          ),
        );
      }
    } else {
      _subscriptions.add(
        _firestore.collection('students').snapshots().listen(
          (snapshot) {
            _students = snapshot.docs
                .map((doc) => StudentBook.fromMap(doc.data()))
                .toList(growable: false);
            _notify();
          },
          onError: _onListenError,
        ),
      );

      _subscriptions.add(
        _firestore
            .collection('mutations')
            .orderBy('createdAt', descending: true)
            .snapshots()
            .listen(
          (snapshot) {
            _mutations = snapshot.docs
                .map((doc) => CashMutation.fromMap(doc.data()))
                .toList(growable: false);
            _notify();
          },
          onError: _onListenError,
        ),
      );

      _subscriptions.add(
        _firestore
            .collection('notes')
            .orderBy('createdAt', descending: false)
            .snapshots()
            .listen(
          (snapshot) {
            _notes = snapshot.docs
                .map((doc) => ParentNote.fromMap(doc.data()))
                .toList(growable: false);
            _notify();
          },
          onError: _onListenError,
        ),
      );

      _subscriptions.add(
        _firestore.collection('users').snapshots().listen(
          (snapshot) {
            _users = snapshot.docs
                .map((doc) => AppUser.fromMap(doc.data(), uid: doc.id))
                .toList(growable: false);
            _notify();
          },
          onError: _onListenError,
        ),
      );
    }

    _subscriptions.add(
      _firestore
          .collection('announcements')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .listen(
        (snapshot) {
          _announcements = snapshot.docs
              .map((doc) => SchoolAnnouncement.fromMap(doc.data(), id: doc.id))
              .toList(growable: false);
          _notify();
        },
        onError: _onListenError,
      ),
    );

    _subscriptions.add(
      _firestore.collection('settings').doc('school').snapshots().listen(
        (doc) {
          if (doc.exists && doc.data() != null) {
            _settings = SchoolSettings.fromMap(doc.data()!);
            _notify();
          }
        },
        onError: _onListenError,
      ),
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
    final student = findStudent(bookNo);
    if (!student.isActive) {
      throw ArgumentError('${student.name} sudah nonaktif, transaksi ditolak.');
    }
    final mutation = CashMutation(
      receiptNo: generateReceiptNo('KM'),
      createdAt: DateTime.now(),
      studentBookNo: student.bookNo,
      studentName: student.name,
      group: student.group,
      description: description.trim().isEmpty
          ? 'Setoran tabungan kelas'
          : description.trim(),
      recorder: recorder,
      amount: amount,
      isCredit: true,
      balanceAfter: student.balance + amount,
    );

    // A1: ditunggu sampai server mengonfirmasi; kegagalan dilempar ke UI.
    final confirmedBalance = await _commitAtomicMutation(
      bookNo: bookNo,
      amount: amount,
      isCredit: true,
      mutation: mutation,
    );
    return mutation.copyWith(balanceAfter: confirmedBalance);
  }

  @override
  Future<CashMutation> recordWithdrawal({
    required String bookNo,
    required int amount,
    required String description,
    required String recorder,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Nominal penarikan harus lebih dari Rp 0.');
    }
    final student = findStudent(bookNo);
    if (!student.isActive) {
      throw ArgumentError('${student.name} sudah nonaktif, transaksi ditolak.');
    }
    if (amount > student.balance) {
      throw ArgumentError(
        'Saldo ${student.name} tidak mencukupi (${formatRupiah(student.balance)}).',
      );
    }
    if (_currentUserProfile?.role == UserRole.teacher &&
        amount > _settings.teacherWithdrawalLimit) {
      throw ArgumentError(
        'Penarikan oleh guru maksimal '
        '${formatRupiah(_settings.teacherWithdrawalLimit)} per transaksi. '
        'Minta admin yang mencatat penarikan ini.',
      );
    }
    final mutation = CashMutation(
      receiptNo: generateReceiptNo('KK'),
      createdAt: DateTime.now(),
      studentBookNo: student.bookNo,
      studentName: student.name,
      group: student.group,
      description: description.trim().isEmpty
          ? 'Penarikan keperluan siswa'
          : description.trim(),
      recorder: recorder,
      amount: amount,
      isCredit: false,
      balanceAfter: student.balance - amount,
    );

    // A1: ditunggu sampai server mengonfirmasi; kegagalan dilempar ke UI.
    final confirmedBalance = await _commitAtomicMutation(
      bookNo: bookNo,
      amount: amount,
      isCredit: false,
      mutation: mutation,
    );
    return mutation.copyWith(balanceAfter: confirmedBalance);
  }

  /// Transaksi atomik Cloud Firestore menggunakan [runTransaction] agar
  /// pembaruan saldo buku tabungan dan pencatatan mutasi tidak pernah selisih.
  /// Mengembalikan saldo akhir yang dikonfirmasi server.
  Future<int> _commitAtomicMutation({
    required String bookNo,
    required int amount,
    required bool isCredit,
    required CashMutation mutation,
  }) async {
    final studentRef = _firestore.collection('students').doc(bookNo);
    final mutationRef =
        _firestore.collection('mutations').doc(mutation.receiptNo);

    try {
      return await _firestore.runTransaction<int>((transaction) async {
      final snapshot = await transaction.get(studentRef);
      if (!snapshot.exists || snapshot.data() == null) {
        throw StateError('Buku tabungan $bookNo tidak ditemukan di Firestore.');
      }

      final current = StudentBook.fromMap(snapshot.data()!);
      if (!current.isActive) {
        throw StateError('Siswa sudah nonaktif, transaksi ditolak.');
      }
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
        return updatedBalance;
      });
    } on FirebaseException catch (e) {
      throw StateError(
        'Transaksi gagal tersimpan ke server (${e.code}). '
        'Periksa riwayat transaksi sebelum mencoba lagi.',
      );
    }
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
  Future<void> addTeacherAccount({
    required String name,
    required String groupName,
    required String phone,
    required String email,
  }) async {
    if (name.trim().isEmpty || phone.trim().isEmpty) {
      throw ArgumentError('Nama lengkap dan nomor telepon guru wajib diisi.');
    }
    final address = email.trim();
    if (!address.contains('@')) {
      throw ArgumentError('Email guru tidak valid.');
    }
    final user = AppUser(
      name: name.trim(),
      roleLabel: 'Guru · Wali Kelas $groupName',
      role: UserRole.teacher,
      phone: phone.trim(),
      statusLabel: 'Aktif',
      isPending: false,
    );

    // Aplikasi Firebase kedua, supaya admin tidak berganti menjadi akun baru.
    final app = await Firebase.initializeApp(
      name: 'pembuat-akun-${DateTime.now().microsecondsSinceEpoch}',
      options: Firebase.app().options,
    );
    try {
      final auth = FirebaseAuth.instanceFor(app: app);
      if (kIsWeb) await auth.setPersistence(Persistence.NONE);
      final credential = await auth.createUserWithEmailAndPassword(
        email: address,
        password: _randomPassword(),
      );
      try {
        await _firestore.collection('users').doc(credential.user!.uid).set({
          ...user.toMap(),
          'email': address,
        });
      } catch (_) {
        // Jangan sisakan akun login tanpa profil.
        await credential.user!.delete();
        rethrow;
      }
      try {
        await auth.sendPasswordResetEmail(email: address);
      } on FirebaseAuthException {
        throw StateError(
          'Akun dibuat, tetapi email gagal dikirim. Minta guru memakai '
          '"Lupa kata sandi" di layar masuk.',
        );
      }
      await auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw StateError(
        e.code == 'email-already-in-use'
            ? 'Email itu sudah dipakai akun lain.'
            : 'Akun guru gagal dibuat (${e.code}).',
      );
    } on FirebaseException catch (e) {
      throw StateError('Profil guru gagal disimpan (${e.code}).');
    } finally {
      await app.delete();
    }
  }

  String _randomPassword() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789';
    final random = Random.secure();
    final body = List.generate(24, (_) => chars[random.nextInt(chars.length)]);
    return '${body.join()}aA1!';
  }

  @override
  Future<void> removeTeacherAccount(String uid) async {
    final matches = _users.where((u) => u.uid == uid);
    if (matches.isEmpty || matches.first.role != UserRole.teacher) {
      throw ArgumentError('Akun guru tidak ditemukan.');
    }
    try {
      await _firestore.collection('users').doc(uid).delete();
    } on FirebaseException catch (e) {
      throw StateError('Akun guru gagal dihapus (${e.code}).');
    }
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
    // Daftar pengumuman diperbarui oleh listener snapshots, jadi tidak perlu
    // menambah ke _announcements secara manual.
    await _firestore.collection('announcements').add(announcement.toMap());
    return announcement;
  }

  @override
  Future<void> markNotesRead({
    required String studentBookNo,
    required bool readerIsParent,
  }) async {
    try {
      final unread = await _firestore
          .collection('notes')
          .where('studentBookNo', isEqualTo: studentBookNo)
          .where('isUnread', isEqualTo: true)
          .get();
      final batch = _firestore.batch();
      var count = 0;
      for (final doc in unread.docs) {
        if (ParentNote.fromMap(doc.data()).fromParent == readerIsParent) {
          continue;
        }
        batch.update(doc.reference, {'isUnread': false});
        // Satu batch Firestore dibatasi 500 operasi.
        if (++count == 500) break;
      }
      if (count > 0) await batch.commit();
    } on FirebaseException catch (e) {
      throw StateError('Gagal menandai catatan dibaca (${e.code}).');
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
    final current = findStudentOrNull(bookNo);
    if (current == null) {
      throw ArgumentError('Siswa dengan nomor buku $bookNo tidak ditemukan.');
    }
    final updated = current.copyWith(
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
    // Hanya field profil yang ditulis; saldo dan kode aktivasi tidak disentuh.
    final changes = <String, dynamic>{
      if (nis != null) 'nis': nis,
      if (name != null) 'name': name,
      if (group != null) 'group': group,
      if (guardianName != null) 'guardianName': guardianName,
      if (guardianRelation != null) 'guardianRelation': guardianRelation,
      if (phone != null) 'phone': phone,
      if (birthInfo != null) 'birthInfo': birthInfo,
      if (address != null) 'address': address,
      if (healthNote != null) 'healthNote': healthNote,
      if (isActive != null) 'isActive': isActive,
    };
    if (changes.isEmpty) return current;
    try {
      await _firestore.collection('students').doc(bookNo).update(changes);
    } on FirebaseException catch (e) {
      throw StateError(
          'Data siswa gagal tersimpan (${e.code}). Coba lagi.');
    }
    return updated;
  }

  @override
  Future<SchoolAnnouncement> updateAnnouncement({
    required String id,
    String? category,
    String? title,
    String? body,
  }) async {
    final current = _announcements.where((a) => a.id == id).firstOrNull;
    if (current == null) {
      throw ArgumentError('Pengumuman tidak ditemukan.');
    }
    final changes = <String, dynamic>{
      if (category != null) 'category': category,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
    };
    if (changes.isNotEmpty) {
      try {
        await _firestore.collection('announcements').doc(id).update(changes);
      } on FirebaseException catch (e) {
        throw StateError(
            'Pengumuman gagal tersimpan (${e.code}). Coba lagi.');
      }
    }
    return current.copyWith(category: category, title: title, body: body);
  }

  @override
  Future<void> deleteAnnouncement(String id) async {
    try {
      await _firestore.collection('announcements').doc(id).delete();
    } on FirebaseException catch (e) {
      throw StateError('Pengumuman gagal dihapus (${e.code}). Coba lagi.');
    }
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
      isUnread: true,
    );
    unawaited(_firestore.collection('notes').add(note.toMap()));
  }

  @override
  Future<void> updateSchoolSettings(SchoolSettings next) async {
    try {
      await _firestore
          .collection('settings')
          .doc('school')
          .set(next.toMap(), SetOptions(merge: true));
      _settings = next;
    } on FirebaseException catch (e) {
      throw StateError('Pengaturan gagal disimpan (${e.code}).');
    }
  }

  // --- Firebase Auth helpers ---

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      _authError = null;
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
    if (normalizedBookNo.isEmpty || normalizedCode.isEmpty) {
      throw ArgumentError('Nomor buku dan kode aktivasi sekolah wajib diisi.');
    }

    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    try {
      final uid = credential.user!.uid;
      final trimmedEmail = email.trim();
      final updatedPhone = phone.trim();
      final studentRef =
          _firestore.collection('students').doc(normalizedBookNo);

      // Kode aktivasi tidak dapat dibaca klien. Tiga dokumen ditulis dalam satu
      // batch dan firestore.rules mencocokkan kode di server. Bila kode salah,
      // sudah dipakai, atau buku tidak ada, tidak ada satu pun yang tersimpan.
      final batch = _firestore.batch();
      batch.set(_firestore.collection('users').doc(uid), {
        'name': 'Wali Murid ($normalizedBookNo)',
        'roleLabel': 'Wali Murid · $normalizedBookNo',
        'role': UserRole.parent.name,
        'phone': updatedPhone,
        'statusLabel': 'Aktif · Android Wali',
        'isPending': false,
        'studentBookNo': normalizedBookNo,
        'email': trimmedEmail,
        'activationCode': normalizedCode,
      });
      batch.update(studentRef, {
        'isParentActive': true,
        if (updatedPhone.isNotEmpty) 'phone': updatedPhone,
        'parentUid': uid,
        'parentEmail': trimmedEmail,
      });
      batch.update(
        _firestore.collection('activation_codes').doc(normalizedBookNo),
        {'isUsed': true},
      );
      await batch.commit();

      _currentUserProfile = AppUser(
        name: 'Wali Murid ($normalizedBookNo)',
        roleLabel: 'Wali Murid · $normalizedBookNo',
        role: UserRole.parent,
        phone: updatedPhone,
        statusLabel: 'Aktif · Android Wali',
        isPending: false,
      );
      _currentStudentBookNo = normalizedBookNo;

      final studentSnap = await studentRef.get();
      _startListeners();
      return StudentBook.fromMap(studentSnap.data()!);
    } catch (e) {
      try {
        await credential.user?.delete();
      } catch (_) {
        // Abaikan: galat asli lebih berguna bagi pengguna.
      }
      if (e is FirebaseException &&
          (e.code == 'permission-denied' || e.code == 'not-found')) {
        throw ArgumentError(
          'Nomor buku atau kode aktivasi tidak cocok, atau sudah dipakai.',
        );
      }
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
