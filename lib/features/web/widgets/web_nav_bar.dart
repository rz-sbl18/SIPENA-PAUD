part of '../web_shell.dart';

extension _WebNavBar on _WebShellState {
  Widget _buildTopNavBar() {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: const BoxDecoration(
        gradient: SipenaColors.botanicalGradient,
        border: Border(bottom: BorderSide(color: SipenaColors.accent, width: 2)),
        boxShadow: [
          BoxShadow(
            color: Color(0x141C2522),
            blurRadius: 18,
            offset: Offset(0, 6),
            spreadRadius: -4,
          ),
        ],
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
                  color: Color(0xFFD5E5E0),
                ),
              ),
            ],
          ),
          const SizedBox(width: 28),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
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
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        onTap: () => _updateState(() => _section = target),
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: active ? const Color(0x24FFFFFF) : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: active
                ? Border.all(color: const Color(0x38FFFFFF))
                : null,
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
                      : const Color(0xFFD5E5E0),
                ),
              ),
              if (badgeCount != null && badgeCount > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: SipenaColors.accent,
                    borderRadius: BorderRadius.circular(999),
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
      padding: const EdgeInsets.only(right: 6),
      child: PopupMenuButton<WebSection>(
        color: SipenaColors.surface,
        offset: const Offset(0, 42),
        onSelected: (target) => _updateState(() => _section = target),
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
                  'Identitas PAUD, tahun ajaran & kebijakan akun',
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: active ? const Color(0x24FFFFFF) : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: active
                ? Border.all(color: const Color(0x38FFFFFF))
                : null,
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
                      : const Color(0xFFD5E5E0),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down,
                size: 16,
                color: active
                    ? SipenaColors.surface
                    : const Color(0xFFD5E5E0),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubTopbar() {
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: SipenaColors.surfaceFrosted,
        border: Border(bottom: BorderSide(color: SipenaColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              _breadcrumb,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: SipenaColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            flex: 0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 220),
                  child: SizedBox(
                    width: 200,
                    height: 34,
                    child: TextField(
                      onChanged: (v) => _updateState(() => _searchQuery = v),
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
                ),
              const SizedBox(width: 10),
              PopupMenuButton<String>(
                color: SipenaColors.surface,
                tooltip: widget.store.isFirebaseBacked
                    ? 'Akun yang sedang masuk'
                    : 'Ganti Peran Meja Kerja',
                onSelected: (choice) {
                  if (choice == 'admin') {
                    _updateState(() => _demoGuruRole = false);
                  } else if (choice == 'guru') {
                    _updateState(() {
                      _demoGuruRole = true;
                      if (!_canOpenSection(_section)) {
                        _section = WebSection.dashboard;
                      }
                    });
                  } else if (choice == 'mobile') {
                    widget.onLogoutToMobile();
                  }
                },
                itemBuilder: (_) => widget.store.isFirebaseBacked
                    // Mode Firebase: peran berasal dari akun, tidak bisa diganti.
                    ? [
                        PopupMenuItem(
                          enabled: false,
                          child: Text('$_actorName · $_actorRoleLabel'),
                        ),
                        const PopupMenuDivider(),
                        const PopupMenuItem(
                          value: 'mobile',
                          child: Text('Keluar'),
                        ),
                      ]
                    // Mode demo: pengganti peran untuk prototipe.
                    : [
                        const PopupMenuItem(
                          value: 'admin',
                          child: Text('Ibu Dewi · Pengelola Kas (Admin)'),
                        ),
                        const PopupMenuItem(
                          value: 'guru',
                          child: Text('Ibu Neni · Wali Kelas Kelompok B'),
                        ),
                        const PopupMenuDivider(),
                        const PopupMenuItem(
                          value: 'mobile',
                          child: Text('Pratinjau Layar Masuk Mobile'),
                        ),
                      ],
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: SipenaColors.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: SipenaColors.border),
                  ),
                  child: Row(
                    children: [
                      Text(
                        widget.store.isFirebaseBacked
                            ? '$_actorName · $_actorRoleLabel'
                            : (_isGuruRole
                                ? 'Ibu Neni · Wali Kelas B'
                                : 'Ibu Dewi · Pengelola'),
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
          ),
        ],
      ),
    );
  }

}
