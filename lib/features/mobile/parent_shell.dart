import 'package:flutter/material.dart';
import '../../core/data/sipena_store.dart';
import '../../core/theme/sipena_theme.dart';
import '../../core/widgets/ledger_widgets.dart';
import 'android_settings_screen.dart';

class ParentShell extends StatefulWidget {
  const ParentShell({
    super.key,
    required this.store,
    required this.onLogout,
  });

  final SipenaStore store;
  final VoidCallback onLogout;

  @override
  State<ParentShell> createState() => _ParentShellState();
}

class _ParentShellState extends State<ParentShell> {
  int _tabIndex = 0;
  final _replyController = TextEditingController();

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: SipenaColors.bg,
          appBar: AppBar(
            backgroundColor: SipenaColors.surface,
            shape: const Border(bottom: BorderSide(color: SipenaColors.border)),
            title: Text('Pemberitahuan', style: SipenaTheme.headingStyle(17)),
          ),
          body: ListenableBuilder(
            listenable: widget.store,
            builder: (context, _) {
              final latestMutation = widget.store.mutations.isNotEmpty
                  ? widget.store.mutations.first
                  : null;
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  LedgerCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'MUTASI TABUNGAN',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: SipenaColors.success,
                              ),
                            ),
                            Text(
                              latestMutation?.timeLabel ?? '-',
                              style: const TextStyle(
                                fontSize: 11,
                                color: SipenaColors.muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          latestMutation != null
                              ? 'Mutasi Buku ${latestMutation.studentBookNo} Tercatat'
                              : 'Belum ada mutasi tercatat',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          latestMutation != null
                              ? '${latestMutation.recorder} mencatat ${formatRupiah(latestMutation.amount)} (${latestMutation.description}).'
                              : 'Menunggu pencatatan mutasi pertama.',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: SipenaColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  LedgerCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'EDARAN SEKOLAH',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: SipenaColors.accent,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.store.announcements.isNotEmpty
                              ? widget.store.announcements.first.title
                              : 'Belum ada pengumuman sekolah',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.store.announcements.isNotEmpty
                              ? widget.store.announcements.first.readInfo
                              : '-',
                          style: const TextStyle(
                            fontSize: 12,
                            color: SipenaColors.textSecondary,
                          ),
                        ),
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

  void _openAnnouncements() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: SipenaColors.bg,
          appBar: AppBar(
            backgroundColor: SipenaColors.surface,
            shape: const Border(bottom: BorderSide(color: SipenaColors.border)),
            title: Text('Papan Pengumuman', style: SipenaTheme.headingStyle(17)),
          ),
          body: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: widget.store.announcements.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, idx) {
              final item = widget.store.announcements[idx];
              return LedgerCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item.category,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: SipenaColors.accent,
                          ),
                        ),
                        Text(
                          item.dateLabel,
                          style: SipenaTheme.tabularStyle(
                            size: 11,
                            color: SipenaColors.muted,
                            weight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.title,
                      style: SipenaTheme.headingStyle(15.5),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.body,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.5,
                        color: SipenaColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Penerbit: ${item.author}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: SipenaColors.muted,
                      ),
                    ),
                  ],
                ),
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
        final bookNo = widget.store.currentStudentBookNo ??
            (widget.store.isFirebaseBacked ? '' : '25-B04');
        final student = widget.store.findStudentOrNull(bookNo);
        if (student == null) {
          return Scaffold(
            backgroundColor: SipenaColors.bg,
            appBar: AppBar(
              backgroundColor: SipenaColors.surface,
              title: const Text('SIPENA PAUD'),
              actions: [
                IconButton(
                  onPressed: widget.onLogout,
                  icon: const Icon(Icons.logout_rounded),
                  tooltip: 'Keluar',
                ),
              ],
            ),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Data buku tabungan siswa belum tersedia.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: SipenaColors.muted),
                ),
              ),
            ),
          );
        }
        final studentMutations = widget.store.mutations
            .where((m) => m.studentBookNo == student.bookNo)
            .toList();
        final studentNotes = widget.store.notes
            .where((n) => n.studentBookNo == student.bookNo)
            .toList();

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
                      ? 'Siti Aminah'
                      : _tabIndex == 1
                          ? 'Buku Tabungan ${student.name}'
                          : _tabIndex == 2
                              ? 'Buku Penghubung'
                              : 'Data Wali & Siswa',
                  style: SipenaTheme.headingStyle(17),
                ),
                Text(
                  '${student.name} · Buku No. ${student.bookNo}',
                  style: const TextStyle(fontSize: 11, color: SipenaColors.muted),
                ),
              ],
            ),
            actions: [
              IconButton(
                onPressed: _openNotifications,
                tooltip: 'Pemberitahuan',
                icon: const Icon(Icons.notifications_outlined, size: 22),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: IndexedStack(
            index: _tabIndex,
            children: [
              _buildBeranda(student, studentMutations, studentNotes),
              _buildTabungan(student, studentMutations),
              _buildPenghubung(student, studentNotes),
              _buildProfil(student),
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
                  icon: Icon(Icons.menu_book_outlined),
                  activeIcon: Icon(Icons.menu_book),
                  label: 'Tabungan',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.chat_bubble_outline),
                  activeIcon: Icon(Icons.chat_bubble),
                  label: 'Penghubung',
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

  Widget _buildBeranda(
    StudentBook student,
    List<CashMutation> mutations,
    List<ParentNote> notes,
  ) {
    final ann = widget.store.announcements.isNotEmpty
        ? widget.store.announcements.first
        : null;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        InkWell(
          onTap: () => setState(() => _tabIndex = 1),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: SipenaColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${student.name} · ${student.group}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFC2D1CA),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'NO. ${student.bookNo}',
                      style: SipenaTheme.tabularStyle(
                        size: 11,
                        color: const Color(0xFF9EB3AA),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Saldo Buku Tabungan',
                  style: TextStyle(fontSize: 11, color: Color(0xFFC2D1CA)),
                ),
                const SizedBox(height: 2),
                Text(
                  formatRupiah(student.balance),
                  style: SipenaTheme.headingStyle(
                    26,
                    color: SipenaColors.surface,
                  ).copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 14),
                const Divider(color: Color(0xFF2D5547)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Setoran',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFF9EB3AA),
                            ),
                          ),
                          Text(
                            formatRupiah(student.totalDeposits),
                            style: SipenaTheme.tabularStyle(
                              size: 13.5,
                              color: SipenaColors.surface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Penarikan',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFF9EB3AA),
                            ),
                          ),
                          Text(
                            formatRupiah(student.totalWithdrawals),
                            style: SipenaTheme.tabularStyle(
                              size: 13.5,
                              color: SipenaColors.surface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Mutasi Terakhir',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _tabIndex = 1),
              child: const Text('Buka Buku Tabungan'),
            ),
          ],
        ),
        LedgerCard(
          child: Column(
            children: [
              for (var i = 0; i < mutations.take(3).length; i++) ...[
                _MutationRow(mutation: mutations[i]),
                if (i < mutations.take(3).length - 1) const Divider(),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Catatan Kelas',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _tabIndex = 2),
              child: const Text('Buka Penghubung'),
            ),
          ],
        ),
        if (notes.isNotEmpty)
          LedgerCard(
            headerTitle: '${notes.first.sender} · ${notes.first.senderRole}',
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notes.first.body,
                  style: const TextStyle(fontSize: 12.5, height: 1.45),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => setState(() => _tabIndex = 2),
                  child: const Text(
                    'Balas catatan guru',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: SipenaColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Papan Pengumuman',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
            ),
            TextButton(
              onPressed: _openAnnouncements,
              child: const Text('Semua Info'),
            ),
          ],
        ),
        InkWell(
          onTap: _openAnnouncements,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: SipenaColors.accentLight,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: SipenaColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ann != null
                      ? '${ann.category} · ${ann.dateLabel}'
                      : 'PENGUMUMAN SEKOLAH',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: SipenaColors.accent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ann?.title ?? 'Belum ada pengumuman sekolah',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabungan(StudentBook student, List<CashMutation> mutations) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        LedgerCard(
          headerTitle: 'SALDO AKHIR BUKU ${student.bookNo}',
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatRupiah(student.balance),
                    style: SipenaTheme.headingStyle(
                      22,
                      color: SipenaColors.primary,
                    ).copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Total Setoran ${formatRupiah(student.totalDeposits)}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: SipenaColors.textSecondary,
                    ),
                  ),
                ],
              ),
              StatusBadge(label: student.group, isNeutral: true),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LedgerCard(
          headerTitle: 'LEMBAR MUTASI BUKU TABUNGAN',
          child: Column(
            children: [
              for (var i = 0; i < mutations.length; i++) ...[
                _MutationRow(mutation: mutations[i]),
                if (i < mutations.length - 1) const Divider(),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPenghubung(StudentBook student, List<ParentNote> notes) {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: notes.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, idx) {
              final note = notes[idx];
              final isParent = note.senderRole == 'Wali Murid';
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isParent ? SipenaColors.primary : SipenaColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color:
                        isParent ? SipenaColors.primary : SipenaColors.border,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${note.sender} · ${note.senderRole}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: isParent
                                ? const Color(0xFF9EB3AA)
                                : SipenaColors.primary,
                          ),
                        ),
                        Text(
                          note.timeLabel,
                          style: TextStyle(
                            fontSize: 11,
                            color: isParent
                                ? const Color(0xFFC2D1CA)
                                : SipenaColors.muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      note.body,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: isParent
                            ? SipenaColors.surface
                            : SipenaColors.text,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          decoration: const BoxDecoration(
            color: SipenaColors.surface,
            border: Border(top: BorderSide(color: SipenaColors.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _replyController,
                  decoration: const InputDecoration(
                    hintText: 'Tulis balasan untuk guru kelas...',
                    fillColor: SipenaColors.bg,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () {
                  final text = _replyController.text.trim();
                  if (text.isEmpty) return;
                  widget.store.sendParentReply(
                    studentBookNo: student.bookNo,
                    sender: student.guardianName,
                    senderRole: 'Wali Murid',
                    body: text,
                  );
                  _replyController.clear();
                },
                child: const Text('Kirim'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProfil(StudentBook student) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        LedgerCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: SipenaColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'SA',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: SipenaColors.surface,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.guardianName,
                      style: SipenaTheme.headingStyle(16),
                    ),
                    Text(
                      'Wali dari ${student.name} · Buku No. ${student.bookNo}',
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
        ),
        const SizedBox(height: 14),
        LedgerCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nama Wali Murid',
                style: TextStyle(fontSize: 11.5, color: SipenaColors.muted),
              ),
              const SizedBox(height: 4),
              Text(
                student.guardianName,
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
              const Divider(height: 22),
              const Text(
                'Nomor WhatsApp Aktif',
                style: TextStyle(fontSize: 11.5, color: SipenaColors.muted),
              ),
              const SizedBox(height: 4),
              Text(
                student.phone,
                style: SipenaTheme.tabularStyle(size: 13.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        LedgerCard(
          child: ListTile(
            title: const Text(
              'Pengaturan Akun & Keamanan PIN',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              'Ubah PIN 6 angka & notifikasi setoran',
              style: TextStyle(fontSize: 11.5, color: SipenaColors.muted),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => AndroidSettingsScreen(store: widget.store),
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
    );
  }
}

class _MutationRow extends StatelessWidget {
  const _MutationRow({required this.mutation});

  final CashMutation mutation;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mutation.description,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${mutation.dateLabel} · Paraf: ${mutation.recorder}',
                  style: SipenaTheme.tabularStyle(
                    size: 11,
                    color: SipenaColors.muted,
                    weight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatRupiah(
                  mutation.amount,
                  signed: true,
                  isCredit: mutation.isCredit,
                ),
                style: SipenaTheme.tabularStyle(
                  size: 13,
                  color: mutation.isCredit
                      ? SipenaColors.success
                      : SipenaColors.accent,
                  weight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Saldo ${formatRupiah(mutation.balanceAfter)}',
                style: SipenaTheme.tabularStyle(
                  size: 11,
                  color: SipenaColors.muted,
                  weight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
