part of '../web_shell.dart';

extension _WebDashboardSection on _WebShellState {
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
                  '${store.students.length - store.activeParentCount} wali menunggu aktivasi',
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
                      _updateState(() => _section = WebSection.transactions),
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
                      onTap: () => _updateState(() => _section = WebSection.notes),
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
                                    if (store.notes[i].isUnread && store.notes[i].fromParent)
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
                          _updateState(() => _section = WebSection.announcements),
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
                          store.announcements.isNotEmpty
                          ? store.announcements.first.title
                          : 'Belum ada pengumuman sekolah',
                          style: SipenaTheme.headingStyle(15),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          store.announcements.isNotEmpty
                          ? store.announcements.first.readInfo
                          : '-',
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

}
