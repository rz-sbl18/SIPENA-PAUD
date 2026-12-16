import 'package:flutter/material.dart';
import '../../core/data/sipena_store.dart';
import '../../core/theme/sipena_theme.dart';
import 'parent_register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.store,
    required this.onEnterParent,
    required this.onEnterGuru,
    this.onOpenWebDesk,
  });

  final SipenaStore store;
  final VoidCallback onEnterParent;
  final VoidCallback onEnterGuru;
  final VoidCallback? onOpenWebDesk;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController(text: '0812-2345-6789');
  final _pinController = TextEditingController(text: '123456');

  @override
  void dispose() {
    _phoneController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SipenaColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.store.settings.schoolName.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: SipenaColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Buku Tabungan & Penghubung Siswa',
                    style: SipenaTheme.headingStyle(24),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Catatan mutasi tabungan harian dan komunikasi kegiatan kelas Tahun Ajaran ${widget.store.settings.academicYear}.',
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: SipenaColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Divider(),
                  const SizedBox(height: 18),
                  const Text(
                    'Nomor Telepon Terdaftar',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: SipenaColors.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    style: SipenaTheme.tabularStyle(
                      size: 13.5,
                      weight: FontWeight.w500,
                    ),
                    decoration: const InputDecoration(
                      fillColor: SipenaColors.bg,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'PIN Buku (6 Angka)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: SipenaColors.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _pinController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    decoration: const InputDecoration(
                      fillColor: SipenaColors.bg,
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'AKSES SIMULASI PERAN',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: SipenaColors.muted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: widget.onEnterParent,
                    child: const Text('Masuk sebagai Wali Murid (Siti Aminah)'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: widget.onEnterGuru,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: SipenaColors.primaryLight,
                      side: const BorderSide(color: SipenaColors.primary),
                      foregroundColor: SipenaColors.primary,
                    ),
                    child: const Text('Masuk sebagai Guru Kelas (Ibu Neni)'),
                  ),
                  const SizedBox(height: 18),
                  const Divider(),
                  const SizedBox(height: 14),
                  const Text(
                    'AKTIVASI AKUN WALI MURID BARU',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: SipenaColors.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ParentRegisterScreen(
                            store: widget.store,
                            onActivatedHome: () {
                              Navigator.of(context).pop();
                              widget.onEnterParent();
                            },
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: SipenaColors.accentLight,
                      side: const BorderSide(color: SipenaColors.accent),
                      foregroundColor: SipenaColors.accent,
                    ),
                    child: const Text('Registrasi Akun Wali Murid'),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Khusus orang tua siswa dengan kode buku sekolah. Akun guru didaftarkan oleh pengelola di Web.',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.4,
                      color: SipenaColors.muted,
                    ),
                  ),
                  if (widget.onOpenWebDesk != null) ...[
                    const SizedBox(height: 14),
                    TextButton(
                      onPressed: widget.onOpenWebDesk,
                      child: const Text('Buka Meja Web Pengelola'),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Text(
                    'SIPENA PAUD · Sekretariat POS PAUD Tunas Ceria',
                    style: TextStyle(fontSize: 11, color: SipenaColors.muted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
