import 'user_role.dart';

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
