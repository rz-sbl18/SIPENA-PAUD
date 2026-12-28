import 'package:firebase_auth/firebase_auth.dart';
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
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _errorText;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signInWithEmail() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _errorText = 'Email dan kata sandi wajib diisi.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    try {
      await widget.store.signInWithEmail(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _errorText = _mapAuthError(e.code, fallbackMessage: e.message));
    } on StateError catch (e) {
      if (!mounted) return;
      setState(() => _errorText = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorText = 'Gagal masuk: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _mapAuthError(String code, {String? fallbackMessage}) {
    return switch (code) {
      'user-not-found' || 'invalid-credential' =>
        'Email atau kata sandi tidak sesuai.',
      'wrong-password' => 'Kata sandi salah.',
      'invalid-email' => 'Format email tidak valid.',
      'user-disabled' => 'Akun ini telah dinonaktifkan.',
      'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi nanti.',
      _ => fallbackMessage ?? 'Autentikasi gagal ($code).',
    };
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
                    'Email Terdaftar',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: SipenaColors.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    enabled: !_isLoading,
                    style: SipenaTheme.tabularStyle(
                      size: 13.5,
                      weight: FontWeight.w500,
                    ),
                    decoration: const InputDecoration(
                      fillColor: SipenaColors.bg,
                      hintText: 'contoh: wali@paudtunasceria.id',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Kata Sandi',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: SipenaColors.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    enabled: !_isLoading,
                    decoration: const InputDecoration(
                      fillColor: SipenaColors.bg,
                      hintText: 'Masukkan kata sandi',
                    ),
                  ),
                  if (_errorText != null || widget.store.authError != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: SipenaColors.errorBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _errorText ?? widget.store.authError!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: SipenaColors.error,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _isLoading ? null : _signInWithEmail,
                    child: _isLoading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: SipenaColors.surface,
                            ),
                          )
                        : const Text('Masuk dengan Email'),
                  ),
                  if (!widget.store.isFirebaseBacked) ...[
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
                  ],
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
