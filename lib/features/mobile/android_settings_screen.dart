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
  bool _notifMutation = true;
  bool _notifNotes = true;
  bool _notifAnnouncements = true;

  void _showChangePinDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SipenaColors.surface,
        title: Text('Ubah PIN Keamanan', style: SipenaTheme.headingStyle(17)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(
                labelText: 'PIN Saat Ini',
                counterText: '',
              ),
            ),
            SizedBox(height: 12),
            TextField(
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(
                labelText: 'PIN Baru (6 Angka)',
                counterText: '',
              ),
            ),
          ],
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('PIN keamanan berhasil diperbarui.')),
              );
            },
            child: const Text('Simpan PIN'),
          ),
        ],
      ),
    );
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
            Text('Pengaturan & Keamanan PIN', style: SipenaTheme.headingStyle(16)),
            const Text(
              'Kelola PIN akses 6 angka & notifikasi aplikasi',
              style: TextStyle(fontSize: 11, color: SipenaColors.muted),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LedgerCard(
            headerTitle: 'KEAMANAN PIN AKSES',
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PIN Buku Akses (6 Angka)',
                      style: TextStyle(
                        fontSize: 12,
                        color: SipenaColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'â€¢ â€¢ â€¢ â€¢ â€¢ â€¢  (Aktif)',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                FilledButton.tonal(
                  onPressed: _showChangePinDialog,
                  style: FilledButton.styleFrom(
                    backgroundColor: SipenaColors.primaryLight,
                    foregroundColor: SipenaColors.primary,
                  ),
                  child: const Text('Ubah PIN'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          LedgerCard(
            headerTitle: 'PREFERENSI PEMBERITAHUAN',
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: SipenaColors.primary,
                  title: const Text(
                    'Notifikasi Setoran & Penarikan Kas',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                  value: _notifMutation,
                  onChanged: (v) => setState(() => _notifMutation = v),
                ),
                const Divider(),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: SipenaColors.primary,
                  title: const Text(
                    'Notifikasi Balasan Buku Penghubung',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                  value: _notifNotes,
                  onChanged: (v) => setState(() => _notifNotes = v),
                ),
                const Divider(),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: SipenaColors.primary,
                  title: const Text(
                    'Edaran & Pengumuman Sekolah',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                  value: _notifAnnouncements,
                  onChanged: (v) => setState(() => _notifAnnouncements = v),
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
