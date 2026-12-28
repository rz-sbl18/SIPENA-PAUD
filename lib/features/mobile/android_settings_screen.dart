import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/data/sipena_store.dart';
import '../../core/theme/sipena_theme.dart';
import '../../core/widgets/ledger_widgets.dart';

class AndroidSettingsScreen extends StatefulWidget {
  const AndroidSettingsScreen({super.key, required this.store});

  final SipenaStore store;

  @override
  State<AndroidSettingsScreen> createState() => _AndroidSettingsScreenState();
}

class _AndroidSettingsScreenState extends State<AndroidSettingsScreen> {
  void _showChangePasswordDialog() {
    if (!widget.store.isFirebaseBacked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ubah kata sandi hanya tersedia pada mode Firebase.'),
        ),
      );
      return;
    }

    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    String? dialogError;
    bool isSaving = false;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          Future<void> submit() async {
            final currentPassword = currentPasswordController.text;
            final newPassword = newPasswordController.text;
            final confirmPassword = confirmPasswordController.text;

            if (currentPassword.isEmpty || newPassword.isEmpty) {
              setDialogState(
                () => dialogError = 'Kata sandi saat ini dan baru wajib diisi.',
              );
              return;
            }
            if (newPassword.length < 8) {
              setDialogState(
                () => dialogError = 'Kata sandi baru minimal 8 karakter.',
              );
              return;
            }
            if (newPassword != confirmPassword) {
              setDialogState(
                () => dialogError = 'Konfirmasi kata sandi baru tidak cocok.',
              );
              return;
            }

            final user = FirebaseAuth.instance.currentUser;
            final email = user?.email;
            if (user == null || email == null || email.isEmpty) {
              setDialogState(
                () => dialogError = 'Sesi akun tidak ditemukan. Silakan login ulang.',
              );
              return;
            }

            setDialogState(() {
              isSaving = true;
              dialogError = null;
            });

            try {
              final credential = EmailAuthProvider.credential(
                email: email,
                password: currentPassword,
              );
              await user.reauthenticateWithCredential(credential);
              await user.updatePassword(newPassword);

              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Kata sandi berhasil diperbarui.'),
                ),
              );
            } on FirebaseAuthException catch (e) {
              if (!ctx.mounted) return;
              setDialogState(() {
                isSaving = false;
                dialogError = switch (e.code) {
                  'wrong-password' || 'invalid-credential' =>
                    'Kata sandi saat ini salah.',
                  'weak-password' =>
                    'Kata sandi baru terlalu lemah (minimal 8 karakter).',
                  'requires-recent-login' =>
                    'Sesi terlalu lama. Silakan keluar lalu masuk kembali.',
                  'too-many-requests' =>
                    'Terlalu banyak percobaan. Coba beberapa saat lagi.',
                  _ => 'Gagal memperbarui kata sandi (${e.code}).',
                };
              });
            } catch (e) {
              if (!ctx.mounted) return;
              setDialogState(() {
                isSaving = false;
                dialogError = 'Terjadi kesalahan: $e';
              });
            }
          }

          return AlertDialog(
            backgroundColor: SipenaColors.surface,
            title: Text('Ubah Kata Sandi', style: SipenaTheme.headingStyle(17)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: currentPasswordController,
                    obscureText: true,
                    enabled: !isSaving,
                    decoration: const InputDecoration(
                      labelText: 'Kata Sandi Saat Ini',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: newPasswordController,
                    obscureText: true,
                    enabled: !isSaving,
                    decoration: const InputDecoration(
                      labelText: 'Kata Sandi Baru (Min. 8 Karakter)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: confirmPasswordController,
                    obscureText: true,
                    enabled: !isSaving,
                    decoration: const InputDecoration(
                      labelText: 'Ulangi Kata Sandi Baru',
                    ),
                  ),
                  if (dialogError != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      dialogError!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: SipenaColors.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              OutlinedButton(
                onPressed: isSaving ? null : () => Navigator.of(ctx).pop(),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: isSaving ? null : submit,
                child: isSaving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: SipenaColors.surface,
                        ),
                      )
                    : const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    ).whenComplete(() {
      currentPasswordController.dispose();
      newPasswordController.dispose();
      confirmPasswordController.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.store.settings;
    return Scaffold(
      backgroundColor: SipenaColors.bg,
      appBar: AppBar(
        backgroundColor: SipenaColors.surface,
        shape: const Border(bottom: BorderSide(color: SipenaColors.border)),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pengaturan & Keamanan', style: SipenaTheme.headingStyle(16)),
            const Text(
              'Kelola kata sandi akun & informasi lembaga',
              style: TextStyle(fontSize: 11, color: SipenaColors.muted),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LedgerCard(
            headerTitle: 'KEAMANAN AKUN',
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kata Sandi Akun',
                      style: TextStyle(
                        fontSize: 12,
                        color: SipenaColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '••••••••  (Aktif)',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                FilledButton.tonal(
                  onPressed: _showChangePasswordDialog,
                  style: FilledButton.styleFrom(
                    backgroundColor: SipenaColors.primaryLight,
                    foregroundColor: SipenaColors.primary,
                  ),
                  child: const Text('Ubah Sandi'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          LedgerCard(
            headerTitle: 'INFORMASI APLIKASI & LEMBAGA',
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SIPENA PAUD v1.0 · ${settings.schoolName}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tahun Ajaran ${settings.academicYear}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: SipenaColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
