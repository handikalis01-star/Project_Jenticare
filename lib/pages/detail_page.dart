import 'package:flutter/material.dart';

import '../models/pemeriksaan.dart';
import '../services/auth_service.dart';
import '../services/lokasi_service.dart';
import '../services/storage_service.dart';
import '../services/telepon_service.dart';
import '../widgets/chatbot_assistant.dart';
import '../widgets/foto_image.dart';
import '../widgets/ui_components.dart';
import 'form_page.dart';

class DetailPage extends StatelessWidget {
  const DetailPage({super.key, required this.rumah});

  final Pemeriksaan rumah;

  @override
  Widget build(BuildContext context) {
    final abj = rumah.jumlahPenampunganDiperiksa == 0
        ? 0.0
        : ((rumah.jumlahPenampunganDiperiksa - rumah.jumlahPositifJentik) /
                  rumah.jumlahPenampunganDiperiksa) *
              100;

    return Scaffold(
      floatingActionButton: const ChatbotLauncher(),
      appBar: AppBar(title: const Text('Detail Pemeriksaan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _kartuHeader(context, abj),
                const SizedBox(height: 16),
                _kartuInformasi(context, abj),
                if (rumah.fotoWadah != null && rumah.fotoWadah!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _kartuFoto(context),
                ],
                if (AuthService.instance.admin) ...[
                  const SizedBox(height: 20),
                  _tombolAksi(context),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _kartuHeader(BuildContext context, double abj) {
    final tema = Theme.of(context);
    final warna = rumah.positif
        ? const Color(0xFFDC2626)
        : const Color(0xFF15803D);
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              rumah.positif
                  ? Icons.warning_amber_rounded
                  : Icons.check_circle_outline,
              color: warna,
              size: 32,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rumah.namaKepalaKeluarga,
                  style: tema.textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  '${rumah.alamat} · RT ${rumah.rt}',
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    StatusBadge(positif: rumah.positif),
                    _InfoPil(
                      icon: Icons.calendar_today_outlined,
                      label:
                          '${rumah.tanggal.day}/${rumah.tanggal.month}/${rumah.tanggal.year}',
                    ),
                    _InfoPil(
                      icon: Icons.insights_outlined,
                      label: 'ABJ ${abj.toStringAsFixed(1)}%',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuInformasi(BuildContext context, double abj) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Informasi Pemeriksaan',
            subtitle: 'Rincian data rumah yang diperiksa.',
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, c) {
              final kolom = c.maxWidth >= 720 ? 2 : 1;
              final lebar = (c.maxWidth - (kolom - 1) * 12) / kolom;
              final data = <Widget>[
                _InfoTile(
                  icon: Icons.credit_card_outlined,
                  label: 'NIK',
                  value: rumah.nik.isEmpty ? '-' : rumah.nik,
                ),
                _InfoTile(
                  icon: Icons.person_outline,
                  label: 'Nama Kepala Keluarga',
                  value: rumah.namaKepalaKeluarga,
                ),
                _InfoTile(
                  icon: Icons.home_outlined,
                  label: 'Alamat',
                  value: rumah.alamat,
                ),
                _InfoTile(
                  icon: Icons.location_on_outlined,
                  label: 'RT',
                  value: rumah.rt,
                ),
                _InfoTile(
                  icon: Icons.my_location,
                  label: 'Lokasi GPS Peserta',
                  value: rumah.adaLokasi
                      ? LokasiService.format(rumah.latitude!, rumah.longitude!)
                      : '-',
                  aksi: rumah.adaLokasi
                      ? IconButton(
                          tooltip: 'Buka di peta',
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.map_outlined, size: 18),
                          onPressed: () => _bukaPeta(context),
                        )
                      : null,
                ),
                _InfoTile(
                  icon: Icons.phone_outlined,
                  label: 'Nomor Telepon',
                  value: rumah.noTelepon.isEmpty ? '-' : rumah.noTelepon,
                  aksi: rumah.noTelepon.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Telepon',
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.call, size: 18),
                          onPressed: () => _panggil(context, rumah.noTelepon),
                        ),
                ),
                _InfoTile(
                  icon: Icons.water_drop_outlined,
                  label: 'Jumlah Penampungan Diperiksa',
                  value: '${rumah.jumlahPenampunganDiperiksa}',
                ),
                _InfoTile(
                  icon: Icons.warning_amber_rounded,
                  label: 'Jumlah Positif Jentik',
                  value: '${rumah.jumlahPositifJentik}',
                ),
                _InfoTile(
                  icon: Icons.inventory_2_outlined,
                  label: 'Jenis Penampungan Positif',
                  value: rumah.jenisPenampunganPositif,
                ),
                _InfoTile(
                  icon: Icons.cleaning_services_outlined,
                  label: 'Tindakan',
                  value: rumah.tindakan,
                ),
                _InfoTile(
                  icon: Icons.notes_outlined,
                  label: 'Catatan',
                  value: rumah.catatan.isEmpty ? '-' : rumah.catatan,
                ),
                _InfoTile(
                  icon: Icons.analytics_outlined,
                  label: 'ABJ Rumah',
                  value: '${abj.toStringAsFixed(1)}%',
                ),
              ];
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: data
                    .map((item) => SizedBox(width: lebar, child: item))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _kartuFoto(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Foto Wadah',
            subtitle: 'Dokumentasi wadah yang diperiksa.',
          ),
          const SizedBox(height: 14),
          FotoImage(
            rumah.fotoWadah!,
            height: 260,
            width: double.infinity,
            borderRadius: BorderRadius.circular(12),
          ),
        ],
      ),
    );
  }

