part of '../web_shell.dart';

extension _WebStudentsSection on _WebShellState {
  /// Hanya pengelola (admin) yang boleh menerbitkan buku siswa baru,
  /// selaras dengan aturan Firestore (create students = admin).
  bool get _canAddStudent {
    if (_isGuruRole) return false;
    final profile = widget.store.currentUserProfile;
    return profile == null || profile.role == UserRole.admin;
  }

  String _describeError(Object err) {
    if (err is ArgumentError) return err.message.toString();
    if (err is StateError) return err.message;
    return 'Gagal menyimpan: $err';
  }

  Future<void> _openAddStudentDialog() async {
    final nisCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final guardianCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final birthCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final healthCtrl = TextEditingController();
    var group = 'Kelompok A';
    var relation = 'Ibu Kandung';
    var saving = false;

    final created = await showDialog<StudentBook>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        String? errorText;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            Future<void> submit() async {
              setModalState(() {
                saving = true;
                errorText = null;
              });
              try {
                final student = await widget.store.addStudent(
                  nis: nisCtrl.text,
                  name: nameCtrl.text,
                  group: group,
                  guardianName: guardianCtrl.text,
                  guardianRelation: relation,
                  phone: phoneCtrl.text,
                  birthInfo: birthCtrl.text,
                  address: addressCtrl.text,
                  healthNote: healthCtrl.text,
                );
                if (ctx.mounted) Navigator.of(ctx).pop(student);
              } catch (err) {
                setModalState(() {
                  saving = false;
                  errorText = _describeError(err);
                });
              }
            }

            return AlertDialog(
              backgroundColor: SipenaColors.surface,
              title: Text('Tambah Siswa', style: SipenaTheme.headingStyle(18)),
              content: SizedBox(
                width: 480,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nama Lengkap Siswa *',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: nisCtrl,
                        decoration: const InputDecoration(
                          labelText: 'NIS',
                          hintText: 'Contoh: PAUD-2026-001',
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: group,
                        decoration: const InputDecoration(
                          labelText: 'Kelompok *',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Kelompok A',
                            child: Text('Kelompok A'),
                          ),
                          DropdownMenuItem(
                            value: 'Kelompok B',
                            child: Text('Kelompok B'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) setModalState(() => group = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: birthCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Tempat, Tanggal Lahir',
                          hintText: 'Bandung, 14 Maret 2021',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: guardianCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nama Wali Murid *',
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: relation,
                        decoration: const InputDecoration(
                          labelText: 'Hubungan dengan Siswa',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Ibu Kandung',
                            child: Text('Ibu Kandung'),
                          ),
                          DropdownMenuItem(
                            value: 'Ayah Kandung',
                            child: Text('Ayah Kandung'),
                          ),
                          DropdownMenuItem(
                            value: 'Wali',
                            child: Text('Wali'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) setModalState(() => relation = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Nomor Telepon Wali',
                          hintText: '0812-2345-6789',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: addressCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Alamat',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: healthCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Catatan Kesehatan',
                          hintText: 'Alergi, kebutuhan khusus, dan lainnya',
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Nomor buku dan kode aktivasi dibuat otomatis. Saldo awal Rp 0.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: SipenaColors.muted,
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
              ),
              actions: [
                OutlinedButton(
                  onPressed: saving ? null : () => Navigator.of(ctx).pop(),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: saving ? null : submit,
                  child: Text(saving ? 'Menyimpan...' : 'Terbitkan Buku'),
                ),
              ],
            );
          },
        );
      },
    );

    if (created == null || !mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SipenaColors.surface,
        title: Text(
          'Buku Tabungan Terbit',
          style: SipenaTheme.headingStyle(18),
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${created.name} · ${created.group}',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Nomor Buku',
                style: TextStyle(fontSize: 11.5, color: SipenaColors.muted),
              ),
              SelectableText(
                created.bookNo,
                style: SipenaTheme.tabularStyle(
                  size: 18,
                  color: SipenaColors.textSecondary,
                  weight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Kode Aktivasi',
                style: TextStyle(fontSize: 11.5, color: SipenaColors.muted),
              ),
              SelectableText(
                created.activationCode,
                style: SipenaTheme.tabularStyle(
                  size: 18,
                  color: SipenaColors.textSecondary,
                  weight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Serahkan nomor buku dan kode ini kepada wali murid untuk registrasi di aplikasi Android. Kode hanya dapat dipakai satu kali.',
                style: TextStyle(fontSize: 11.5, color: SipenaColors.muted),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Selesai'),
          ),
        ],
      ),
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
            Row(
              children: [
                TextButton(
                  onPressed: filtered.isEmpty
                      ? null
                      : () => _openExportDialog(
                            title: 'Ekspor Daftar Siswa',
                            fileBase: 'daftar-siswa',
                            build: (d, {excelHint = false}) =>
                                buildStudentsTable(
                              filtered,
                              delimiter: d,
                              excelHint: excelHint,
                            ),
                          ),
                  child: const Text('Ekspor'),
                ),
                const SizedBox(width: 10),
                if (_canAddStudent) ...[
                  OutlinedButton(
                    onPressed: _openAddStudentDialog,
                    child: const Text('Tambah Siswa'),
                  ),
                  const SizedBox(width: 10),
                ],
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
                              filtered[i].isActive
                                  ? filtered[i].group
                                  : '${filtered[i].group} · Nonaktif',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: filtered[i].isActive
                                    ? SipenaColors.muted
                                    : SipenaColors.error,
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
                                : (_canAddStudent &&
                                        filtered[i].activationCode.isNotEmpty
                                    ? 'Kode ${filtered[i].activationCode}'
                                    : 'Belum Aktif'),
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
    final targetBookNo = _selectedStudentBook.isNotEmpty
        ? _selectedStudentBook
        : (widget.store.students.isNotEmpty
            ? widget.store.students.first.bookNo
            : '');
    final s = widget.store.findStudentOrNull(targetBookNo);
    if (s == null) {
      return const LedgerCard(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Text(
            'Belum ada data buku tabungan siswa yang tersedia.',
            style: TextStyle(fontSize: 13, color: SipenaColors.muted),
          ),
        ),
      );
    }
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
              onPressed: () => _updateState(() => _section = WebSection.students),
              icon: const Icon(Icons.arrow_back, size: 16),
              label: const Text('Kembali ke Buku Induk'),
            ),
            Row(
              children: [
                if (_canAddStudent) ...[
                  OutlinedButton(
                    onPressed: () => _openEditStudentDialog(s),
                    child: const Text('Ubah Data'),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed: () => _openToggleStudentActiveDialog(s),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: s.isActive
                          ? SipenaColors.error
                          : SipenaColors.success,
                    ),
                    child: Text(
                      s.isActive ? 'Nonaktifkan' : 'Aktifkan Kembali',
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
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
          focalLabel: s.isActive
              ? 'BUKU TABUNGAN NO. ${s.bookNo}'
              : 'BUKU TABUNGAN NO. ${s.bookNo} · NONAKTIF',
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
              caption: 'Total setoran tercatat',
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
              onSelected: (_) => _updateState(() => _detailTabIndex = 0),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('Data Induk Siswa'),
              selected: _detailTabIndex == 1,
              onSelected: (_) => _updateState(() => _detailTabIndex = 1),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text('Buku Penghubung (${studentNotes.length})'),
              selected: _detailTabIndex == 2,
              onSelected: (_) => _updateState(() => _detailTabIndex = 2),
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
                            : (_canAddStudent &&
                                    students[i].activationCode.isNotEmpty
                                ? 'Kode ${students[i].activationCode} Belum Aktif'
                                : 'Belum Aktif'),
                        isWarning: !students[i].isParentActive,
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: () {
                          _updateState(() {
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

  Future<void> _openEditStudentDialog(StudentBook student) async {
    final nameCtrl = TextEditingController(text: student.name);
    final nisCtrl = TextEditingController(text: student.nis);
    final guardianCtrl = TextEditingController(text: student.guardianName);
    final relationCtrl = TextEditingController(text: student.guardianRelation);
    final phoneCtrl = TextEditingController(text: student.phone);
    final birthCtrl = TextEditingController(text: student.birthInfo);
    final addressCtrl = TextEditingController(text: student.address);
    final healthCtrl = TextEditingController(text: student.healthNote);
    var group = student.group;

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
                  'Ubah Data Siswa (${student.bookNo})',
                  style: SipenaTheme.headingStyle(18),
                ),
                content: SizedBox(
                  width: 460,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Nama Lengkap Siswa',
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: group == 'Kelompok A' ||
                                        group == 'Kelompok B'
                                    ? group
                                    : 'Kelompok A',
                                decoration: const InputDecoration(
                                  labelText: 'Kelompok Belajar',
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'Kelompok A',
                                    child: Text('Kelompok A'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Kelompok B',
                                    child: Text('Kelompok B'),
                                  ),
                                ],
                                onChanged: (v) {
                                  if (v != null) setModalState(() => group = v);
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: nisCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'NIS',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: guardianCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Nama Wali Murid',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: relationCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Hubungan',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Nomor Telepon / WhatsApp',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: birthCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Tempat & Tanggal Lahir',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: addressCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Alamat Rumah',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: healthCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Catatan Kesehatan',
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
                ),
                actions: [
                  OutlinedButton(
                    onPressed: saving ? null : () => Navigator.of(ctx).pop(),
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
                            try {
                              await widget.store.updateStudent(
                                bookNo: student.bookNo,
                                nis: nisCtrl.text,
                                name: nameCtrl.text,
                                group: group,
                                guardianName: guardianCtrl.text,
                                guardianRelation: relationCtrl.text,
                                phone: phoneCtrl.text,
                                birthInfo: birthCtrl.text,
                                address: addressCtrl.text,
                                healthNote: healthCtrl.text,
                              );
                              if (ctx.mounted) Navigator.of(ctx).pop();
                              messenger.showSnackBar(
                                const SnackBar(
                                  content: Text('Data siswa berhasil diperbarui.'),
                                ),
                              );
                            } on ArgumentError catch (err) {
                              setModalState(() {
                                saving = false;
                                errorText = '${err.message}';
                              });
                            } on StateError catch (err) {
                              setModalState(() {
                                saving = false;
                                errorText = err.message;
                              });
                            }
                          },
                    child: Text(saving ? 'Menyimpan...' : 'Simpan Perubahan'),
                  ),
                ],
              );
            },
          );
        },
    );
  }

  Future<void> _openToggleStudentActiveDialog(StudentBook student) async {
    final nextActive = !student.isActive;
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        var saving = false;
        String? errorText;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              backgroundColor: SipenaColors.surface,
              title: Text(
                nextActive ? 'Aktifkan Kembali Siswa' : 'Nonaktifkan Siswa',
                style: SipenaTheme.headingStyle(18),
              ),
              content: SizedBox(
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nextActive
                          ? 'Aktifkan kembali buku tabungan ${student.name} (${student.bookNo})?'
                          : 'Nonaktifkan buku tabungan ${student.name} (${student.bookNo})? Riwayat mutasi dan saldo tetap tersimpan.',
                      style: const TextStyle(fontSize: 13, height: 1.45),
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
                  onPressed: saving ? null : () => Navigator.of(ctx).pop(),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: nextActive
                        ? SipenaColors.primary
                        : SipenaColors.error,
                  ),
                  onPressed: saving
                      ? null
                      : () async {
                          final messenger = ScaffoldMessenger.of(context);
                          setModalState(() {
                            saving = true;
                            errorText = null;
                          });
                          try {
                            await widget.store.updateStudent(
                              bookNo: student.bookNo,
                              isActive: nextActive,
                            );
                            if (ctx.mounted) Navigator.of(ctx).pop();
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  nextActive
                                      ? 'Siswa diaktifkan kembali.'
                                      : 'Siswa berhasil dinonaktifkan.',
                                ),
                              ),
                            );
                          } on StateError catch (err) {
                            setModalState(() {
                              saving = false;
                              errorText = err.message;
                            });
                          }
                        },
                  child: Text(
                    saving
                        ? 'Memproses...'
                        : (nextActive ? 'Aktifkan' : 'Nonaktifkan'),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
