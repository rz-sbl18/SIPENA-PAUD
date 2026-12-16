import 'package:flutter/material.dart';
import '../../core/data/sipena_store.dart';
import '../../core/theme/sipena_theme.dart';
import '../../core/widgets/ledger_widgets.dart';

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
  bool _isGuruRole = false;
  String _selectedStudentBook = '25-B04';
  int _detailTabIndex = 0;
  String _searchQuery = '';
  final _replyController = TextEditingController();

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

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
    var selectedBook = initialBookNo ?? widget.store.students.first.bookNo;
    final amountController =
        TextEditingController(text: isDeposit ? '20000' : '10000');
    final descController = TextEditingController(
      text: isDeposit
          ? 'Setoran tabungan mingguan Kelompok B'
          : 'Pembelian perlengkapan buku gambar A3',
    );
    final recorder = _isGuruRole ? 'Ibu Neni' : 'Ibu Dewi';

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        String? errorText;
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
                  onPressed: () {
                    final amount =
                        int.tryParse(amountController.text.trim()) ?? 0;
                    try {
                      if (isDeposit) {
                        widget.store.recordDeposit(
                          bookNo: selectedBook,
                          amount: amount,
                          description: descController.text,
                          recorder: recorder,
                        );
                      } else {
                        widget.store.recordWithdrawal(
                          bookNo: selectedBook,
                          amount: amount,
                          description: descController.text,
                          recorder: recorder,
                        );
                      }
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isDeposit
                                ? 'Setoran tercatat pada buku kas.'
                                : 'Penarikan tercatat pada buku kas.',
                          ),
                        ),
                      );
                    } on ArgumentError catch (err) {
                      setModalState(() => errorText = err.message.toString());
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
    var groupName = 'Kelompok A';

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        String? errorText;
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
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Nomor Telepon Aktif',
                        hintText: '0821-3340-9172',
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Guru menerima PIN awal 6 angka dari pengelola, lalu wajib menggantinya saat masuk pertama kali.',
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
                  onPressed: () {
                    try {
                      widget.store.addTeacherAccount(
                        name: nameCtrl.text,
                        groupName: groupName,
                        phone: phoneCtrl.text,
                      );
                      Navigator.of(ctx).pop();
                    } on ArgumentError catch (err) {
                      setModalState(() => errorText = err.message.toString());
                    }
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

  Widget _buildTopNavBar() {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: SipenaColors.primaryDark,
        border: Border(bottom: BorderSide(color: SipenaColors.accent, width: 2)),
      ),
      child: Row(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SIPENA PAUD',
                style: SipenaTheme.headingStyle(
                  15,
                  color: SipenaColors.surface,
                ),
              ),
              Text(
                widget.store.settings.schoolName,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: Color(0xFF9EB3AA),
                ),
              ),
            ],
          ),
          const SizedBox(width: 28),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _navTab('Ringkasan Kas', WebSection.dashboard),
                  _navTab(
                    'Buku Siswa',
                    WebSection.students,
                    activeAlsoOn: _section == WebSection.studentDetail,
                  ),
                  _navTab('Data Orang Tua', WebSection.parents),
                  _navTab('Jurnal Kas', WebSection.transactions),
                  _navTab(
                    'Buku Penghubung',
                    WebSection.notes,
                    badgeCount: widget.store.unreadNotesCount,
                  ),
                  _navTab('Pengumuman', WebSection.announcements),
                  _navTab('Laporan', WebSection.reports),
                  if (!_isGuruRole) _buildPengaturanDropdown(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navTab(
    String label,
    WebSection target, {
    bool activeAlsoOn = false,
    int? badgeCount,
  }) {
    final active = _section == target || activeAlsoOn;
    return Padding(
      padding: const EdgeInsets.only(right: 4, top: 12),
      child: InkWell(
        onTap: () => setState(() => _section = target),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: active ? SipenaColors.primaryActive : Colors.transparent,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
          child: Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  color: active
                      ? SipenaColors.surface
                      : const Color(0xFFC2D1CA),
                ),
              ),
              if (badgeCount != null && badgeCount > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: SipenaColors.accent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: SipenaColors.surface,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPengaturanDropdown() {
    final active =
        _section == WebSection.users || _section == WebSection.settings;
    return Padding(
      padding: const EdgeInsets.only(right: 4, top: 12),
      child: PopupMenuButton<WebSection>(
        color: SipenaColors.surface,
        offset: const Offset(0, 42),
        onSelected: (target) => setState(() => _section = target),
        itemBuilder: (_) => const [
          PopupMenuItem(
            value: WebSection.users,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Akun Pengguna',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                Text(
                  'Kelola akun admin, guru, dan wali murid',
                  style: TextStyle(fontSize: 11, color: SipenaColors.muted),
                ),
              ],
            ),
          ),
          PopupMenuItem(
            value: WebSection.settings,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pengaturan Sekolah',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                Text(
                  'Identitas PAUD, tahun ajaran & kebijakan PIN',
                  style: TextStyle(fontSize: 11, color: SipenaColors.muted),
                ),
              ],
            ),
          ),
          PopupMenuItem(
            value: WebSection.parents,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Data Orang Tua',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                Text(
                  'Direktori kontak & kode aktivasi wali',
                  style: TextStyle(fontSize: 11, color: SipenaColors.muted),
                ),
              ],
            ),
          ),
        ],
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: active ? SipenaColors.primaryActive : Colors.transparent,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
          child: Row(
            children: [
              Text(
                'Pengaturan',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  color: active
                      ? SipenaColors.surface
                      : const Color(0xFFC2D1CA),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down,
                size: 16,
                color: active
                    ? SipenaColors.surface
                    : const Color(0xFFC2D1CA),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubTopbar() {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: SipenaColors.surface,
        border: Border(bottom: BorderSide(color: SipenaColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _breadcrumb,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: SipenaColors.textSecondary,
            ),
          ),
          Row(
            children: [
              SizedBox(
                width: 240,
                height: 34,
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: const TextStyle(fontSize: 12),
                  decoration: const InputDecoration(
                    hintText: 'Cari siswa atau nomor buku...',
                    fillColor: SipenaColors.bg,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    prefixIcon: Icon(Icons.search, size: 16),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              PopupMenuButton<String>(
                color: SipenaColors.surface,
                tooltip: 'Ganti Peran Meja Kerja',
                onSelected: (choice) {
                  if (choice == 'admin') {
                    setState(() => _isGuruRole = false);
                  } else if (choice == 'guru') {
                    setState(() {
                      _isGuruRole = true;
                      if (_section == WebSection.users ||
                          _section == WebSection.settings) {
                        _section = WebSection.dashboard;
                      }
                    });
                  } else if (choice == 'mobile') {
                    widget.onLogoutToMobile();
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'admin',
                    child: Text('Ibu Dewi · Pengelola Kas (Admin)'),
                  ),
                  PopupMenuItem(
                    value: 'guru',
                    child: Text('Ibu Neni · Wali Kelas Kelompok B'),
                  ),
                  PopupMenuDivider(),
                  PopupMenuItem(
                    value: 'mobile',
                    child: Text('Pratinjau Layar Masuk Mobile'),
                  ),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: SipenaColors.surface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: SipenaColors.border),
                  ),
                  child: Row(
                    children: [
                      Text(
                        _isGuruRole
                            ? 'Ibu Neni · Wali Kelas B'
                            : 'Ibu Dewi · Pengelola',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.keyboard_arrow_down, size: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentSection() {
    return switch (_section) {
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

  Widget _buildDashboard() {
    final store = widget.store;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isGuruRole
                      ? 'Meja Kerja Wali Kelas Kelompok B'
                      : 'Buku Kas Tabungan Siswa',
                  style: SipenaTheme.headingStyle(22),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tahun Ajaran ${store.settings.academicYear} · ${store.settings.schoolName}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: SipenaColors.textSecondary,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                FilledButton(
                  onPressed: () => _openCashModal(isDeposit: true),
                  child: const Text('Catat Setoran'),
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: () => _openCashModal(isDeposit: false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: SipenaColors.accent,
                  ),
                  child: const Text('Catat Penarikan'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),
        LedgerSummaryStrip(
          focalLabel: _isGuruRole
              ? 'TABUNGAN KELOMPOK B'
              : 'SALDO KAS TERSIMPAN',
          focalValue: formatRupiah(store.totalCashBalance),
          focalCaption:
              '${store.students.length} buku tabungan aktif tersinkronisasi',
          metrics: [
            SummaryMetric(
              label: 'SETORAN DESEMBER',
              value: formatRupiah(
                store.totalDeposits,
                signed: true,
                isCredit: true,
              ),
              caption: 'Akumulasi buku masuk bulan ini',
              valueColor: SipenaColors.success,
            ),
            SummaryMetric(
              label: 'PENARIKAN DESEMBER',
              value: formatRupiah(
                store.totalWithdrawals,
                signed: true,
                isCredit: false,
              ),
              caption: 'Penarikan keperluan siswa',
              valueColor: SipenaColors.accent,
            ),
            SummaryMetric(
              label: 'WALI TERHUBUNG',
              value: '${store.activeParentCount} / ${store.students.length} Wali',
              caption:
                  '${store.students.length - store.activeParentCount} wali menunggu aktivasi PIN',
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 7,
              child: LedgerCard(
                headerTitle: 'MUTASI KAS TERBARU',
                headerAction: InkWell(
                  onTap: () =>
                      setState(() => _section = WebSection.transactions),
                  child: const Text(
                    'Buka Jurnal Lengkap',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: SipenaColors.primary,
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < store.mutations.take(5).length; i++) ...[
                      ListTile(
                        onTap: () =>
                            _openStudentBook(store.mutations[i].studentBookNo),
                        title: Text(
                          '${store.mutations[i].studentName} · ${store.mutations[i].studentBookNo}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          '${store.mutations[i].dateLabel} · ${store.mutations[i].description} · ${store.mutations[i].recorder}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Text(
                          formatRupiah(
                            store.mutations[i].amount,
                            signed: true,
                            isCredit: store.mutations[i].isCredit,
                          ),
                          style: SipenaTheme.tabularStyle(
                            size: 13.5,
                            color: store.mutations[i].isCredit
                                ? SipenaColors.success
                                : SipenaColors.accent,
                          ),
                        ),
                      ),
                      if (i < store.mutations.take(5).length - 1)
                        const Divider(),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              flex: 5,
              child: Column(
                children: [
                  LedgerCard(
                    headerTitle: 'BUKU PENGHUBUNG TERBARU',
                    headerAction: InkWell(
                      onTap: () => setState(() => _section = WebSection.notes),
                      child: const Text(
                        'Semua Percakapan',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: SipenaColors.primary,
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < store.notes.take(2).length; i++) ...[
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${store.notes[i].studentName} · ${store.notes[i].sender}',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    if (store.notes[i].isUnread)
                                      const StatusBadge(
                                        label: 'Balasan Baru',
                                        isWarning: true,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  store.notes[i].body,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    height: 1.45,
                                    color: SipenaColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (i == 0) const Divider(),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  LedgerCard(
                    headerTitle: 'PAPAN PENGUMUMAN AKTIF',
                    headerAction: InkWell(
                      onTap: () =>
                          setState(() => _section = WebSection.announcements),
                      child: const Text(
                        'Kelola',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: SipenaColors.primary,
                        ),
                      ),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.announcements.first.title,
                          style: SipenaTheme.headingStyle(15),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          store.announcements.first.readInfo,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: SipenaColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStudents() {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = widget.store.students.where((s) {
      if (query.isEmpty) return true;
      return s.name.toLowerCase().contains(query) ||
          s.bookNo.toLowerCase().contains(query) ||
          s.guardianName.toLowerCase().contains(query);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Buku Induk & Tabungan Siswa',
                  style: SipenaTheme.headingStyle(22),
                ),
                const SizedBox(height: 4),
                Text(
                  'Total Dana Tersimpan: ${formatRupiah(widget.store.totalCashBalance)}',
                  style: SipenaTheme.tabularStyle(
                    size: 13,
                    color: SipenaColors.textSecondary,
                    weight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            FilledButton(
              onPressed: () => _openCashModal(isDeposit: true),
              child: const Text('Catat Setoran'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        LedgerCard(
          headerTitle: 'DAFTAR BUKU TABUNGAN SISWA (${filtered.length})',
          child: Column(
            children: [
              for (var i = 0; i < filtered.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 78,
                        child: Text(
                          filtered[i].bookNo,
                          style: SipenaTheme.tabularStyle(
                            size: 12.5,
                            color: SipenaColors.textSecondary,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              filtered[i].name,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              filtered[i].group,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: SipenaColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          filtered[i].guardianName,
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: StatusBadge(
                            label: filtered[i].isParentActive
                                ? 'Wali Terhubung'
                                : 'Kode ${filtered[i].activationCode}',
                            isWarning: !filtered[i].isParentActive,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 115,
                        child: Text(
                          formatRupiah(filtered[i].balance),
                          textAlign: TextAlign.right,
                          style: SipenaTheme.tabularStyle(size: 13.5),
                        ),
                      ),
                      const SizedBox(width: 16),
                      OutlinedButton(
                        onPressed: () => _openStudentBook(filtered[i].bookNo),
                        child: const Text('Buka Buku'),
                      ),
                    ],
                  ),
                ),
                if (i < filtered.length - 1) const Divider(),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStudentDetail() {
    final s = widget.store.findStudent(_selectedStudentBook);
    final muts = widget.store.mutations
        .where((m) => m.studentBookNo == s.bookNo)
        .toList();
    final studentNotes =
        widget.store.notes.where((n) => n.studentBookNo == s.bookNo).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            OutlinedButton.icon(
              onPressed: () => setState(() => _section = WebSection.students),
              icon: const Icon(Icons.arrow_back, size: 16),
              label: const Text('Kembali ke Buku Induk'),
            ),
            Row(
              children: [
                FilledButton(
                  onPressed: () => _openCashModal(
                    isDeposit: true,
                    initialBookNo: s.bookNo,
                  ),
                  child: const Text('Catat Setoran'),
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: () => _openCashModal(
                    isDeposit: false,
                    initialBookNo: s.bookNo,
                  ),
                  child: const Text('Catat Penarikan'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        LedgerSummaryStrip(
          focalLabel: 'BUKU TABUNGAN NO. ${s.bookNo}',
          focalValue: s.name,
          focalCaption: '${s.group} · Wali: ${s.guardianName}',
          metrics: [
            SummaryMetric(
              label: 'SALDO AKHIR BUKU',
              value: formatRupiah(s.balance),
              caption: '${muts.length} mutasi tercatat',
              valueColor: SipenaColors.primary,
            ),
            SummaryMetric(
              label: 'AKUMULASI SETORAN',
              value: formatRupiah(s.totalDeposits),
              caption: 'Total setoran semester ganjil',
              valueColor: SipenaColors.success,
            ),
            SummaryMetric(
              label: 'AKUMULASI PENARIKAN',
              value: formatRupiah(s.totalWithdrawals),
              caption: 'Total penarikan keperluan siswa',
              valueColor: SipenaColors.accent,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            ChoiceChip(
              label: Text('Lembar Mutasi (${muts.length})'),
              selected: _detailTabIndex == 0,
              onSelected: (_) => setState(() => _detailTabIndex = 0),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('Data Induk Siswa'),
              selected: _detailTabIndex == 1,
              onSelected: (_) => setState(() => _detailTabIndex = 1),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text('Buku Penghubung (${studentNotes.length})'),
              selected: _detailTabIndex == 2,
              onSelected: (_) => setState(() => _detailTabIndex = 2),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (_detailTabIndex == 0)
          LedgerCard(
            headerTitle: 'LEMBAR MUTASI BUKU TABUNGAN',
            child: Column(
              children: [
                for (var i = 0; i < muts.length; i++) ...[
                  ListTile(
                    title: Text(muts[i].description),
                    subtitle: Text(
                      '${muts[i].receiptNo} · ${muts[i].dateLabel} · Pencatat: ${muts[i].recorder}',
                    ),
                    trailing: Text(
                      '${formatRupiah(muts[i].amount, signed: true, isCredit: muts[i].isCredit)}  (Saldo ${formatRupiah(muts[i].balanceAfter)})',
                      style: SipenaTheme.tabularStyle(
                        size: 13,
                        color: muts[i].isCredit
                            ? SipenaColors.success
                            : SipenaColors.accent,
                      ),
                    ),
                  ),
                  if (i < muts.length - 1) const Divider(),
                ],
              ],
            ),
          )
        else if (_detailTabIndex == 1)
          LedgerCard(
            headerTitle: 'LEMBAR DATA INDUK SISWA & WALI',
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nomor Induk: ${s.nis}'),
                const SizedBox(height: 8),
                Text('Tempat/Tgl Lahir: ${s.birthInfo}'),
                const SizedBox(height: 8),
                Text('Wali Murid: ${s.guardianName} (${s.guardianRelation})'),
                const SizedBox(height: 8),
                Text('Kontak & Alamat: ${s.phone} · ${s.address}'),
                const SizedBox(height: 8),
                Text('Catatan Kesehatan: ${s.healthNote}'),
              ],
            ),
          )
        else
          LedgerCard(
            headerTitle: 'CATATAN HARIAN & BALASAN WALI MURID',
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                for (final n in studentNotes)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: SipenaColors.bg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${n.sender} · ${n.senderRole} (${n.timeLabel})',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: SipenaColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(n.body, style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildParents() {
    final students = widget.store.students;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Direktori Data Orang Tua & Wali Murid',
                  style: SipenaTheme.headingStyle(22),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sinkronisasi Wali: ${widget.store.activeParentCount} / ${students.length} Terhubung',
                  style: SipenaTheme.tabularStyle(
                    size: 13,
                    color: SipenaColors.textSecondary,
                    weight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 18),
        LedgerCard(
          headerTitle: 'DATA ORANG TUA & STATUS AKTIVASI ANDROID',
          child: Column(
            children: [
              for (var i = 0; i < students.length; i++) ...[
                ListTile(
                  title: Text(
                    '${students[i].guardianName} (${students[i].guardianRelation})',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'Anak: ${students[i].name} (Buku ${students[i].bookNo}) · ${students[i].phone}',
                    style: SipenaTheme.tabularStyle(
                      size: 12,
                      color: SipenaColors.textSecondary,
                      weight: FontWeight.w400,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StatusBadge(
                        label: students[i].isParentActive
                            ? 'Aktif · Android'
                            : 'Kode ${students[i].activationCode} Belum Aktif',
                        isWarning: !students[i].isParentActive,
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _selectedStudentBook = students[i].bookNo;
                            _detailTabIndex = 1;
                            _section = WebSection.studentDetail;
                          });
                        },
                        child: const Text('Buka Buku'),
                      ),
                    ],
                  ),
                ),
                if (i < students.length - 1) const Divider(),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTransactions() {
    final mutations = widget.store.mutations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Jurnal Mutasi Kas Sekolah',
              style: SipenaTheme.headingStyle(22),
            ),
            Row(
              children: [
                OutlinedButton(
                  onPressed: () => _openCashModal(isDeposit: false),
                  child: const Text('Catat Penarikan'),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: () => _openCashModal(isDeposit: true),
                  child: const Text('Catat Setoran'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 18),
        LedgerCard(
          headerTitle: 'KRONOLOGI MUTASI BUKU TABUNGAN (${mutations.length})',
          child: Column(
            children: [
              for (var i = 0; i < mutations.length; i++) ...[
                ListTile(
                  onTap: () => _openStudentBook(mutations[i].studentBookNo),
                  title: Text(
                    '${mutations[i].receiptNo} · ${mutations[i].studentName} (${mutations[i].studentBookNo})',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    '${mutations[i].dateLabel} ${mutations[i].timeLabel} · ${mutations[i].description} · Pencatat: ${mutations[i].recorder}',
                  ),
                  trailing: Text(
                    formatRupiah(
                      mutations[i].amount,
                      signed: true,
                      isCredit: mutations[i].isCredit,
                    ),
                    style: SipenaTheme.tabularStyle(
                      size: 13.5,
                      color: mutations[i].isCredit
                          ? SipenaColors.success
                          : SipenaColors.accent,
                    ),
                  ),
                ),
                if (i < mutations.length - 1) const Divider(),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNotes() {
    final notes = widget.store.notes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Buku Penghubung Guru & Wali Murid',
          style: SipenaTheme.headingStyle(22),
        ),
        const SizedBox(height: 18),
        LedgerCard(
          headerTitle: 'PERCAKAPAN & OBSERVASI KELAS',
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              for (final n in notes)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: SipenaColors.bg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${n.studentName} · ${n.sender} (${n.senderRole})',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: SipenaColors.primary,
                            ),
                          ),
                          Text(
                            n.timeLabel,
                            style: const TextStyle(
                              fontSize: 11,
                              color: SipenaColors.muted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(n.body, style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _replyController,
                      decoration: const InputDecoration(
                        hintText:
                            'Tulis balasan resmi sekolah untuk Aisyah Putri...',
                        fillColor: SipenaColors.bg,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: () {
                      final text = _replyController.text.trim();
                      if (text.isEmpty) return;
                      widget.store.sendParentReply(
                        studentBookNo: '25-B04',
                        sender: _isGuruRole ? 'Ibu Neni Suryani' : 'Ibu Dewi',
                        senderRole: _isGuruRole ? 'Wali Kelas' : 'Pengelola',
                        body: text,
                      );
                      _replyController.clear();
                    },
                    child: const Text('Kirim Balasan'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnnouncements() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Papan Pengumuman & Edaran Sekolah',
          style: SipenaTheme.headingStyle(22),
        ),
        const SizedBox(height: 18),
        for (final ann in widget.store.announcements) ...[
          LedgerCard(
            headerTitle: '${ann.category} · ${ann.dateLabel}',
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ann.title, style: SipenaTheme.headingStyle(17)),
                const SizedBox(height: 8),
                Text(
                  ann.body,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: SipenaColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${ann.author} · ${ann.readInfo}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: SipenaColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }

  Widget _buildReports() {
    final store = widget.store;
    final activeUsers = store.users.where((u) => !u.isPending).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Laporan Pengguna & Rekap Tabungan',
          style: SipenaTheme.headingStyle(22),
        ),
        const SizedBox(height: 18),
        LedgerSummaryStrip(
          focalLabel: 'PARTISIPASI PENGGUNA AKTIF',
          focalValue: '$activeUsers / ${store.users.length} Akun',
          focalCaption: 'Akun pengelola, wali kelas & orang tua',
          metrics: [
            SummaryMetric(
              label: 'SALDO BUKU TERKUMPUL',
              value: formatRupiah(store.totalCashBalance),
              caption: 'Dari ${store.students.length} buku aktif',
              valueColor: SipenaColors.primary,
            ),
            SummaryMetric(
              label: 'TOTAL MUTASI TERCATAT',
              value: '${store.mutations.length} Bukti',
              caption: 'Bukti KM & KK Desember 2026',
            ),
            const SummaryMetric(
              label: 'TINGKAT BACA EDARAN',
              value: '91,6% Dibaca',
              caption: '22 dari 24 akun wali',
              valueColor: SipenaColors.accent,
            ),
          ],
        ),
        const SizedBox(height: 18),
        LedgerCard(
          headerTitle: 'LAPORAN AKTIVITAS PENGGUNA PER PERAN',
          child: Column(
            children: const [
              ListTile(
                title: Text('Pengelola Sekolah (1 Akun · 100% Aktif)'),
                subtitle: Text(
                  'Verifikasi mutasi kas & penerbitan surat edaran sekolah',
                ),
                trailing: StatusBadge(label: 'Aktif Penuh'),
              ),
              Divider(),
              ListTile(
                title: Text('Wali Kelas / Guru (2 Akun · 100% Aktif)'),
                subtitle: Text(
                  'Pencatatan setoran mingguan & buku penghubung harian',
                ),
                trailing: StatusBadge(label: 'Aktif Penuh'),
              ),
              Divider(),
              ListTile(
                title: Text('Orang Tua / Wali Murid'),
                subtitle: Text(
                  'Pemantauan saldo tabungan anak & balasan buku penghubung',
                ),
                trailing: StatusBadge(label: '1 Menunggu', isWarning: true),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUsers() {
    final users = widget.store.users;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kelola Akun Pengguna Terpadu',
                  style: SipenaTheme.headingStyle(22),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Akun guru diterbitkan oleh pengelola, sedangkan akun wali diaktifkan mandiri melalui buku tabungan.',
                  style: TextStyle(
                    fontSize: 13,
                    color: SipenaColors.textSecondary,
                  ),
                ),
              ],
            ),
            FilledButton(
              onPressed: _openAddTeacherDialog,
              child: const Text('Tambah Akun Guru'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        LedgerCard(
          headerTitle: 'DAFTAR AKUN PENGELOLA, GURU & WALI MURID (${users.length})',
          child: Column(
            children: [
              for (var i = 0; i < users.length; i++) ...[
                ListTile(
                  title: Text(
                    users[i].name,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    '${users[i].roleLabel} · ${users[i].phone}',
                    style: SipenaTheme.tabularStyle(
                      size: 12,
                      color: SipenaColors.textSecondary,
                      weight: FontWeight.w400,
                    ),
                  ),
                  trailing: StatusBadge(
                    label: users[i].statusLabel,
                    isWarning: users[i].isPending,
                  ),
                ),
                if (i < users.length - 1) const Divider(),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettings() {
    final s = widget.store.settings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Pengaturan Sekolah & Sistem',
              style: SipenaTheme.headingStyle(22),
            ),
            OutlinedButton(
              onPressed: () => setState(() => _section = WebSection.users),
              child: const Text('Kelola Akun Pengguna'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 7,
              child: LedgerCard(
                headerTitle: 'IDENTITAS LEMBAGA & ATURAN BUKU KAS',
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nama Lembaga: ${s.schoolName} (NPSN ${s.npsn})',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Tahun Ajaran Aktif: ${s.academicYear}'),
                    const SizedBox(height: 8),
                    Text('Alamat Sekretariat: ${s.address}'),
                    const Divider(height: 24),
                    Text(
                      'Setoran Minimal Harian: ${formatRupiah(s.minDeposit)}',
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Batas Penarikan oleh Guru: ${formatRupiah(s.teacherWithdrawalLimit)}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              flex: 5,
              child: LedgerCard(
                headerTitle: 'KEBIJAKAN AKUN & NOTIFIKASI',
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                child: Column(
                  children: [
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      activeTrackColor: SipenaColors.primary,
                      title: const Text(
                        'Registrasi Mandiri Wali di Android',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      value: s.allowParentSelfRegistration,
                      onChanged: (v) => widget.store.updateSchoolSettings(
                        s.copyWith(allowParentSelfRegistration: v),
                      ),
                    ),
                    const Divider(),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      activeTrackColor: SipenaColors.primary,
                      title: const Text(
                        'Notifikasi Otomatis ke Wali Murid',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      value: s.notifyOnMutation,
                      onChanged: (v) => widget.store.updateSchoolSettings(
                        s.copyWith(notifyOnMutation: v),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
