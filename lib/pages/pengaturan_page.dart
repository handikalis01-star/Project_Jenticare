import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/pengaturan.dart';
import '../services/auth_service.dart';
import '../services/foto_service.dart';
import '../services/storage_service.dart';
import '../services/telepon_service.dart';
import '../services/theme_service.dart';
import '../widgets/app_shell.dart';
import '../widgets/foto_image.dart';
import '../widgets/ui_components.dart';

class PengaturanPage extends StatefulWidget {
  const PengaturanPage({super.key});

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  final _namaCtrl = TextEditingController();
  final _wilayahCtrl = TextEditingController();
  final _teleponCtrl = TextEditingController();

  String? _fotoPetugas;
  bool _menghapusFoto = false;
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _wilayahCtrl.dispose();
    _teleponCtrl.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    try {
      final p = await StorageService.bacaPengaturan();
      if (!mounted) return;
      setState(() {
        _namaCtrl.text = p.namaPetugas;
        _wilayahCtrl.text = p.wilayahTugas;
        _teleponCtrl.text = p.teleponPetugas;
        _fotoPetugas = p.fotoPetugas;
        _menghapusFoto = false;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _memuat = false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat pengaturan dari penyimpanan lokal: $e'),
          ),
        );
      });
    }
  }

  Future<void> _pilihFoto(ImageSource source) async {
    try {
      final hasil = await FotoService.pilihFoto(source);
      if (hasil == null) return;
      if (!mounted) return;
      setState(() {
        _fotoPetugas = hasil;
        _menghapusFoto = false;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Gagal mengambil foto')));
    }
  }

  void _hapusFoto() {
    setState(() {
      _fotoPetugas = null;
      _menghapusFoto = true;
    });
  }

  Future<void> _simpan() async {
    final telepon = _teleponCtrl.text.trim();
    if (telepon.isNotEmpty && !TeleponService.valid(telepon)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nomor telepon tidak valid')),
      );
      return;
    }
    try {
      await StorageService.simpanPengaturan(
        Pengaturan(
          namaPetugas: _namaCtrl.text.trim(),
          wilayahTugas: _wilayahCtrl.text.trim(),
          temaGelap: ThemeService.instance.gelap,
          teleponPetugas: telepon,
          fotoPetugas: _menghapusFoto ? null : _fotoPetugas,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan ke penyimpanan lokal: $e')),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _menghapusFoto = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pengaturan petugas tersimpan')),
    );
  }

  Future<void> _ubahTema(bool nilai) async {
    ThemeService.instance.setGelap(nilai);
    try {
      await StorageService.simpanTemaGelap(nilai);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tema diterapkan, tetapi gagal disimpan ke penyimpanan lokal: $e',
          ),
        ),
      );
    }
  }

  Future<void> _keluar() async {
    AuthService.instance.keluar();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      section: AppSection.pengaturan,
      title: 'Pengaturan',
      subtitle: 'Kelola profil petugas dan preferensi tampilan',
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 980),
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final duaKolom = c.maxWidth >= 820;
                      final profil = _kartuProfil(context);
                      final detail = Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _kartuDataPetugas(context),
                          const SizedBox(height: 16),
                          _kartuTampilan(context),
                          const SizedBox(height: 16),
                          _kartuAkun(context),
                        ],
                      );
                      if (!duaKolom) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            profil,
                            const SizedBox(height: 16),
                            detail,
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(width: 320, child: profil),
                          const SizedBox(width: 20),
                          Expanded(child: detail),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
    );
  }

  Widget _kartuProfil(BuildContext context) {
    final tema = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Foto Profil',
            subtitle: 'Foto petugas yang tampil di aplikasi.',
          ),
          const SizedBox(height: 24),
          Center(child: _avatarPetugas(tema)),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                label: const Text('Galeri'),
                onPressed: () => _pilihFoto(ImageSource.gallery),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.photo_camera_outlined, size: 18),
                label: const Text('Kamera'),
                onPressed: () => _pilihFoto(ImageSource.camera),
              ),
            ],
          ),
          if (_fotoPetugas != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _hapusFoto,
              icon: const Icon(
                Icons.delete_outline,
                size: 18,
                color: Colors.red,
              ),
              label: const Text(
                'Hapus Foto',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _kartuDataPetugas(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Data Petugas',
            subtitle: 'Informasi ini dipakai pada laporan pemeriksaan.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _namaCtrl,
            decoration: const InputDecoration(
              labelText: 'Nama Petugas',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _wilayahCtrl,
            decoration: const InputDecoration(
              labelText: 'Wilayah Tugas',
              prefixIcon: Icon(Icons.map_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _teleponCtrl,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: 'Nomor Telepon Petugas',
              prefixIcon: const Icon(Icons.phone_outlined),
              suffixIcon: IconButton(
                tooltip: 'Telepon',
                icon: const Icon(Icons.call),
                onPressed: () async {
                  final berhasil = await TeleponService.panggil(
                    _teleponCtrl.text,
                  );
                  if (!berhasil && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Nomor telepon kosong atau tidak dapat dihubungi',
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: _simpan,
              icon: const Icon(Icons.save_outlined, size: 18),
              label: const Text('Simpan Data Petugas'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuTampilan(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: AnimatedBuilder(
        animation: ThemeService.instance,
        builder: (context, _) {
          return SwitchListTile(
            title: const Text('Tema Gelap'),
            subtitle: const Text('Ubah tampilan menjadi gelap atau terang'),
            secondary: Icon(
              ThemeService.instance.gelap
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
            ),
            value: ThemeService.instance.gelap,
            onChanged: _ubahTema,
          );
        },
      ),
    );
  }

  Widget _kartuAkun(BuildContext context) {
    final tema = Theme.of(context);
    final admin = AuthService.instance.admin;
    final nama = AuthService.instance.nama.isNotEmpty
        ? AuthService.instance.nama
        : '-';
    final email = AuthService.instance.email;
    final warna = admin ? const Color(0xFF15803D) : const Color(0xFF2563EB);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Akun & Sesi',
            subtitle: 'Informasi peran pengguna yang sedang masuk.',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: warna.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  admin
                      ? Icons.admin_panel_settings_outlined
                      : Icons.badge_outlined,
                  color: warna,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nama, style: tema.textTheme.titleSmall),
                    Text(
                      admin ? 'Administrator' : 'Petugas',
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: warna,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (email.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        email,
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: _keluar,
                icon: const Icon(Icons.logout, size: 18, color: Colors.red),
                label: const Text(
                  'Keluar',
                  style: TextStyle(color: Colors.red),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _avatarPetugas(ThemeData tema) {
    return GestureDetector(
      onTap: () => _pilihFoto(ImageSource.gallery),
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              color: tema.colorScheme.primaryContainer,
              shape: BoxShape.circle,
              border: Border.all(
                color: tema.colorScheme.primary.withValues(alpha: 0.2),
                width: 3,
              ),
            ),
            child: _fotoPetugas == null
                ? Icon(
                    Icons.person,
                    size: 54,
                    color: tema.colorScheme.onPrimaryContainer,
                  )
                : ClipOval(
                    child: FotoImage(
                      _fotoPetugas!,
                      height: 104,
                      width: 104,
                      fit: BoxFit.cover,
                    ),
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: tema.colorScheme.primary,
              shape: BoxShape.circle,
              border: Border.all(color: tema.cardTheme.color ?? tema.cardColor),
            ),
            child: Icon(
              Icons.edit,
              size: 14,
              color: tema.colorScheme.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
