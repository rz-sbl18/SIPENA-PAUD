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
                    '${mutations[i].receiptNo} Â· ${mutations[i].studentName} (${mutations[i].studentBookNo})',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    '${mutations[i].dateLabel} ${mutations[i].timeLabel} Â· ${mutations[i].description} Â· Pencatat: ${mutations[i].recorder}',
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
                title: Text('Pengelola Sekolah (1 Akun Â· 100% Aktif)'),
                subtitle: Text(
                  'Verifikasi mutasi kas & penerbitan surat edaran sekolah',
                ),
                trailing: StatusBadge(label: 'Aktif Penuh'),
              ),
              Divider(),
              ListTile(
                title: Text('Wali Kelas / Guru (2 Akun Â· 100% Aktif)'),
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

}
