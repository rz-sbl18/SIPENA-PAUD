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

  factory SchoolSettings.fromMap(Map<String, dynamic> map) {
    return SchoolSettings(
      schoolName: (map['schoolName'] ?? 'POS PAUD Tunas Ceria') as String,
      npsn: (map['npsn'] ?? '69984210') as String,
      academicYear:
          (map['academicYear'] ?? '2026/2027 (Semester Ganjil)') as String,
      address: (map['address'] ?? '') as String,
      minDeposit: ((map['minDeposit'] ?? 5000) as num).toInt(),
      teacherWithdrawalLimit:
          ((map['teacherWithdrawalLimit'] ?? 50000) as num).toInt(),
      allowParentSelfRegistration:
          (map['allowParentSelfRegistration'] ?? true) as bool,
      notifyOnMutation: (map['notifyOnMutation'] ?? true) as bool,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'schoolName': schoolName,
      'npsn': npsn,
      'academicYear': academicYear,
      'address': address,
      'minDeposit': minDeposit,
      'teacherWithdrawalLimit': teacherWithdrawalLimit,
      'allowParentSelfRegistration': allowParentSelfRegistration,
      'notifyOnMutation': notifyOnMutation,
    };
  }
}
