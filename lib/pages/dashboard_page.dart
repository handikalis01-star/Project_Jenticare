import 'package:flutter/material.dart';

import '../models/pemeriksaan.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../widgets/app_shell.dart';
import '../widgets/foto_image.dart';
import '../widgets/ui_components.dart';
import 'detail_page.dart';
import 'form_page.dart';
import 'pengaturan_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<Pemeriksaan> _data = [];
  bool _memuat = true;
  String _cari = '';
  String _filterStatus = 'Semua';
  String? _filterRT;
  Set<String> _rtTersedia = {};
  String _namaPetugas = '';
  String? _fotoPetugas;
  String? _pesanError;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final data = await StorageService.bacaSemuaPemeriksaan();
      final pengaturan = await StorageService.bacaPengaturan();
      final rt = data.map((e) => e.rt).toList()..sort();
      if (!mounted) return;
      setState(() {
        _data = data;
        _rtTersedia = rt.toSet();
        _namaPetugas = pengaturan.namaPetugas;
        _fotoPetugas = pengaturan.fotoPetugas;
        _pesanError = null;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _data = [];
        _memuat = false;
        _pesanError = e.toString();
      });
    }
  }

  void _tampilkanPesan(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  List<Pemeriksaan> get daftar {
    final q = _cari.toLowerCase();
    return _data.where((r) {
      final cocokNama =
          r.namaKepalaKeluarga.toLowerCase().contains(q) ||
          r.nik.toLowerCase().contains(q);
      final cocokStatus =
          _filterStatus == 'Semua' ||
          (_filterStatus == 'Positif' && r.positif) ||
          (_filterStatus == 'Aman' && !r.positif);
      final cocokRT = _filterRT == null || r.rt == _filterRT;
      return cocokNama && cocokStatus && cocokRT;
    }).toList();
  }

  List<DropdownMenuItem<String?>> get _rtItems {
    final items = <DropdownMenuItem<String?>>[
      const DropdownMenuItem<String?>(value: null, child: Text('Semua RT')),
    ];
    final sorted = _rtTersedia.toList()..sort();
    items.addAll(
      sorted.map((r) {
        return DropdownMenuItem<String?>(value: r, child: Text('RT $r'));
      }),
    );
    return items;
  }

  int get totalDiperiksa => _data.length;
  int get totalPositif => _data.where((r) => r.positif).length;
  double get abj {
    if (totalDiperiksa == 0) return 0;
    return ((totalDiperiksa - totalPositif) / totalDiperiksa) * 100;
  }

  Color warnaABJ(double nilai) {
    if (nilai >= 80) return const Color(0xFF15803D);
    if (nilai >= 60) return const Color(0xFFD97706);
    return const Color(0xFFDC2626);
  }

  Future<void> _tambah() async {
    final hasil = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const FormPage()),
    );
    if (hasil == null) return;
    try {
      await StorageService.tambahPemeriksaan(
        Pemeriksaan(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          tanggal: hasil['tanggal'] as DateTime,
          nik: hasil['nik'] as String? ?? '',
          namaKepalaKeluarga: hasil['namaKepalaKeluarga'] as String,
          alamat: hasil['alamat'] as String,
          rt: hasil['rt'] as String,
          jumlahPenampunganDiperiksa:
              hasil['jumlahPenampunganDiperiksa'] as int,
          jumlahPositifJentik: hasil['jumlahPositifJentik'] as int,
          jenisPenampunganPositif: hasil['jenisPenampunganPositif'] as String,
          tindakan: hasil['tindakan'] as String,
          catatan: hasil['catatan'] as String,
          fotoWadah: hasil['fotoWadah'] as String?,
          noTelepon: hasil['noTelepon'] as String? ?? '',
          latitude: (hasil['latitude'] as num?)?.toDouble(),
          longitude: (hasil['longitude'] as num?)?.toDouble(),
        ),
      );
    } catch (e) {
      _tampilkanPesan('Gagal menyimpan data: $e');
      return;
    }
    await _muat();
  }

  Future<void> _edit(Pemeriksaan p) async {
    final hasil = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => FormPage(awal: p)),
    );
    if (hasil == null) return;
    try {
      await StorageService.ubahPemeriksaan(
        Pemeriksaan(
          id: p.id,
          tanggal: hasil['tanggal'] as DateTime,
          nik: hasil['nik'] as String? ?? '',
          namaKepalaKeluarga: hasil['namaKepalaKeluarga'] as String,
          alamat: hasil['alamat'] as String,
          rt: hasil['rt'] as String,
          jumlahPenampunganDiperiksa:
              hasil['jumlahPenampunganDiperiksa'] as int,
          jumlahPositifJentik: hasil['jumlahPositifJentik'] as int,
          jenisPenampunganPositif: hasil['jenisPenampunganPositif'] as String,
          tindakan: hasil['tindakan'] as String,
          catatan: hasil['catatan'] as String,
          fotoWadah: hasil['fotoWadah'] as String?,
          noTelepon: hasil['noTelepon'] as String? ?? '',
          latitude: (hasil['latitude'] as num?)?.toDouble(),
          longitude: (hasil['longitude'] as num?)?.toDouble(),
        ),
      );
    } catch (e) {
      _tampilkanPesan('Gagal mengubah data: $e');
      return;
    }
    await _muat();
  }

  Future<void> _konfirmasiHapus(Pemeriksaan item) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus data?'),
        content: Text('Data ${item.namaKepalaKeluarga} akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (ya == true) {
      try {
        await StorageService.hapusPemeriksaan(item.id);
      } catch (e) {
        _tampilkanPesan('Gagal menghapus data: $e');
        return;
      }
      await _muat();
    }
  }

  Future<void> _bukaPengaturan() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PengaturanPage()),
    );
    await _muat();
  }

  Future<void> _bukaDetail(Pemeriksaan r) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailPage(rumah: r)),
    );
    await _muat();
  }

  Widget _tombolPengaturan() {
    return IconButton(
      tooltip: 'Pengaturan Petugas',
      onPressed: _bukaPengaturan,
      icon: CircleAvatar(
        radius: 17,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: _fotoPetugas == null
            ? Icon(
                Icons.person,
                size: 20,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              )
            : ClipOval(
                child: FotoImage(
                  _fotoPetugas!,
                  height: 34,
                  width: 34,
                  fit: BoxFit.cover,
                ),
              ),
      ),
    );
  }

  Widget _labelPeran() {
    final admin = AuthService.instance.admin;
    final warna = admin ? const Color(0xFF15803D) : const Color(0xFF2563EB);
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: warna.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            admin ? Icons.admin_panel_settings_outlined : Icons.badge_outlined,
            size: 14,
            color: warna,
          ),
          const SizedBox(width: 5),
          Text(
            admin ? 'Admin' : 'Petugas',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: warna,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lebarLayar = MediaQuery.sizeOf(context).width;
    final admin = AuthService.instance.admin;
    final namaAktif = AuthService.instance.nama.isNotEmpty
        ? AuthService.instance.nama
        : _namaPetugas;
    final actions = <Widget>[
      if (lebarLayar >= 920) ...[
        _labelPeran(),
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: FilledButton.icon(
            onPressed: _tambah,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Tambah Data'),
          ),
        ),
      ],
      _tombolPengaturan(),
      const SizedBox(width: 8),
    ];

    return AppShell(
      section: AppSection.dashboard,
      title: 'Dashboard',
      subtitle: admin
          ? 'Administrator · ${namaAktif.isEmpty ? "Admin" : namaAktif}'
          : (namaAktif.isEmpty
                ? 'Ringkasan pemeriksaan jentik nyamuk'
                : 'Petugas: $namaAktif'),
      actions: actions,
      floatingActionButton: lebarLayar >= 920
          ? null
          : FloatingActionButton(
              onPressed: _tambah,
              tooltip: 'Tambah data pemeriksaan',
              child: const Icon(Icons.add),
            ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_pesanError != null) ...[
                        _bannerError(),
                        const SizedBox(height: 16),
                      ],
                      _bagianStatistik(),
                      if (!admin) ...[
                        const SizedBox(height: 16),
                        _bannerPetugas(),
                      ],
                      const SizedBox(height: 16),
                      _kartuABJ(),
                      const SizedBox(height: 20),
                      _toolbar(),
                      const SizedBox(height: 20),
                      _bagianDaftar(),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _bagianStatistik() {
    return LayoutBuilder(
      builder: (context, c) {
        final kolom = c.maxWidth >= 860 ? 3 : (c.maxWidth >= 540 ? 2 : 1);
        final lebar = (c.maxWidth - (kolom - 1) * 16) / kolom;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: lebar,
              child: StatCard(
                label: 'Total Rumah Diperiksa',
                value: totalDiperiksa.toString(),
                icon: Icons.home_outlined,
                color: const Color(0xFF15803D),
              ),
            ),
            SizedBox(
              width: lebar,
              child: StatCard(
                label: 'Positif Jentik',
                value: totalPositif.toString(),
                icon: Icons.warning_amber_rounded,
                color: const Color(0xFFDC2626),
              ),
            ),
            SizedBox(
              width: lebar,
              child: StatCard(
                label: 'Angka Bebas Jentik (ABJ)',
                value: '${abj.toStringAsFixed(1)}%',
                icon: Icons.insights_outlined,
                color: warnaABJ(abj),
                caption: abj >= 80 ? 'Target terpenuhi' : 'Di bawah target 80%',
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _bannerError() {
    final tema = Theme.of(context);
    final warna = tema.colorScheme.error;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: warna.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_outlined, size: 20, color: warna),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Tidak dapat memuat data dari penyimpanan lokal: $_pesanError. '
              'Coba lagi atau mulai ulang aplikasi.',
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _memuat = true;
                _pesanError = null;
              });
              _muat();
            },
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  Widget _bannerPetugas() {
    final tema = Theme.of(context);
    const biru = Color(0xFF2563EB);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: biru.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: biru.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 20, color: biru),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Mode Petugas: Anda dapat menambah dan melihat data. '
              'Mengubah atau menghapus data hanya dapat dilakukan oleh admin.',
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuABJ() {
    final warna = warnaABJ(abj);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Ringkasan ABJ',
            subtitle: 'Persentase rumah tanpa jentik dari seluruh pemeriksaan.',
            trailing: StatusBadge(positif: abj < 80),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${abj.toStringAsFixed(1)}%',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: warna,
                  height: 1,
                ),
              ),
              const Spacer(),
              Text(
                'Target ABJ ≥ 80%',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: (abj / 100).clamp(0, 1),
              minHeight: 10,
              color: warna,
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolbar() {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, c) {
          final lebar = c.maxWidth >= 720;
          final pencarian = TextField(
            onChanged: (v) => setState(() => _cari = v),
            decoration: const InputDecoration(
              hintText: 'Cari nama kepala keluarga...',
              prefixIcon: Icon(Icons.search),
            ),
          );
          final filterRT = SizedBox(
            width: 200,
            child: DropdownButtonFormField<String?>(
              decoration: const InputDecoration(
                labelText: 'Filter RT',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              items: _rtItems,
              onChanged: (v) => setState(() => _filterRT = v),
            ),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (lebar)
                Row(
                  children: [
                    Expanded(child: pencarian),
                    const SizedBox(width: 12),
                    filterRT,
                  ],
                )
              else ...[
                pencarian,
                const SizedBox(height: 12),
                filterRT,
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chipStatus('Semua'),
                  _chipStatus('Aman'),
                  _chipStatus('Positif'),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _chipStatus(String status) {
    final aktif = _filterStatus == status;
    return ChoiceChip(
      label: Text(status),
      selected: aktif,
      onSelected: (_) => setState(() => _filterStatus = status),
      showCheckmark: false,
    );
  }

  Widget _bagianDaftar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Daftar Pemeriksaan',
          subtitle: '${daftar.length} data ditampilkan',
        ),
        const SizedBox(height: 12),
        if (daftar.isEmpty)
          AppCard(
            child: EmptyState(
              icon: Icons.inbox_outlined,
              title: 'Belum ada data pemeriksaan',
              message:
                  'Data yang Anda tambahkan akan muncul di sini. Mulai dengan '
                  'mencatat pemeriksaan rumah pertama.',
              action: FilledButton.icon(
                onPressed: _tambah,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Tambah Data'),
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, c) {
              final lebar = c.maxWidth >= 760;
              return AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    if (lebar) _headerTabel(),
                    for (int i = 0; i < daftar.length; i++) ...[
                      if (i > 0) const Divider(),
                      if (lebar)
                        _barisTabel(daftar[i])
                      else
                        _barisKartu(daftar[i]),
                    ],
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _headerTabel() {
    final gaya = Theme.of(context).textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      color: Theme.of(context).colorScheme.surfaceContainerHighest
          .withValues(alpha: 0.4),
      child: Row(
        children: [
          Expanded(flex: 4, child: Text('KEPALA KELUARGA / NIK', style: gaya)),
          Expanded(flex: 4, child: Text('LOKASI', style: gaya)),
          Expanded(flex: 2, child: Text('TANGGAL', style: gaya)),
          Expanded(flex: 2, child: Text('STATUS', style: gaya)),
          SizedBox(
            width: 128,
            child: Text('AKSI', style: gaya, textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }

  Widget _barisTabel(Pemeriksaan r) {
    final tema = Theme.of(context);
    return InkWell(
      onTap: () => _bukaDetail(r),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Row(
                children: [
                  _avatarStatus(r),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.namaKepalaKeluarga,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tema.textTheme.titleSmall,
                        ),
                        if (r.nik.isNotEmpty || r.noTelepon.isNotEmpty)
                          Text(
                            [
                              if (r.nik.isNotEmpty) 'NIK ${r.nik}',
                              if (r.noTelepon.isNotEmpty) r.noTelepon,
                            ].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tema.textTheme.bodySmall?.copyWith(
                              color: tema.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'RT ${r.rt}',
                        style: tema.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (r.adaLokasi) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.my_location,
                          size: 12,
                          color: tema.colorScheme.primary,
                        ),
                      ],
                    ],
                  ),
                  Text(
                    r.alamat,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                _formatTanggal(r.tanggal),
                style: tema.textTheme.bodySmall,
              ),
            ),
            Expanded(flex: 2, child: StatusBadge(positif: r.positif)),
            SizedBox(width: 128, child: _aksiBaris(r)),
          ],
        ),
      ),
    );
  }

  Widget _barisKartu(Pemeriksaan r) {
    final tema = Theme.of(context);
    return InkWell(
      onTap: () => _bukaDetail(r),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _avatarStatus(r),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.namaKepalaKeluarga,
                        style: tema.textTheme.titleSmall,
                      ),
                      if (r.nik.isNotEmpty)
                        Text(
                          'NIK ${r.nik}',
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      Text(
                        '${r.alamat} · RT ${r.rt}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(positif: r.positif),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: tema.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  _formatTanggal(r.tanggal),
                  style: tema.textTheme.bodySmall,
                ),
                const Spacer(),
                _aksiBaris(r),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatarStatus(Pemeriksaan r) {
    final warna = r.positif ? const Color(0xFFDC2626) : const Color(0xFF15803D);
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        r.positif ? Icons.warning_amber_rounded : Icons.check_circle_outline,
        color: warna,
        size: 20,
      ),
    );
  }

  Widget _aksiBaris(Pemeriksaan r) {
    final admin = AuthService.instance.admin;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Lihat detail',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.visibility_outlined, size: 19),
          onPressed: () => _bukaDetail(r),
        ),
        if (admin) ...[
          IconButton(
            tooltip: 'Ubah',
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.edit_outlined,
              size: 19,
              color: Color(0xFF2563EB),
            ),
            onPressed: () => _edit(r),
          ),
          IconButton(
            tooltip: 'Hapus',
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.delete_outline,
              size: 19,
              color: Color(0xFFDC2626),
            ),
            onPressed: () => _konfirmasiHapus(r),
          ),
        ],
      ],
    );
  }

  String _formatTanggal(DateTime tanggal) {
    return '${tanggal.day}/${tanggal.month}/${tanggal.year}';
  }
}
