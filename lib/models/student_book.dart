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
    this.isActive = true,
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
  // false = siswa nonaktif (sudah keluar); data dan saldo tetap tersimpan.
  final bool isActive;

  StudentBook copyWith({
    String? nis,
    String? name,
    String? group,
    String? guardianName,
    String? guardianRelation,
    String? phone,
    String? birthInfo,
    String? address,
    String? healthNote,
    bool? isParentActive,
    int? balance,
    int? totalDeposits,
    int? totalWithdrawals,
    bool? isActive,
  }) {
    return StudentBook(
      bookNo: bookNo,
      nis: nis ?? this.nis,
      name: name ?? this.name,
      group: group ?? this.group,
      guardianName: guardianName ?? this.guardianName,
      guardianRelation: guardianRelation ?? this.guardianRelation,
      phone: phone ?? this.phone,
      birthInfo: birthInfo ?? this.birthInfo,
      address: address ?? this.address,
      healthNote: healthNote ?? this.healthNote,
      activationCode: activationCode,
      isParentActive: isParentActive ?? this.isParentActive,
      balance: balance ?? this.balance,
      totalDeposits: totalDeposits ?? this.totalDeposits,
      totalWithdrawals: totalWithdrawals ?? this.totalWithdrawals,
      isActive: isActive ?? this.isActive,
    );
  }

  factory StudentBook.fromMap(Map<String, dynamic> map) {
    return StudentBook(
      bookNo: (map['bookNo'] ?? '') as String,
      nis: (map['nis'] ?? '') as String,
      name: (map['name'] ?? '') as String,
      group: (map['group'] ?? '') as String,
      guardianName: (map['guardianName'] ?? '') as String,
      guardianRelation: (map['guardianRelation'] ?? '') as String,
      phone: (map['phone'] ?? '') as String,
      birthInfo: (map['birthInfo'] ?? '') as String,
      address: (map['address'] ?? '') as String,
      healthNote: (map['healthNote'] ?? '') as String,
      activationCode: (map['activationCode'] ?? '') as String,
      isParentActive: (map['isParentActive'] ?? false) as bool,
      balance: ((map['balance'] ?? 0) as num).toInt(),
      totalDeposits: ((map['totalDeposits'] ?? 0) as num).toInt(),
      totalWithdrawals: ((map['totalWithdrawals'] ?? 0) as num).toInt(),
      isActive: (map['isActive'] ?? true) as bool,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookNo': bookNo,
      'nis': nis,
      'name': name,
      'group': group,
      'guardianName': guardianName,
      'guardianRelation': guardianRelation,
      'phone': phone,
      'birthInfo': birthInfo,
      'address': address,
      'healthNote': healthNote,
      'activationCode': activationCode,
      'isParentActive': isParentActive,
      'balance': balance,
      'totalDeposits': totalDeposits,
      'totalWithdrawals': totalWithdrawals,
      'isActive': isActive,
    };
  }
}
