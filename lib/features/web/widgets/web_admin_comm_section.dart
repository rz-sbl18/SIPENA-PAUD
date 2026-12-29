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
            headerAction: ann.id.isEmpty
                ? null
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: () => _openEditAnnouncementDialog(ann),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: const Size(0, 28),
                        ),
                        child: const Text('Ubah', style: TextStyle(fontSize: 12)),
                      ),
                      TextButton(
                        onPressed: () => _openDeleteAnnouncementDialog(ann),
                        style: TextButton.styleFrom(
                          foregroundColor: SipenaColors.error,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: const Size(0, 28),
                        ),
                        child:
                            const Text('Hapus', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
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

  Future<void> _openEditAnnouncementDialog(SchoolAnnouncement ann) async {
    final categoryCtrl = TextEditingController(text: ann.category);
    final titleCtrl = TextEditingController(text: ann.title);
    final bodyCtrl = TextEditingController(text: ann.body);

    final updated = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        String? errorText;
        var saving = false;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              backgroundColor: SipenaColors.surface,
              title: Text(
                'Ubah Pengumuman',
                style: SipenaTheme.headingStyle(18),
              ),
              content: SizedBox(
                width: 460,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: categoryCtrl,
                      decoration: const InputDecoration(labelText: 'Kategori'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Judul Pengumuman',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: bodyCtrl,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Isi Pengumuman',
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
                  onPressed: saving ? null : () => Navigator.of(ctx).pop(false),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          setModalState(() {
                            saving = true;
                            errorText = null;
                          });
                          try {
                            await widget.store.updateAnnouncement(
                              id: ann.id,
                              category: categoryCtrl.text,
                              title: titleCtrl.text,
                              body: bodyCtrl.text,
                            );
                            if (ctx.mounted) Navigator.of(ctx).pop(true);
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

    if (updated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengumuman berhasil diperbarui.')),
      );
    }
  }

  Future<void> _openDeleteAnnouncementDialog(SchoolAnnouncement ann) async {
    final deleted = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        var saving = false;
        String? errorText;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              backgroundColor: SipenaColors.surface,
              title: Text(
                'Hapus Pengumuman',
                style: SipenaTheme.headingStyle(18),
              ),
              content: SizedBox(
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hapus pengumuman "${ann.title}"? Tindakan ini tidak dapat dibatalkan.',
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
                  onPressed: saving ? null : () => Navigator.of(ctx).pop(false),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: SipenaColors.error,
                  ),
                  onPressed: saving
                      ? null
                      : () async {
                          setModalState(() {
                            saving = true;
                            errorText = null;
                          });
                          try {
                            await widget.store.deleteAnnouncement(ann.id);
                            if (ctx.mounted) Navigator.of(ctx).pop(true);
                          } on StateError catch (err) {
                            setModalState(() {
                              saving = false;
                              errorText = err.message;
                            });
                          }
                        },
                  child: Text(saving ? 'Menghapus...' : 'Hapus'),
                ),
              ],
            );
          },
        );
      },
    );

    if (deleted == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengumuman berhasil dihapus.')),
      );
    }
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

  Future<bool> _saveSettings(
    SchoolSettings next, {
    String? successMessage,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.store.updateSchoolSettings(next);
      if (successMessage != null) {
        messenger.showSnackBar(SnackBar(content: Text(successMessage)));
      }
      return true;
    } on ArgumentError catch (err) {
      messenger.showSnackBar(SnackBar(content: Text('${err.message}')));
      return false;
    } on StateError catch (err) {
      messenger.showSnackBar(SnackBar(content: Text(err.message)));
      return false;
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
              child: _SchoolSettingsForm(
                settings: s,
                onSave: (next) => _saveSettings(
                  next,
                  successMessage: 'Pengaturan sekolah berhasil disimpan.',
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

class _SchoolSettingsForm extends StatefulWidget {
  const _SchoolSettingsForm({
    required this.settings,
    required this.onSave,
  });

  final SchoolSettings settings;
  final Future<bool> Function(SchoolSettings next) onSave;

  @override
  State<_SchoolSettingsForm> createState() => _SchoolSettingsFormState();
}

class _SchoolSettingsFormState extends State<_SchoolSettingsForm> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _npsnCtrl;
  late final TextEditingController _yearCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _minDepositCtrl;
  late final TextEditingController _limitCtrl;

  bool _saving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final s = widget.settings;
    _nameCtrl = TextEditingController(text: s.schoolName);
    _npsnCtrl = TextEditingController(text: s.npsn);
    _yearCtrl = TextEditingController(text: s.academicYear);
    _addressCtrl = TextEditingController(text: s.address);
    _minDepositCtrl = TextEditingController(text: '${s.minDeposit}');
    _limitCtrl = TextEditingController(text: '${s.teacherWithdrawalLimit}');
  }

  @override
  void didUpdateWidget(covariant _SchoolSettingsForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_saving && oldWidget.settings != widget.settings) {
      final s = widget.settings;
      if (_nameCtrl.text == oldWidget.settings.schoolName) {
        _nameCtrl.text = s.schoolName;
      }
      if (_npsnCtrl.text == oldWidget.settings.npsn) {
        _npsnCtrl.text = s.npsn;
      }
      if (_yearCtrl.text == oldWidget.settings.academicYear) {
        _yearCtrl.text = s.academicYear;
      }
      if (_addressCtrl.text == oldWidget.settings.address) {
        _addressCtrl.text = s.address;
      }
      if (_minDepositCtrl.text == '${oldWidget.settings.minDeposit}') {
        _minDepositCtrl.text = '${s.minDeposit}';
      }
      if (_limitCtrl.text == '${oldWidget.settings.teacherWithdrawalLimit}') {
        _limitCtrl.text = '${s.teacherWithdrawalLimit}';
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _npsnCtrl.dispose();
    _yearCtrl.dispose();
    _addressCtrl.dispose();
    _minDepositCtrl.dispose();
    _limitCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    final name = _nameCtrl.text.trim();
    final npsn = _npsnCtrl.text.trim();
    final year = _yearCtrl.text.trim();
    final address = _addressCtrl.text.trim();
    final minDeposit = int.tryParse(_minDepositCtrl.text.trim());
    final limit = int.tryParse(_limitCtrl.text.trim());

    if (name.isEmpty || npsn.isEmpty || year.isEmpty) {
      setState(() {
        _errorText = 'Nama lembaga, NPSN, dan tahun ajaran wajib diisi.';
      });
      return;
    }
    if (minDeposit == null || minDeposit < 0) {
      setState(() {
        _errorText = 'Setoran minimal harus berupa angka 0 atau lebih.';
      });
      return;
    }
    if (limit == null || limit < 0) {
      setState(() {
        _errorText = 'Batas penarikan guru harus berupa angka 0 atau lebih.';
      });
      return;
    }

    setState(() {
      _saving = true;
      _errorText = null;
    });
    final next = SchoolSettings(
      schoolName: name,
      npsn: npsn,
      academicYear: year,
      address: address,
      minDeposit: minDeposit,
      teacherWithdrawalLimit: limit,
      allowParentSelfRegistration: widget.settings.allowParentSelfRegistration,
      notifyOnMutation: widget.settings.notifyOnMutation,
    );
    await widget.onSave(next);
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return LedgerCard(
      headerTitle: 'IDENTITAS LEMBAGA & ATURAN BUKU KAS',
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lembaga PAUD',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _npsnCtrl,
                  decoration: const InputDecoration(
                    labelText: 'NPSN',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _yearCtrl,
            decoration: const InputDecoration(
              labelText: 'Tahun Ajaran Aktif',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _addressCtrl,
            decoration: const InputDecoration(
              labelText: 'Alamat Sekretariat',
            ),
          ),
          const Divider(height: 28),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _minDepositCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Setoran Minimal Harian (Rp)',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _limitCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Batas Penarikan oleh Guru (Rp)',
                  ),
                ),
              ),
            ],
          ),
          if (_errorText != null) ...[
            const SizedBox(height: 10),
            Text(
              _errorText!,
              style: const TextStyle(fontSize: 12, color: SipenaColors.error),
            ),
          ],
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: _saving ? null : _submit,
              child: Text(_saving ? 'Menyimpan...' : 'Simpan Pengaturan'),
            ),
          ),
        ],
      ),
    );
  }
}
