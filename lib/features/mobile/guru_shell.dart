import 'package:flutter/material.dart';
import '../../core/data/sipena_store.dart';
import '../../core/theme/sipena_theme.dart';
import '../../core/widgets/ledger_widgets.dart';
import 'android_settings_screen.dart';

class GuruShell extends StatefulWidget {
  const GuruShell({
    super.key,
    required this.store,
    required this.onLogout,
  });

  final SipenaStore store;
  final VoidCallback onLogout;

  @override
  State<GuruShell> createState() => _GuruShellState();
}

class _GuruShellState extends State<GuruShell> {
  int _tabIndex = 0;

  String get _currentRecorderName {
    final name = widget.store.currentUserProfile?.name.trim();
    return (name != null && name.isNotEmpty) ? name : 'Guru';
  }

  Future<void> _openTransactionSheet({
    required bool isDeposit,
    String? initialBookNo,
  }) async {
    var selectedBook = initialBookNo ??
        (widget.store.students.isNotEmpty
            ? widget.store.students.first.bookNo
            : '');
    final amountController = TextEditingController(
      text: isDeposit ? '20000' : '10000',
    );
    final descController = TextEditingController(
      text: isDeposit
          ? 'Setoran tabungan mingguan kelas'
          : 'Penarikan perlengkapan belajar',
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: SipenaColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (ctx) {
        String? errorText;
        var saving = false;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                18,
                18,
                18,
                MediaQuery.of(ctx).viewInsets.bottom + 18,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isDeposit
                        ? 'Catat Setoran Siswa'
                        : 'Catat Penarikan Siswa',
                    style: SipenaTheme.headingStyle(18),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedBook,
                    decoration: const InputDecoration(
                      labelText: 'Nama Siswa & Nomor Buku',
                    ),
                    items: widget.store.students
                        .map(
                          (s) => DropdownMenuItem(
                            value: s.bookNo,
                            child: Text('${s.name} · Buku ${s.bookNo}'),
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
                      labelText: 'Uraian Mutasi Buku',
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
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('Batal'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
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
                                  recorder: _currentRecorderName,
                                );
                              } else {
                                await widget.store.recordWithdrawal(
                                  bookNo: selectedBook,
                                  amount: amount,
                                  description: descController.text,
                                  recorder: _currentRecorderName,
                                );
                              }
                              if (!ctx.mounted) return;
                              Navigator.of(ctx).pop();
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isDeposit
                                        ? 'Setoran tersimpan ke buku kas.'
                                        : 'Penarikan tersimpan ke buku kas.',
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
                            isDeposit ? 'Simpan Setoran' : 'Simpan Penarikan',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openStudentDetail(StudentBook student) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: SipenaColors.bg,
          appBar: AppBar(
            backgroundColor: SipenaColors.surface,
            shape: const Border(bottom: BorderSide(color: SipenaColors.border)),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(student.name, style: SipenaTheme.headingStyle(17)),
                Text(
                  '${student.group} · Wali: ${student.guardianName}',
                  style: const TextStyle(fontSize: 11, color: SipenaColors.muted),
                ),
              ],
            ),
          ),
          body: ListenableBuilder(
            listenable: widget.store,
            builder: (context, _) {
              final current =
                  widget.store.findStudentOrNull(student.bookNo) ?? student;
              final list = widget.store.mutations
                  .where((m) => m.studentBookNo == current.bookNo)
                  .toList();
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: SipenaColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SALDO BUKU NO. ${current.bookNo}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF9EB3AA),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formatRupiah(current.balance),
                          style: SipenaTheme.headingStyle(
                            24,
                            color: SipenaColors.surface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _openTransactionSheet(
                            isDeposit: true,
                            initialBookNo: current.bookNo,
                          ),
                          child: const Text('Catat Setoran'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _openTransactionSheet(
                            isDeposit: false,
                            initialBookNo: current.bookNo,
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: SipenaColors.surface,
                            foregroundColor: SipenaColors.accent,
                          ),
                          child: const Text('Catat Penarikan'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LedgerCard(
                    headerTitle: 'RIWAYAT BUKU ${current.name.toUpperCase()}',
                    child: Column(
                      children: [
                        for (var i = 0; i < list.length; i++) ...[
                          ListTile(
                            title: Text(
                              list[i].description,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${list[i].dateLabel} · ${list[i].recorder}',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            trailing: Text(
                              formatRupiah(
                                list[i].amount,
                                signed: true,
                                isCredit: list[i].isCredit,
                              ),
                              style: SipenaTheme.tabularStyle(
                                size: 13,
                                color: list[i].isCredit
                                    ? SipenaColors.success
                                    : SipenaColors.accent,
                              ),
                            ),
                          ),
                          if (i < list.length - 1) const Divider(),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final students = widget.store.students;
        final mutations = widget.store.mutations;
        final notes = widget.store.notes;

        return Scaffold(
          backgroundColor: SipenaColors.bg,
          appBar: AppBar(
            backgroundColor: SipenaColors.surface,
            shape: const Border(bottom: BorderSide(color: SipenaColors.border)),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tabIndex == 0
                      ? _currentRecorderName
                      : _tabIndex == 1
                          ? 'Buku Induk Siswa'
                          : _tabIndex == 2
                              ? 'Jurnal Kas Kelas'
                              : _tabIndex == 3
                                  ? 'Buku Penghubung Kelas'
                                  : 'Identitas Pengajar',
                  style: SipenaTheme.headingStyle(17),
                ),
                const Text(
                  'Wali Kelas Kelompok B · POS PAUD Tunas Ceria',
                  style: TextStyle(fontSize: 11, color: SipenaColors.muted),
                ),
              ],
            ),
          ),
          body: IndexedStack(
            index: _tabIndex,
            children: [
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: SipenaColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'TOTAL KAS TERSIMPAN SEKOLAH',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF9EB3AA),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formatRupiah(widget.store.totalCashBalance),
                          style: SipenaTheme.headingStyle(
                            24,
                            color: SipenaColors.surface,
                          ).copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${students.length} buku aktif · ${widget.store.unreadNotesCount} pesan baru',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFC2D1CA),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: () =>
                              _openTransactionSheet(isDeposit: true),
                          child: const Text('Catat Setoran'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () =>
                              _openTransactionSheet(isDeposit: false),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: SipenaColors.surface,
                            foregroundColor: SipenaColors.accent,
                          ),
                          child: const Text('Catat Penarikan'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LedgerCard(
                    headerTitle: 'MUTASI TERBARU HARI INI',
                    headerAction: InkWell(
                      onTap: () => setState(() => _tabIndex = 2),
                      child: const Text(
                        'Semua Kas',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: SipenaColors.primary,
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < mutations.take(3).length; i++) ...[
                          ListTile(
                            onTap: () => _openStudentDetail(
                              widget.store
                                  .findStudent(mutations[i].studentBookNo),
                            ),
                            title: Text(
                              mutations[i].studentName,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              'Buku ${mutations[i].studentBookNo} · ${mutations[i].timeLabel}',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            trailing: Text(
                              formatRupiah(
                                mutations[i].amount,
                                signed: true,
                                isCredit: mutations[i].isCredit,
                              ),
                              style: SipenaTheme.tabularStyle(
                                size: 13,
                                color: mutations[i].isCredit
                                    ? SipenaColors.success
                                    : SipenaColors.accent,
                              ),
                            ),
                          ),
                          if (i < mutations.take(3).length - 1) const Divider(),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: students.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, idx) {
                  final s = students[idx];
                  return LedgerCard(
                    child: ListTile(
                      onTap: () => _openStudentDetail(s),
                      title: Text(
                        s.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        '${s.group} · Buku ${s.bookNo} · ${s.guardianName}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: Text(
                        formatRupiah(s.balance),
                        style: SipenaTheme.tabularStyle(size: 13.5),
                      ),
                    ),
                  );
                },
              ),
              ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: mutations.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, idx) {
                  final m = mutations[idx];
                  return LedgerCard(
                    child: ListTile(
                      onTap: () => _openStudentDetail(
                        widget.store.findStudent(m.studentBookNo),
                      ),
                      title: Text(
                        '${m.studentName} · ${m.studentBookNo}',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        '${m.dateLabel} · ${m.description}',
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      trailing: Text(
                        formatRupiah(
                          m.amount,
                          signed: true,
                          isCredit: m.isCredit,
                        ),
                        style: SipenaTheme.tabularStyle(
                          size: 13,
                          color: m.isCredit
                              ? SipenaColors.success
                              : SipenaColors.accent,
                        ),
                      ),
                    ),
                  );
                },
              ),
              ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: notes.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, idx) {
                  final n = notes[idx];
                  return LedgerCard(
                    headerTitle: '${n.studentName} · ${n.timeLabel}',
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          n.body,
                          style: const TextStyle(fontSize: 13, height: 1.45),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Oleh ${n.sender} (${n.senderRole})',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: SipenaColors.muted,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  LedgerCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _currentRecorderName,
                          style: SipenaTheme.headingStyle(16),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Wali Kelas Kelompok B · 0812-7731-4056',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: SipenaColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  LedgerCard(
                    child: ListTile(
                      title: const Text(
                        'Pengaturan Akun & Keamanan PIN',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: const Text(
                        'Ganti PIN awal & preferensi notifikasi',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: SipenaColors.muted,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                AndroidSettingsScreen(store: widget.store),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: widget.onLogout,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: SipenaColors.errorBg,
                      foregroundColor: SipenaColors.error,
                      side: const BorderSide(color: Color(0xFFF3C6C3)),
                    ),
                    child: const Text('Keluar atau Ganti Akun Peran'),
                  ),
                ],
              ),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: SipenaColors.surface,
              border: Border(top: BorderSide(color: SipenaColors.border)),
            ),
            child: BottomNavigationBar(
              currentIndex: _tabIndex,
              onTap: (i) => setState(() => _tabIndex = i),
              type: BottomNavigationBarType.fixed,
              backgroundColor: SipenaColors.surface,
              selectedItemColor: SipenaColors.primary,
              unselectedItemColor: SipenaColors.muted,
              selectedLabelStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(fontSize: 11),
              elevation: 0,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home),
                  label: 'Beranda',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.people_outline),
                  activeIcon: Icon(Icons.people),
                  label: 'Siswa',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.receipt_long_outlined),
                  activeIcon: Icon(Icons.receipt_long),
                  label: 'Kas',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.chat_bubble_outline),
                  activeIcon: Icon(Icons.chat_bubble),
                  label: 'Catatan',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  activeIcon: Icon(Icons.person),
                  label: 'Profil',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
