import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/data/announcement_factory.dart';
import '../../core/data/csv_export.dart';
import '../../core/data/file_download.dart';
import '../../core/data/sipena_store.dart';
import '../../core/theme/sipena_theme.dart';
import '../../core/widgets/ledger_widgets.dart';

part 'widgets/web_nav_bar.dart';
part 'widgets/web_dashboard_section.dart';
part 'widgets/web_students_section.dart';
part 'widgets/web_finance_section.dart';
part 'widgets/web_admin_comm_section.dart';

enum WebSection {
  dashboard,
  students,
  studentDetail,
  parents,
  transactions,
  notes,
  announcements,
  reports,
  users,
  settings,
}

class WebShell extends StatefulWidget {
  const WebShell({
    super.key,
    required this.store,
    required this.onLogoutToMobile,
  });

  final SipenaStore store;
  final VoidCallback onLogoutToMobile;

  @override
  State<WebShell> createState() => _WebShellState();
}

class _WebShellState extends State<WebShell> {
  WebSection _section = WebSection.dashboard;
  // Hanya dipakai pada mode demo (tanpa Firebase). Pada mode Firebase peran
  // selalu berasal dari profil pengguna yang sedang masuk.
  bool _demoGuruRole = false;
  String _selectedStudentBook = '';
  int _detailTabIndex = 0;
  String _searchQuery = '';
  final _replyController = TextEditingController();
  String _replyBookNo = '';

