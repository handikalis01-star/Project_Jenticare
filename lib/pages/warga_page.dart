import 'package:flutter/material.dart';

import '../models/warga.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../widgets/app_shell.dart';
import '../widgets/foto_image.dart';
import '../widgets/ui_components.dart';
import 'warga_form_page.dart';

class WargaPage extends StatefulWidget {
  const WargaPage({super.key});

  @override
  State<WargaPage> createState() => _WargaPageState();
}

class _WargaPageState extends State<WargaPage> {
  List<Warga> _data = [];
  bool _memuat = true;
  String _cari = '';
  String? _pesanError;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final data = await StorageService.bacaSemuaWarga();
      if (!mounted) return;
      setState(() {
        _data = data;
        _pesanError = null;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _data = [];
        _pesanError = e.toString();
        _memuat = false;
      });
    }
  }

  void _tampilkanPesan(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  List<Warga> get daftar {
    final q = _cari.trim().toLowerCase();
    if (q.isEmpty) return _data;
    return _data.where((w) {
      return w.nama.toLowerCase().contains(q) ||
          w.nik.toLowerCase().contains(q) ||
          w.rt.toLowerCase().contains(q) ||
          w.alamat.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _tambah() async {
    final hasil = await Navigator.push<Warga>(
      context,
      MaterialPageRoute(builder: (_) => const WargaFormPage()),
    );
    if (hasil == null) return;
    try {
      await StorageService.tambahWarga(hasil);
    } catch (e) {
      _tampilkanPesan('Gagal menyimpan data warga: $e');
      return;
    }
    await _muat();
  }

  Future<void> _edit(Warga w) async {
    final hasil = await Navigator.push<Warga>(
      context,
      MaterialPageRoute(builder: (_) => WargaFormPage(awal: w)),
    );
    if (hasil == null) return;
    try {
      await StorageService.ubahWarga(hasil);
    } catch (e) {
      _tampilkanPesan('Gagal mengubah data warga: $e');
      return;
    }
    await _muat();
  }

  Future<void> _konfirmasiHapus(Warga w) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus data warga?'),
        content: Text('Data ${w.nama} (NIK ${w.nik}) akan dihapus.'),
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
    if (!mounted || ya != true) return;
    try {
      await StorageService.hapusWarga(w.id);
    } catch (e) {
      _tampilkanPesan('Gagal menghapus data warga: $e');
      return;
    }
    await _muat();
  }

  void _bukaDetail(Warga w) {
    showDialog<void>(
      context: context,
      builder: (ctx) => _DetailWarga(warga: w),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lebarLayar = MediaQuery.sizeOf(context).width;
    final admin = AuthService.instance.admin;
    return AppShell(
      section: AppSection.warga,
      title: 'Data Warga',
      subtitle: 'Data kependudukan warga beserta NIK dan dokumen KTP',
      actions: [
        if (lebarLayar >= 920)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton.icon(
              onPressed: _tambah,
              icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
              label: const Text('Tambah Warga'),
            ),
          ),
      ],
      floatingActionButton: lebarLayar >= 920
          ? null
          : FloatingActionButton(
              onPressed: _tambah,
              tooltip: 'Tambah data warga',
              child: const Icon(Icons.person_add_alt_1_outlined),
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
                      _toolbar(),
                      const SizedBox(height: 20),
                      SectionHeader(
                        title: 'Daftar Warga',
                        subtitle: '${daftar.length} warga ditampilkan',
                      ),
                      const SizedBox(height: 12),
                      if (daftar.isEmpty)
                        AppCard(
                          child: EmptyState(
                            icon: Icons.people_outline,
                            title: 'Belum ada data warga',
                            message:
                                'Tambahkan data warga beserta NIK dan foto KTP '
                                'agar tercatat dengan rapi.',
                            action: FilledButton.icon(
                              onPressed: _tambah,
                              icon: const Icon(
                                Icons.person_add_alt_1_outlined,
                                size: 18,
                              ),
                              label: const Text('Tambah Warga'),
                            ),
                          ),
                        )
                      else
                        LayoutBuilder(
                          builder: (context, c) {
                            final lebar = c.maxWidth >= 860;
                            return AppCard(
                              padding: EdgeInsets.zero,
                              child: Column(
                                children: [
                                  if (lebar) _headerTabel(),
                                  for (int i = 0; i < daftar.length; i++) ...[
                                    if (i > 0) const Divider(),
                                    if (lebar)
                                      _barisTabel(daftar[i], admin)
                                    else
                                      _barisKartu(daftar[i], admin),
                                  ],
                                ],
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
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
              'Gagal memuat data warga dari penyimpanan lokal: $_pesanError',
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

  Widget _toolbar() {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: TextField(
        onChanged: (v) => setState(() => _cari = v),
        decoration: const InputDecoration(
          hintText: 'Cari nama, NIK, alamat, atau RT...',
          prefixIcon: Icon(Icons.search),
        ),
      ),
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
          SizedBox(width: 46, child: Text('FOTO', style: gaya)),
          Expanded(flex: 3, child: Text('NIK', style: gaya)),
          Expanded(flex: 4, child: Text('NAMA WARGA', style: gaya)),
          Expanded(flex: 4, child: Text('ALAMAT', style: gaya)),
          Expanded(flex: 2, child: Text('RT', style: gaya)),
          Expanded(flex: 3, child: Text('TELEPON', style: gaya)),
          SizedBox(
            width: 128,
            child: Text('AKSI', style: gaya, textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }

  Widget _barisTabel(Warga w, bool admin) {
    final tema = Theme.of(context);
    return InkWell(
      onTap: () => _bukaDetail(w),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            SizedBox(width: 46, child: _avatar(w)),
            Expanded(
              flex: 3,
              child: Text(
                w.nik,
                style: tema.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: Text(
                w.nama,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tema.textTheme.titleSmall,
              ),
            ),
            Expanded(
              flex: 4,
              child: Text(
                w.alamat.isEmpty ? '-' : w.alamat,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                w.rt.isEmpty ? '-' : w.rt,
                style: tema.textTheme.bodySmall,
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                w.noTelepon.isEmpty ? '-' : w.noTelepon,
                style: tema.textTheme.bodySmall,
              ),
            ),
            SizedBox(width: 128, child: _aksiBaris(w, admin)),
          ],
        ),
      ),
    );
  }

  Widget _barisKartu(Warga w, bool admin) {
    final tema = Theme.of(context);
    return InkWell(
      onTap: () => _bukaDetail(w),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _avatar(w, radius: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(w.nama, style: tema.textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(
                        'NIK ${w.nik}',
                        style: tema.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                _aksiBaris(w, admin),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '${w.alamat.isEmpty ? "-" : w.alamat}'
              '${w.rt.isEmpty ? "" : " · RT ${w.rt}"}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
            if (w.noTelepon.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                w.noTelepon,
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _avatar(Warga w, {double radius = 19}) {
    final tema = Theme.of(context);
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: tema.colorScheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      clipBehavior: Clip.antiAlias,
      child: w.adaFotoProfil
          ? FotoImage(
              w.fotoProfil!,
              width: radius * 2,
              height: radius * 2,
              fit: BoxFit.cover,
            )
          : Icon(
              Icons.person,
              size: radius,
              color: tema.colorScheme.onPrimaryContainer,
            ),
    );
  }

  Widget _aksiBaris(Warga w, bool admin) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Lihat detail',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.visibility_outlined, size: 19),
          onPressed: () => _bukaDetail(w),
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
            onPressed: () => _edit(w),
          ),
          IconButton(
            tooltip: 'Hapus',
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.delete_outline,
              size: 19,
              color: Color(0xFFDC2626),
            ),
            onPressed: () => _konfirmasiHapus(w),
          ),
        ],
      ],
    );
  }
}

class _DetailWarga extends StatelessWidget {
  const _DetailWarga({required this.warga});

  final Warga warga;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 760),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 8, 14),
              child: Row(
                children: [
                  Icon(Icons.badge_outlined, color: tema.colorScheme.primary),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Detail Warga',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: tema.colorScheme.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: warga.adaFotoProfil
                              ? FotoImage(
                                  warga.fotoProfil!,
                                  width: 84,
                                  height: 84,
                                  fit: BoxFit.cover,
                                )
                              : Icon(
                                  Icons.person,
                                  size: 42,
                                  color: tema.colorScheme.onPrimaryContainer,
                                ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                warga.nama,
                                style: tema.textTheme.titleLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'NIK ${warga.nik}',
                                style: tema.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${warga.alamat.isEmpty ? "-" : warga.alamat}'
                                '${warga.rt.isEmpty ? "" : " · RT ${warga.rt}"}',
                                style: tema.textTheme.bodySmall?.copyWith(
                                  color: tema.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              if (warga.noTelepon.isNotEmpty)
                                Text(
                                  warga.noTelepon,
                                  style: tema.textTheme.bodySmall?.copyWith(
                                    color: tema.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text('Foto KTP', style: tema.textTheme.labelLarge),
                    const SizedBox(height: 10),
                    if (warga.adaFotoKtp)
                      FotoImage(
                        warga.fotoKtp!,
                        height: 260,
                        width: double.infinity,
                        borderRadius: BorderRadius.circular(12),
                      )
                    else
                      Container(
                        height: 140,
                        decoration: BoxDecoration(
                          color: tema.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            'Belum ada foto KTP',
                            style: tema.textTheme.bodySmall?.copyWith(
                              color: tema.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
