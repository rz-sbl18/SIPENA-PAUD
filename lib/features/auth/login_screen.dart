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

  Future<void> _showForgotPasswordDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _ForgotPasswordDialog(
        initialEmail: _emailController.text.trim(),
        isFirebaseBacked: widget.store.isFirebaseBacked,
        mapAuthError: (code, fallback) =>
            _mapAuthError(code, fallbackMessage: fallback),
      ),
    );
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
      backgroundColor: SipenaColors.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: SipenaColors.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: SipenaColors.border),
                      boxShadow: SipenaColors.softShadow,
                    ),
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
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _isLoading ? null : _showForgotPasswordDialog,
                      child: const Text('Lupa kata sandi?'),
                    ),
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
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'SIPENA PAUD · Sekretariat POS PAUD Tunas Ceria',
                    textAlign: TextAlign.center,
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

class _ForgotPasswordDialog extends StatefulWidget {
  const _ForgotPasswordDialog({
    required this.initialEmail,
    required this.isFirebaseBacked,
    required this.mapAuthError,
  });

  final String initialEmail;
  final bool isFirebaseBacked;
  final String Function(String code, String? fallbackMessage) mapAuthError;

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  late final TextEditingController _emailController;
  bool _isSending = false;
  String? _errorText;
  String? _successText;

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static const _neutralSuccessMessage =
      'Jika email terdaftar, tautan reset kata sandi telah dikirim. Periksa kotak masuk atau folder spam.';

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!widget.isFirebaseBacked) {
      setState(() {
        _errorText =
            'Fitur reset kata sandi hanya tersedia saat terhubung ke Firebase.';
        _successText = null;
      });
      return;
    }

    final email = _emailController.text.trim();
    if (email.isEmpty || !_emailRegex.hasMatch(email)) {
      setState(() {
        _errorText = 'Masukkan alamat email yang valid.';
        _successText = null;
      });
      return;
    }

    setState(() {
      _isSending = true;
      _errorText = null;
      _successText = null;
    });

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _successText = _neutralSuccessMessage;
      });
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        if (e.code == 'user-not-found') {
          _successText = _neutralSuccessMessage;
        } else {
          _errorText = widget.mapAuthError(e.code, e.message);
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _errorText = 'Gagal mengirim tautan reset: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: SipenaColors.surface,
      title: Text('Lupa Kata Sandi', style: SipenaTheme.headingStyle(17)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Masukkan email akun Anda untuk menerima tautan reset kata sandi.',
              style: TextStyle(fontSize: 12.5, color: SipenaColors.textSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              enabled: !_isSending,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'contoh@paud.sch.id',
                fillColor: SipenaColors.bg,
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorText!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: SipenaColors.error,
                ),
              ),
            ],
            if (_successText != null) ...[
              const SizedBox(height: 12),
              Text(
                _successText!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: SipenaColors.primary,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: _isSending ? null : () => Navigator.of(context).pop(),
          child: const Text('Tutup'),
        ),
        FilledButton(
          onPressed: _isSending ? null : _submit,
          child: _isSending
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: SipenaColors.surface,
                  ),
                )
              : const Text('Kirim Tautan'),
        ),
      ],
    );
  }
}
