import 'package:flutter_test/flutter_test.dart';
import 'package:sipena_paud/core/data/role_routing.dart';
import 'package:sipena_paud/models/user_role.dart';

void main() {
  group('pemilihan layar utama dari peran', () {
    test('wali murid selalu ke tampilan wali, selebar apa pun layar', () {
      expect(
        homeShellFor(role: UserRole.parent, isWide: true),
        HomeShell.parent,
      );
      expect(
        homeShellFor(role: UserRole.parent, isWide: false),
        HomeShell.parent,
      );
    });

    test('admin selalu ke meja kerja web, tidak jatuh ke tampilan guru', () {
      expect(homeShellFor(role: UserRole.admin, isWide: true), HomeShell.web);
      expect(homeShellFor(role: UserRole.admin, isWide: false), HomeShell.web);
    });

    test('guru ke web di layar lebar dan ke tampilan guru di layar sempit', () {
      expect(
        homeShellFor(role: UserRole.teacher, isWide: true),
        HomeShell.web,
      );
      expect(
        homeShellFor(role: UserRole.teacher, isWide: false),
        HomeShell.guruMobile,
      );
    });

    test('peran belum diketahui diperlakukan sebagai guru', () {
      expect(homeShellFor(role: null, isWide: true), HomeShell.web);
      expect(homeShellFor(role: null, isWide: false), HomeShell.guruMobile);
    });
  });
}
