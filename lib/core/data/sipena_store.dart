import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../models/app_user.dart';
import '../../models/cash_mutation.dart';
import '../../models/parent_note.dart';
import '../../models/school_announcement.dart';
import '../../models/user_role.dart';
import '../../models/school_settings.dart';
import '../../models/student_book.dart';
import '../../repositories/firebase_sipena_repository.dart';
import '../../repositories/sipena_repository.dart';

export '../../core/constants/formatters.dart';
export '../../models/app_user.dart';
export '../../models/cash_mutation.dart';
export '../../models/parent_note.dart';
export '../../models/school_announcement.dart';
export '../../models/school_settings.dart';
export '../../models/student_book.dart';
export '../../models/user_role.dart';

/// Facade ChangeNotifier tipis agar seluruh UI yang ada tetap otomatis
/// rebuild dan berjalan normal dengan data in-memory dari [SipenaRepository].
class SipenaStore extends ChangeNotifier {
  SipenaStore({SipenaRepository? repository})
      : _repository = repository ?? InMemorySipenaRepository() {
    if (_repository is FirebaseSipenaRepository) {
      _repository.attachListener(notifyListeners);
    }
  }

  final SipenaRepository _repository;

  bool get isFirebaseBacked => _repository is FirebaseSipenaRepository;

  User? get currentFirebaseUser => _repository is FirebaseSipenaRepository
      ? _repository.currentFirebaseUser
      : null;

  @override
  void dispose() {
    if (_repository is FirebaseSipenaRepository) {
      _repository.dispose();
    }
    super.dispose();
  }

  List<StudentBook> get students => _repository.students;
  List<CashMutation> get mutations => _repository.mutations;
  List<ParentNote> get notes => _repository.notes;
  List<SchoolAnnouncement> get announcements => _repository.announcements;
  List<AppUser> get users => _repository.users;
  SchoolSettings get settings => _repository.settings;

  int get totalCashBalance =>
      students.fold(0, (sum, item) => sum + item.balance);

  int get totalDeposits =>
      mutations.where((m) => m.isCredit).fold(0, (sum, m) => sum + m.amount);

  int get totalWithdrawals =>
      mutations.where((m) => !m.isCredit).fold(0, (sum, m) => sum + m.amount);

  int get activeParentCount => students.where((s) => s.isParentActive).length;

  int get unreadNotesCount =>
      notes.where((n) => n.isUnread && n.fromParent).length;

  StudentBook findStudent(String bookNo) => _repository.findStudent(bookNo);

  StudentBook? findStudentOrNull(String bookNo) =>
      _repository.findStudentOrNull(bookNo);

  String? get currentStudentBookNo => _repository is FirebaseSipenaRepository
      ? _repository.currentStudentBookNo
      : null;

  AuthSessionStatus get authStatus => _repository is FirebaseSipenaRepository
      ? _repository.authStatus
      : AuthSessionStatus.authenticated;

  AppUser? get currentUserProfile => _repository is FirebaseSipenaRepository
      ? _repository.currentUserProfile
      : null;

  String? get authError => _repository is FirebaseSipenaRepository
      ? _repository.authError
      : null;

  Future<CashMutation> recordDeposit({
    required String bookNo,
    required int amount,
    required String description,
    required String recorder,
  }) async {
    final mutation = await _repository.recordDeposit(
      bookNo: bookNo,
      amount: amount,
      description: description,
      recorder: recorder,
    );
    notifyListeners();
    return mutation;
  }

  Future<CashMutation> recordWithdrawal({
    required String bookNo,
    required int amount,
    required String description,
    required String recorder,
  }) async {
    final mutation = await _repository.recordWithdrawal(
      bookNo: bookNo,
      amount: amount,
      description: description,
      recorder: recorder,
    );
    notifyListeners();
    return mutation;
  }

  StudentBook activateParentAccount({
    required String bookNo,
    required String activationCode,
    required String phone,
    required String pin,
  }) {
    final updated = _repository.activateParentAccount(
      bookNo: bookNo,
      activationCode: activationCode,
      phone: phone,
      pin: pin,
    );
    notifyListeners();
    return updated;
  }

  Future<void> addTeacherAccount({
    required String name,
    required String groupName,
    required String phone,
    required String email,
  }) async {
    await _repository.addTeacherAccount(
      name: name,
      groupName: groupName,
      phone: phone,
      email: email,
    );
    notifyListeners();
  }

  Future<void> removeTeacherAccount(String uid) async {
    await _repository.removeTeacherAccount(uid);
    notifyListeners();
  }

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
    final student = await _repository.addStudent(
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
    notifyListeners();
    return student;
  }

  Future<SchoolAnnouncement> addAnnouncement({
    required String category,
    required String title,
    required String body,
    required String author,
  }) async {
    final announcement = await _repository.addAnnouncement(
      category: category,
      title: title,
      body: body,
      author: author,
    );
    notifyListeners();
    return announcement;
  }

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
    final student = await _repository.updateStudent(
      bookNo: bookNo,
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
    notifyListeners();
    return student;
  }

  Future<SchoolAnnouncement> updateAnnouncement({
    required String id,
    String? category,
    String? title,
    String? body,
  }) async {
    final announcement = await _repository.updateAnnouncement(
      id: id,
      category: category,
      title: title,
      body: body,
    );
    notifyListeners();
    return announcement;
  }

  Future<void> deleteAnnouncement(String id) async {
    await _repository.deleteAnnouncement(id);
    notifyListeners();
  }

  void sendParentReply({
    required String studentBookNo,
    required String sender,
    required String senderRole,
    required String body,
  }) {
    _repository.sendParentReply(
      studentBookNo: studentBookNo,
      sender: sender,
      senderRole: senderRole,
      body: body,
    );
    notifyListeners();
  }

  Future<void> markNotesRead({
    required String studentBookNo,
    required bool readerIsParent,
  }) async {
    await _repository.markNotesRead(
      studentBookNo: studentBookNo,
      readerIsParent: readerIsParent,
    );
    notifyListeners();
  }

  Future<void> updateSchoolSettings(SchoolSettings next) async {
    await _repository.updateSchoolSettings(next);
    notifyListeners();
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (_repository is FirebaseSipenaRepository) {
      await _repository.signInWithEmail(email: email, password: password);
      notifyListeners();
    }
  }

  Future<StudentBook> registerParentWithEmail({
    required String bookNo,
    required String activationCode,
    required String email,
    required String password,
    required String phone,
  }) async {
    if (_repository is FirebaseSipenaRepository) {
      final result = await _repository.registerParentWithEmail(
        bookNo: bookNo,
        activationCode: activationCode,
        email: email,
        password: password,
        phone: phone,
      );
      notifyListeners();
      return result;
    }
    return activateParentAccount(
      bookNo: bookNo,
      activationCode: activationCode,
      phone: phone,
      pin: '123456',
    );
  }

  Future<void> signOut() async {
    if (_repository is FirebaseSipenaRepository) {
      await _repository.signOut();
      notifyListeners();
    }
  }
}
