part of '../web_shell.dart';

extension _WebStudentsSection on _WebShellState {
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
                            : 'Kode ${students[i].activationCode} Belum Aktif',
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

}