  Widget _tombolAksi(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Ubah Data'),
            onPressed: () => _ubah(context),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            label: const Text('Hapus'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
            ),
            onPressed: () => _konfirmasiHapus(context),
          ),
        ),
      ],
    );
  }

  Future<void> _ubah(BuildContext context) async {
    final hasil = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => FormPage(awal: rumah)),
    );
    if (hasil == null || !context.mounted) return;
    try {
      await StorageService.ubahPemeriksaan(
        Pemeriksaan(
          id: rumah.id,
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
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal mengubah data: $e')));
      return;
    }
    if (context.mounted) Navigator.pop(context, true);
  }

  Future<void> _bukaPeta(BuildContext context) async {
    if (!rumah.adaLokasi) return;
    final berhasil = await LokasiService.bukaPeta(
      rumah.latitude!,
      rumah.longitude!,
    );
    if (!berhasil && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka aplikasi peta')),
      );
    }
  }

  Future<void> _panggil(BuildContext context, String nomor) async {
    final berhasil = await TeleponService.panggil(nomor);
    if (!berhasil && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka aplikasi telepon')),
      );
    }
  }

  void _konfirmasiHapus(BuildContext ctx) async {
    final ya = await showDialog<bool>(
      context: ctx,
      builder: (dlg) => AlertDialog(
        title: const Text('Hapus data?'),
        content: Text('Data ${rumah.namaKepalaKeluarga} akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dlg, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dlg, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (!ctx.mounted || ya != true) return;
    try {
      await StorageService.hapusPemeriksaan(rumah.id);
    } catch (e) {
      if (!ctx.mounted) return;
      ScaffoldMessenger.of(ctx)
          .showSnackBar(SnackBar(content: Text('Gagal menghapus data: $e')));
      return;
    }
    if (ctx.mounted) Navigator.pop(ctx, true);
  }
}

class _InfoPil extends StatelessWidget {
  const _InfoPil({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: tema.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: tema.textTheme.labelSmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.aksi,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: tema.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: tema.textTheme.labelSmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: tema.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          ?aksi,
        ],
      ),
    );
  }
}
