import 'user_role.dart';

class AppUser {
  const AppUser({
    required this.name,
    required this.roleLabel,
    required this.role,
    required this.phone,
    required this.statusLabel,
    required this.isPending,
    this.uid = '',
  });

  final String name;
  final String roleLabel;
  final UserRole role;
  final String phone;
  final String statusLabel;
  final bool isPending;
  // ID dokumen `users`; kosong untuk data contoh.
  final String uid;

  AppUser copyWith({String? statusLabel, bool? isPending, String? phone}) {
    return AppUser(
      name: name,
      roleLabel: roleLabel,
      role: role,
      phone: phone ?? this.phone,
      statusLabel: statusLabel ?? this.statusLabel,
      isPending: isPending ?? this.isPending,
      uid: uid,
    );
  }

  factory AppUser.fromMap(Map<String, dynamic> map, {String uid = ''}) {
    final roleName = (map['role'] ?? 'parent') as String;
    final parsedRole = UserRole.values.firstWhere(
      (r) => r.name == roleName,
      orElse: () => UserRole.parent,
    );
    return AppUser(
      name: (map['name'] ?? '') as String,
      roleLabel: (map['roleLabel'] ?? '') as String,
      role: parsedRole,
      phone: (map['phone'] ?? '') as String,
      statusLabel: (map['statusLabel'] ?? '') as String,
      isPending: (map['isPending'] ?? false) as bool,
      uid: uid,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'roleLabel': roleLabel,
      'role': role.name,
      'phone': phone,
      'statusLabel': statusLabel,
      'isPending': isPending,
    };
  }
}
