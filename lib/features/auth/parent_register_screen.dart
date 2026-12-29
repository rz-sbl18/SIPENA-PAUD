import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/data/sipena_store.dart';
import '../../core/theme/sipena_theme.dart';
import '../../core/widgets/ledger_widgets.dart';

class ParentRegisterScreen extends StatefulWidget {
  const ParentRegisterScreen({
    super.key,
    required this.store,
    required this.onActivatedHome,
  });

  final SipenaStore store;
  final VoidCallback onActivatedHome;

  @override
  State<ParentRegisterScreen> createState() => _ParentRegisterScreenState();
}

class _ParentRegisterScreenState extends State<ParentRegisterScreen> {
  final _bookController = TextEditingController(text: '25-A09');
  final _codeController = TextEditingController(text: 'TC-8841');
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController(text: '0813-2209-4418');
  final _pinController = TextEditingController();
  final _pinConfirmController = TextEditingController();

  StudentBook? _activatedStudent;
  String? _errorText;
  bool _isLoading = false;

  @override
  void dispose() {
    _bookController.dispose();
    _codeController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _pinController.dispose();
    _pinConfirmController.dispose();
    super.dispose();
  }

  StudentBook? _findMatchingStudent() {
    final book = _bookController.text.trim().toUpperCase();
    final code = _codeController.text.trim().toUpperCase();
    for (final s in widget.store.students) {
      if (s.bookNo.toUpperCase() == book &&
          s.activationCode.toUpperCase() == code) {
        return s;
      }
    }
    return null;
  }

  Future<void> _submit() async {
    final password = _pinController.text.trim();
    if (password != _pinConfirmController.text.trim()) {
      setState(() => _errorText = 'Konfirmasi kata sandi harus sama persis.');
      return;
    }

    if (widget.store.isFirebaseBacked) {
      final email = _emailController.text.trim();
      if (email.isEmpty || password.length < 8) {
        setState(() => _errorText =
            'Email wajib diisi dan kata sandi minimal 8 karakter.');
        return;
      }

      setState(() {
        _isLoading = true;
        _errorText = null;
      });

      try {
        final student = await widget.store.registerParentWithEmail(
          bookNo: _bookController.text,
          activationCode: _codeController.text,
          email: email,
          password: password,
          phone: _phoneController.text,
        );
        if (!mounted) return;
        setState(() {
          _errorText = null;
          _activatedStudent = student;
        });
      } on FirebaseAuthException catch (e) {
        if (!mounted) return;
        setState(() {
          _errorText = switch (e.code) {
            'email-already-in-use' => 'Email ini sudah terdaftar.',
            'invalid-email' => 'Format email tidak valid.',
            'weak-password' => 'Kata sandi terlalu lemah (minimal 8 karakter).',
            _ => 'Pendaftaran gagal (${e.code}).',
          };
        });
      } on ArgumentError catch (err) {
        if (!mounted) return;
        setState(() => _errorText = err.message.toString());
      } catch (e) {
        if (!mounted) return;
        setState(() => _errorText = 'Terjadi kesalahan: $e');
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
      return;
    }

    if (password.length < 8) {
      setState(() => _errorText = 'Kata sandi minimal 8 karakter.');
      return;
    }

    try {
      final student = widget.store.activateParentAccount(
        bookNo: _bookController.text,
        activationCode: _codeController.text,
        phone: _phoneController.text,
        // Placeholder kompatibilitas kontrak repository lama (non-Firebase).
        pin: '123456',
      );
      setState(() {
        _errorText = null;
        _activatedStudent = student;
      });
    } on ArgumentError catch (err) {
      setState(() => _errorText = err.message.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final activated = _activatedStudent;
    if (activated != null) {
      return Scaffold(
        backgroundColor: SipenaColors.bg,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LedgerCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            color: SipenaColors.primary,
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: const BoxDecoration(
                                    color: SipenaColors.primaryActive,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    color: SipenaColors.surface,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'AKTIVASI BUKU BERHASIL',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.7,
                                    color: Color(0xFF9EB3AA),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Akun Wali Murid Aktif',
                                  style: SipenaTheme.headingStyle(
                                    19,
                                    color: SipenaColors.surface,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Buku tabungan anak kini terhubung dengan nomor telepon Anda.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFFC2D1CA),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              children: [
                                _InfoRow(
                                  label: 'Nomor Buku Tabungan',
                                  value:
                                      '${activated.bookNo} (${activated.group})',
                                ),
                                const Divider(height: 20),
                                _InfoRow(
                                  label: 'Nama Siswa',
                                  value: activated.name,
                                ),
                                const Divider(height: 20),
                                _InfoRow(
                                  label: 'Wali Murid Terdaftar',
                                  value: activated.guardianName,
                                ),
                                const Divider(height: 20),
                                _InfoRow(
                                  label: 'Nomor Masuk Aplikasi',
                                  value: activated.phone,
                                  valueColor: SipenaColors.success,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: widget.onActivatedHome,
                      child: const Text('Masuk ke Beranda Wali Murid'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Kembali ke Halaman Masuk'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final matched = _findMatchingStudent();

    return Scaffold(
      backgroundColor: SipenaColors.bg,
      appBar: AppBar(
        backgroundColor: SipenaColors.surface,
        shape: const Border(bottom: BorderSide(color: SipenaColors.border)),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Registrasi Wali Murid', style: SipenaTheme.headingStyle(16)),
            const Text(
              'Aktivasi buku tabungan khusus orang tua siswa',
              style: TextStyle(fontSize: 11, color: SipenaColors.muted),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: SipenaColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: SipenaColors.border),
                    boxShadow: SipenaColors.softShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                LedgerCard(
                  headerTitle: '1. VERIFIKASI BUKU TABUNGAN ANAK',
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _bookController,
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                labelText: 'No. Buku',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _codeController,
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                labelText: 'Kode Sekolah',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (matched != null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: SipenaColors.primaryLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${matched.name} · ${matched.group}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: SipenaColors.primary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Wali tercatat di buku induk: ${matched.guardianName}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: SipenaColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        const Text(
                          'Masukkan Nomor Buku (misal 25-A09) dan Kode Sekolah (misal TC-8841).',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: SipenaColors.accent,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                LedgerCard(
                  headerTitle: '2. KONTAK WALI & KATA SANDI',
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      if (widget.store.isFirebaseBacked) ...[
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          autocorrect: false,
                          decoration: const InputDecoration(
                            labelText: 'Email Wali Murid',
                            hintText: 'contoh: wali@email.com',
                            fillColor: SipenaColors.bg,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Nomor WhatsApp Wali Murid Aktif',
                          fillColor: SipenaColors.bg,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _pinController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Kata Sandi Baru',
                          helperText: 'Minimal 8 karakter',
                          fillColor: SipenaColors.bg,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _pinConfirmController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Ulangi Kata Sandi Baru',
                          fillColor: SipenaColors.bg,
                        ),
                      ),
                    ],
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
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: SipenaColors.surface,
                          ),
                        )
                      : const Text('Aktifkan Akun Wali Murid'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                  child: const Text('Sudah memiliki akun aktif? Masuk ke Akun'),
                ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Catatan: Registrasi mandiri dikhususkan bagi orang tua siswa. Akun guru diterbitkan oleh pengelola sekolah.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: SipenaColors.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor = SipenaColors.text,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: SipenaColors.muted),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: SipenaTheme.tabularStyle(size: 12.5, color: valueColor),
          ),
        ),
      ],
    );
  }
}
