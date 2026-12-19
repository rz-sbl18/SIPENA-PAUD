import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'core/data/sipena_store.dart';
import 'core/theme/sipena_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/mobile/guru_shell.dart';
import 'features/mobile/parent_shell.dart';
import 'features/web/web_shell.dart';
import 'firebase_options.dart';
import 'repositories/firebase_sipena_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(SipenaApp(store: SipenaStore(repository: FirebaseSipenaRepository())));
}

class SipenaApp extends StatelessWidget {
  const SipenaApp({super.key, required this.store});

  final SipenaStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SIPENA PAUD',
      debugShowCheckedModeBanner: false,
      theme: SipenaTheme.light(),
      home: _ResponsiveRoot(store: store),
    );
  }
}

enum _AppMode { auto, mobileLogin, mobileParent, mobileGuru, webDesk }

class _ResponsiveRoot extends StatefulWidget {
  const _ResponsiveRoot({required this.store});

  final SipenaStore store;

  @override
  State<_ResponsiveRoot> createState() => _ResponsiveRootState();
}

class _ResponsiveRootState extends State<_ResponsiveRoot> {
  _AppMode _mode = _AppMode.auto;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        final resolved = switch (_mode) {
          _AppMode.auto => isWide ? _AppMode.webDesk : _AppMode.mobileLogin,
          _ => _mode,
        };

        return switch (resolved) {
          _AppMode.webDesk => WebShell(
              store: widget.store,
              onLogoutToMobile: () =>
                  setState(() => _mode = _AppMode.mobileLogin),
            ),
          _AppMode.mobileParent => ParentShell(
              store: widget.store,
              onLogout: () => setState(() => _mode = _AppMode.mobileLogin),
            ),
          _AppMode.mobileGuru => GuruShell(
              store: widget.store,
              onLogout: () => setState(() => _mode = _AppMode.mobileLogin),
            ),
          _AppMode.mobileLogin || _AppMode.auto => LoginScreen(
              store: widget.store,
              onEnterParent: () =>
                  setState(() => _mode = _AppMode.mobileParent),
              onEnterGuru: () => setState(() => _mode = _AppMode.mobileGuru),
              onOpenWebDesk: isWide
                  ? () => setState(() => _mode = _AppMode.webDesk)
                  : null,
            ),
        };
      },
    );
  }
}