  /// Siswa tujuan balasan Buku Penghubung. Bila pilihan belum ada atau
  /// sudah tidak ada di daftar, jatuh ke siswa pertama.
  String get _replyTargetBookNo {
    final students = widget.store.students;
    if (students.isEmpty) return '';
    return students.any((s) => s.bookNo == _replyBookNo)
        ? _replyBookNo
        : students.first.bookNo;
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  void _updateState(VoidCallback fn) => setState(fn);

  /// Pada mode Firebase, semua yang bukan admin diperlakukan sebagai guru
  /// (hak paling kecil), termasuk bila profil belum termuat.
  bool get _isGuruRole => widget.store.isFirebaseBacked
      ? widget.store.currentUserProfile?.role != UserRole.admin
      : _demoGuruRole;

  /// Nama pengguna yang sedang masuk, dipakai sebagai pencatat dan penulis.
  String get _actorName {
    final name = widget.store.currentUserProfile?.name.trim() ?? '';
    if (name.isNotEmpty) return name;
    return _isGuruRole ? 'Ibu Neni' : 'Ibu Dewi';
  }

  String get _actorRoleLabel {
    final label = widget.store.currentUserProfile?.roleLabel.trim() ?? '';
    if (label.isNotEmpty) return label;
    return _isGuruRole ? 'Wali Kelas' : 'Pengelola';
  }

  /// Akun Pengguna dan Pengaturan Sekolah hanya untuk admin.
  bool _canOpenSection(WebSection section) => switch (section) {
        WebSection.users || WebSection.settings => !_isGuruRole,
        _ => true,
      };

  String get _breadcrumb {
    final prefix = _isGuruRole ? 'Tunas Ceria / Wali Kelas B' : 'Tunas Ceria';
    return switch (_section) {
      WebSection.dashboard => '$prefix / Ringkasan Kas',
      WebSection.students => '$prefix / Buku Induk Siswa',
      WebSection.studentDetail =>
        '$prefix / Buku Induk Siswa / $_selectedStudentBook',
      WebSection.parents => '$prefix / Data Orang Tua & Wali Murid',
      WebSection.transactions => '$prefix / Jurnal Mutasi Kas',
      WebSection.notes => '$prefix / Buku Penghubung',
      WebSection.announcements => '$prefix / Papan Pengumuman',
      WebSection.reports => '$prefix / Laporan Pengguna & Rekap Kas',
      WebSection.users => '$prefix / Pengaturan / Akun Pengguna',
      WebSection.settings => '$prefix / Pengaturan / Pengaturan Sekolah',
    };
  }

  Future<void> _openCashModal({
    required bool isDeposit,
    String? initialBookNo,
  }) async {
    var selectedBook = initialBookNo ??
        (widget.store.students.isNotEmpty
            ? widget.store.students.first.bookNo
            : '');
    final amountController =
        TextEditingController(text: isDeposit ? '20000' : '10000');
    final descController = TextEditingController(
      text: isDeposit
          ? 'Setoran tabungan mingguan Kelompok B'
          : 'Pembelian perlengkapan buku gambar A3',
    );
    final recorder = _actorName;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        String? errorText;
        var saving = false;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              backgroundColor: SipenaColors.surface,
              title: Text(
                isDeposit
                    ? 'Catat Setoran Tabungan'
                    : 'Catat Penarikan Tabungan',
                style: SipenaTheme.headingStyle(18),
              ),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: selectedBook,
                      decoration: const InputDecoration(
                        labelText: 'Buku Tabungan Siswa',
                      ),
                      items: widget.store.students
                          .map(
                            (s) => DropdownMenuItem(
                              value: s.bookNo,
                              child: Text(
                                '${s.name} · ${s.bookNo} (${formatRupiah(s.balance)})',
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => selectedBook = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Nominal (Rupiah)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descController,
                      decoration: const InputDecoration(
                        labelText: 'Uraian Pada Lembar Buku',
                      ),
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        errorText!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: SipenaColors.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                OutlinedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: saving ? null : () async {
                    final amount =
                        int.tryParse(amountController.text.trim()) ?? 0;
                    final messenger = ScaffoldMessenger.of(context);
                    setModalState(() {
                      saving = true;
                      errorText = null;
                    });
                    try {
                      if (isDeposit) {
                        await widget.store.recordDeposit(
                          bookNo: selectedBook,
                          amount: amount,
                          description: descController.text,
                          recorder: recorder,
                        );
                      } else {
                        await widget.store.recordWithdrawal(
                          bookNo: selectedBook,
                          amount: amount,
                          description: descController.text,
                          recorder: recorder,
                        );
                      }
                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            isDeposit
                                ? 'Setoran tercatat pada buku kas.'
                                : 'Penarikan tercatat pada buku kas.',
                          ),
                        ),
                      );
                    } on ArgumentError catch (err) {
                      if (!ctx.mounted) return;
                      setModalState(() {
                        saving = false;
                        errorText = err.message.toString();
                      });
                    } on StateError catch (err) {
                      if (!ctx.mounted) return;
                      setModalState(() {
                        saving = false;
                        errorText = err.message;
                      });
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: isDeposit
                        ? SipenaColors.primary
                        : SipenaColors.accent,
                  ),
                  child: Text(
                    isDeposit ? 'Simpan ke Buku Kas' : 'Simpan Penarikan',
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _openAddTeacherDialog() async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    var groupName = 'Kelompok A';

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        String? errorText;
        var saving = false;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              backgroundColor: SipenaColors.surface,
              title: Text('Tambah Akun Guru', style: SipenaTheme.headingStyle(18)),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap & Gelar',
                        hintText: 'Contoh: Ibu Sinta Maharani, S.Pd.',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: groupName,
                      decoration: const InputDecoration(
                        labelText: 'Penugasan Kelas',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Kelompok A',
                          child: Text('Wali Kelas Kelompok A'),
                        ),
                        DropdownMenuItem(
                          value: 'Kelompok B',
                          child: Text('Wali Kelas Kelompok B'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setModalState(() => groupName = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email Guru',
                        hintText: 'nama@contoh.com',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Nomor Telepon Aktif',
                        hintText: '0821-3340-9172',
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Guru menerima email untuk membuat kata sandinya sendiri. '
                      'Minta guru memeriksa folder spam.',
                      style: TextStyle(fontSize: 11.5, color: SipenaColors.muted),
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        errorText!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: SipenaColors.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                OutlinedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          final messenger = ScaffoldMessenger.of(context);
                          setModalState(() {
                            saving = true;
                            errorText = null;
                          });
                          String? failure;
                          try {
                            await widget.store.addTeacherAccount(
                              name: nameCtrl.text,
                              groupName: groupName,
                              phone: phoneCtrl.text,
                              email: emailCtrl.text,
                            );
                          } on ArgumentError catch (err) {
                            failure = err.message.toString();
                          } on StateError catch (err) {
                            failure = err.message;
                          }
                          if (!ctx.mounted) return;
                          if (failure != null) {
                            setModalState(() {
                              saving = false;
                              errorText = failure;
                            });
                            return;
                          }
                          Navigator.of(ctx).pop();
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Akun guru dibuat. Email terkirim.'),
                            ),
                          );
                        },
                  child: const Text('Terbitkan Akun Guru'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _fileDateStamp() {
    final now = toWib(DateTime.now());
    String two(int n) => n.toString().padLeft(2, '0');
    return '${now.year}${two(now.month)}${two(now.day)}';
  }

  /// Menampilkan tabel ekspor. Pengguna bisa mengunduhnya sebagai berkas CSV
  /// (versi untuk Excel atau versi koma standar) atau menyalinnya untuk
  /// ditempel ke Excel atau Google Sheets.
  Future<void> _openExportDialog({
    required String title,
    required String fileBase,
    required String Function(String delimiter, {bool excelHint}) build,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final preview = build(csvTab, excelHint: false);
    final rowCount = '\n'.allMatches(preview).length;
    final filename = '$fileBase-${_fileDateStamp()}.csv';

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        void finish(String message) {
          if (ctx.mounted) Navigator.of(ctx).pop();
          messenger.showSnackBar(SnackBar(content: Text(message)));
        }

        Future<void> copy() async {
          await Clipboard.setData(ClipboardData(text: preview));
          finish('Tersalin. Tempel di Excel atau Google Sheets.');
        }

        Future<void> download({required bool forExcel}) async {
          final ok = await downloadTextFile(
            filename: filename,
            content: forExcel
                ? build(csvSemicolon, excelHint: true)
                : build(csvComma, excelHint: false),
          );
          finish(
            ok
                ? 'Berkas $filename diunduh.'
                : 'Unduh berkas hanya tersedia di versi web. Gunakan Salin.',
          );
        }

        return AlertDialog(
          backgroundColor: SipenaColors.surface,
          title: Text(title, style: SipenaTheme.headingStyle(18)),
          content: SizedBox(
            width: 640,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${rowCount + 1} baris termasuk judul kolom. '
                  '"Unduh untuk Excel" memakai pemisah titik koma dan terbaca '
                  'rapi di Excel. "Unduh CSV" memakai koma, cocok untuk '
                  'Google Sheets dan aplikasi lain.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: SipenaColors.muted,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  constraints: const BoxConstraints(maxHeight: 300),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: SipenaColors.bg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      preview,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Tutup'),
            ),
            TextButton(onPressed: copy, child: const Text('Salin')),
            OutlinedButton(
              onPressed: () => download(forExcel: false),
              child: const Text('Unduh CSV'),
            ),
            FilledButton(
              onPressed: () => download(forExcel: true),
              child: const Text('Unduh untuk Excel'),
            ),
          ],
        );
      },
    );
  }

  void _openStudentBook(String bookNo) {
    setState(() {
      _selectedStudentBook = bookNo;
      _detailTabIndex = 0;
      _section = WebSection.studentDetail;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: SipenaColors.bg,
          body: Column(
            children: [
              _buildTopNavBar(),
              _buildSubTopbar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 22,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1384),
                      child: _buildCurrentSection(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCurrentSection() {
    final section = _canOpenSection(_section) ? _section : WebSection.dashboard;
    return switch (section) {
      WebSection.dashboard => _buildDashboard(),
      WebSection.students => _buildStudents(),
      WebSection.studentDetail => _buildStudentDetail(),
      WebSection.parents => _buildParents(),
      WebSection.transactions => _buildTransactions(),
      WebSection.notes => _buildNotes(),
      WebSection.announcements => _buildAnnouncements(),
      WebSection.reports => _buildReports(),
      WebSection.users => _buildUsers(),
      WebSection.settings => _buildSettings(),
    };
  }

}
