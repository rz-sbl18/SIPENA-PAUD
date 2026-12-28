part of '../web_shell.dart';

extension _WebAdminCommSection on _WebShellState {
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
                  if (widget.store.students.isNotEmpty) ...[
                    SizedBox(
                      width: 260,
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: _replyTargetBookNo,
                          items: [
                            for (final s in widget.store.students)
                              DropdownMenuItem(
                                value: s.bookNo,
                                child: Text(
                                  '${s.name} · ${s.bookNo}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              _updateState(() => _replyBookNo = v);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: TextField(
                      controller: _replyController,
                      decoration: const InputDecoration(
                        hintText: 'Tulis balasan resmi sekolah...',
                        fillColor: SipenaColors.bg,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: () {
                      final text = _replyController.text.trim();
                      final target = _replyTargetBookNo;
                      if (text.isEmpty || target.isEmpty) return;
                      widget.store.sendParentReply(
                        studentBookNo: target,
                        sender: _actorName,
                        senderRole: _actorRoleLabel,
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

  Future<void> _openAddAnnouncementDialog() async {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    var category = 'SURAT EDARAN UTAMA';
    var saving = false;
    String? errorText;

    final author = _actorName;

    final published = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          Future<void> submit() async {
            setModalState(() {
              saving = true;
              errorText = null;
            });
            try {
              await widget.store.addAnnouncement(
                category: category,
                title: titleCtrl.text,
                body: bodyCtrl.text,
                author: author,
              );
              if (ctx.mounted) Navigator.of(ctx).pop(true);
            } catch (err) {
              setModalState(() {
                saving = false;
                errorText = _describeError(err);
              });
            }
          }

          return AlertDialog(
            backgroundColor: SipenaColors.surface,
            title: Text(
              'Tulis Pengumuman',
              style: SipenaTheme.headingStyle(18),
            ),
            content: SizedBox(
              width: 480,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: const InputDecoration(labelText: 'Kategori'),
                      items: const [
                        DropdownMenuItem(
                          value: 'SURAT EDARAN UTAMA',
                          child: Text('Surat Edaran Utama'),
                        ),
                        DropdownMenuItem(
                          value: 'EDARAN KAS SEKOLAH',
                          child: Text('Edaran Kas Sekolah'),
                        ),
                        DropdownMenuItem(
                          value: 'INFO KEGIATAN',
                          child: Text('Info Kegiatan'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setModalState(() => category = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleCtrl,
                      maxLength: maxAnnouncementTitleLength,
                      decoration: const InputDecoration(
                        labelText: 'Judul *',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: bodyCtrl,
                      maxLines: 6,
                      maxLength: maxAnnouncementBodyLength,
                      decoration: const InputDecoration(
                        labelText: 'Isi Pengumuman *',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Terbit atas nama $author. Tanggal diisi otomatis.',
                      style: const TextStyle(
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
                onPressed: saving ? null : () => Navigator.of(ctx).pop(false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: saving ? null : submit,
                child: Text(saving ? 'Menyimpan...' : 'Terbitkan'),
              ),
            ],
          );
        },
      ),
    );

    if (published == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengumuman diterbitkan.')),
      );
    }
  }

  Widget _buildAnnouncements() {
    final announcements = widget.store.announcements;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Papan Pengumuman & Edaran Sekolah',
                style: SipenaTheme.headingStyle(22),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              onPressed: _openAddAnnouncementDialog,
              child: const Text('Tulis Pengumuman'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (announcements.isEmpty)
          const Text(
            'Belum ada pengumuman. Tekan "Tulis Pengumuman" untuk menerbitkan yang pertama.',
            style: TextStyle(fontSize: 13, color: SipenaColors.muted),
          ),
        for (final ann in announcements) ...[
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

  Future<void> _saveSettings(SchoolSettings next) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.store.updateSchoolSettings(next);
    } on StateError catch (err) {
      messenger.showSnackBar(SnackBar(content: Text(err.message)));
    }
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
              onPressed: () => _updateState(() => _section = WebSection.users),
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
                      onChanged: (v) => _saveSettings(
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
                      onChanged: (v) => _saveSettings(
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
