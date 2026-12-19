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
