part of '../web_shell.dart';

extension _WebFinanceSection on _WebShellState {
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
                TextButton(
                  onPressed: mutations.isEmpty
                      ? null
                      : () => _openExportDialog(
                            title: 'Ekspor Jurnal Mutasi Kas',
                            fileBase: 'jurnal-kas',
                            build: (d, {excelHint = false}) =>
                                buildMutationsTable(
                              mutations,
                              delimiter: d,
                              excelHint: excelHint,
                            ),
                          ),
                  child: const Text('Ekspor'),
                ),
                const SizedBox(width: 10),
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

  /// Satu baris ringkasan akun per peran, dihitung dari daftar akun nyata.
  Widget _roleReportTile({
    required String title,
    required String subtitle,
    required int total,
    required int pending,
  }) {
    final activePercent =
        total == 0 ? 0 : (((total - pending) * 100) / total).round();
    final String badge;
    if (total == 0) {
      badge = 'Belum ada akun';
    } else if (pending == 0) {
      badge = 'Aktif Penuh';
    } else {
      badge = '$pending Menunggu';
    }
    return ListTile(
      title: Text('$title ($total Akun \u00b7 $activePercent% Aktif)'),
      subtitle: Text(subtitle),
      trailing: StatusBadge(label: badge, isWarning: total == 0 || pending > 0),
    );
  }

  Widget _buildReports() {
    final store = widget.store;
    final users = store.users;
    final activeUsers = users.where((u) => !u.isPending).length;
    final deposits = store.mutations.where((m) => m.isCredit).length;
    final withdrawals = store.mutations.length - deposits;

    ({int total, int pending}) countRole(UserRole role) {
      final ofRole = users.where((u) => u.role == role);
      return (
        total: ofRole.length,
        pending: ofRole.where((u) => u.isPending).length,
      );
    }

    final admins = countRole(UserRole.admin);
    final teachers = countRole(UserRole.teacher);
    final parents = countRole(UserRole.parent);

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
          focalValue: '$activeUsers / ${users.length} Akun',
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
              caption: '$deposits setoran \u00b7 $withdrawals penarikan',
            ),
            SummaryMetric(
              label: 'CATATAN BELUM DIBACA',
              value: '${store.unreadNotesCount} dari ${store.notes.length}',
              caption: 'Buku penghubung guru & wali',
              valueColor: SipenaColors.accent,
            ),
          ],
        ),
        const SizedBox(height: 18),
        LedgerCard(
          headerTitle: 'LAPORAN AKTIVITAS PENGGUNA PER PERAN',
          child: Column(
            children: [
              _roleReportTile(
                title: 'Pengelola Sekolah',
                subtitle:
                    'Verifikasi mutasi kas & penerbitan surat edaran sekolah',
                total: admins.total,
                pending: admins.pending,
              ),
              const Divider(),
              _roleReportTile(
                title: 'Wali Kelas / Guru',
                subtitle:
                    'Pencatatan setoran mingguan & buku penghubung harian',
                total: teachers.total,
                pending: teachers.pending,
              ),
              const Divider(),
              _roleReportTile(
                title: 'Orang Tua / Wali Murid',
                subtitle:
                    'Terhubung ${store.activeParentCount} dari ${store.students.length} siswa',
                total: parents.total,
                pending: parents.pending,
              ),
            ],
          ),
        ),
      ],
    );
  }

}
