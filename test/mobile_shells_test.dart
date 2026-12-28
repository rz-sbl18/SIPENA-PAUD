import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sipena_paud/core/data/sipena_store.dart';
import 'package:sipena_paud/core/theme/sipena_theme.dart';
import 'package:sipena_paud/features/mobile/guru_shell.dart';
import 'package:sipena_paud/features/mobile/parent_shell.dart';

void main() {
  group('Mobile shells smoke tests (mode memori)', () {
    testWidgets('GuruShell merender fallback nama Guru di ukuran HP', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: SipenaTheme.light(),
          home: GuruShell(
            store: SipenaStore(),
            onLogout: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Guru'), findsOneWidget);
    });

    testWidgets('ParentShell merender Saldo Buku Tabungan di ukuran HP', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: SipenaTheme.light(),
          home: ParentShell(
            store: SipenaStore(),
            onLogout: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Saldo Buku Tabungan'), findsOneWidget);
    });
  });
}
