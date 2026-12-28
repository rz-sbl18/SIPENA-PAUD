import '../../models/user_role.dart';

/// Layar utama yang dibuka setelah masuk.
enum HomeShell { parent, web, guruMobile }

/// Menentukan layar utama dari peran akun. Peran selalu menang atas lebar
/// layar:
/// - wali murid selalu ke tampilan wali;
/// - admin selalu ke meja kerja web, karena fitur admin hanya ada di sana;
/// - guru ke meja kerja web bila layar lebar, atau ke tampilan guru mobile
///   bila layar sempit.
/// Peran yang belum diketahui diperlakukan sebagai guru (hak paling kecil).
HomeShell homeShellFor({required UserRole? role, required bool isWide}) {
  switch (role) {
    case UserRole.parent:
      return HomeShell.parent;
    case UserRole.admin:
      return HomeShell.web;
    case UserRole.teacher:
    case null:
      return isWide ? HomeShell.web : HomeShell.guruMobile;
  }
}
